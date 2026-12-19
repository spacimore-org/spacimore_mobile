import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_config.dart';

List<String> _stringList(Object? value) {
  if (value is! List) return const [];
  return value.whereType<String>().toList();
}

class MarketplaceProduct {
  const MarketplaceProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.priceKobo,
    required this.stock,
    this.colorOptions = const [],
    this.sizeOptions = const [],
    this.description = '',
    this.imageUrl,
  });

  final String id;
  final String name;
  final String category;
  final int priceKobo;
  final int stock;
  final List<String> colorOptions;
  final List<String> sizeOptions;
  final String description;
  final String? imageUrl;

  double get price => priceKobo / 100;

  factory MarketplaceProduct.fromRow(
    Map<String, dynamic> row,
    SupabaseClient client,
  ) {
    final category = row['categories'];
    final images = row['product_images'];
    String? imageUrl;
    if (images is List && images.isNotEmpty && images.first is Map) {
      final path = (images.first as Map)['storage_path'];
      if (path is String) {
        imageUrl = client.storage.from('product-images').getPublicUrl(path);
      }
    }

    return MarketplaceProduct(
      id: row['id'] as String,
      name: row['name'] as String,
      category: category is Map<String, dynamic>
          ? category['name'] as String? ?? 'Other'
          : 'Other',
      priceKobo: (row['price_kobo'] as num).toInt(),
      stock: (row['stock_quantity'] as num).toInt(),
      colorOptions: _stringList(row['color_options']),
      sizeOptions: _stringList(row['size_options']),
      description: row['description'] as String? ?? '',
      imageUrl: imageUrl,
    );
  }
}

class MarketplaceRepository {
  SupabaseClient get _client {
    if (!SupabaseConfig.isConfigured) {
      throw StateError('Connect the app to the SpaciMore Supabase project.');
    }
    return Supabase.instance.client;
  }

  Future<String> updateCustomerName({
    required String firstName,
    required String lastName,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null || user.userMetadata?['account_role'] != 'buyer') {
      throw StateError('Sign in to update your customer profile.');
    }
    final middleName = user.userMetadata?['middle_name'];
    final fullName = [
      firstName.trim(),
      if (middleName is String && middleName.trim().isNotEmpty)
        middleName.trim(),
      lastName.trim(),
    ].join(' ');
    final response = await _client.auth.updateUser(
      UserAttributes(
        data: {
          'first_name': firstName.trim(),
          'last_name': lastName.trim(),
          'full_name': fullName,
        },
      ),
    );
    if (response.user == null) {
      throw StateError('Your profile could not be updated.');
    }
    return fullName;
  }

  Future<List<MarketplaceProduct>> getLiveProducts() async {
    final client = _client;
    final rows = await client
        .from('products')
        .select(
          'id,name,description,price_kobo,stock_quantity,color_options,size_options,categories(name),product_images(storage_path,position)',
        )
        .eq('status', 'live')
        .gt('stock_quantity', 0)
        .order('created_at', ascending: false)
        .limit(50);

    return rows
        .map(
          (row) => MarketplaceProduct.fromRow(
            Map<String, dynamic>.from(row),
            client,
          ),
        )
        .toList();
  }

  Future<List<Map<String, dynamic>>> getCustomerOrders() async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Sign in to view your orders.');

    final rows = await _client
        .from('orders')
        .select(
          'id,status,payment_status,total_kobo,currency,created_at,paystack_reference',
        )
        .eq('buyer_id', user.id)
        .order('created_at', ascending: false)
        .limit(50);
    return rows.map(Map<String, dynamic>.from).toList();
  }

  Future<Map<String, dynamic>> checkPaymentStatus(String reference) async {
    final session = _client.auth.currentSession;
    if (session == null) throw StateError('Sign in to check your payment.');
    final response = await http.post(
      Uri.parse('${SupabaseConfig.apiBaseUrl}/api/mobile/checkout/status'),
      headers: {
        'Authorization': 'Bearer ${session.accessToken}',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'reference': reference}),
    );
    final payload = jsonDecode(response.body);
    if (payload is! Map<String, dynamic>) {
      throw StateError('Payment status response was invalid.');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError(
        payload['error'] as String? ?? 'Payment status could not be checked.',
      );
    }
    if (payload['paymentStatus'] is! String || payload['orderId'] is! String) {
      throw StateError('Payment status response was incomplete.');
    }
    return payload;
  }

  Future<Map<String, dynamic>> getCustomerOrderTracking(String orderId) async {
    final value = await _client.rpc(
      'get_customer_order_tracking',
      params: {'p_order_id': orderId},
    );
    if (value is! Map) {
      throw StateError('Order tracking data was not in the expected format.');
    }
    return Map<String, dynamic>.from(value);
  }

  Future<List<Map<String, dynamic>>> getNotifications() async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Sign in to view notifications.');
    final rows = await _client
        .from('notifications')
        .select('id,title,body,href,created_at,read_at')
        .eq('recipient_id', user.id)
        .order('created_at', ascending: false)
        .limit(50);
    return rows.map(Map<String, dynamic>.from).toList();
  }

  Future<int> getUnreadNotificationCount() async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Sign in to view notifications.');
    final rows = await _client
        .from('notifications')
        .select('id')
        .eq('recipient_id', user.id)
        .isFilter('read_at', null);
    return rows.length;
  }

  Future<void> markNotificationRead(String id) async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Sign in to update notifications.');
    await _client
        .from('notifications')
        .update({'read_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', id)
        .eq('recipient_id', user.id);
  }

  Future<Map<String, dynamic>> getVendorProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw StateError('Sign in to access your vendor account.');
    }
    final row = await _client
        .from('vendor_profiles')
        .select('seller_type,business_name,store_name,verification_status')
        .eq('user_id', user.id)
        .maybeSingle();
    if (row == null) throw StateError('Your vendor profile is not available.');
    return row;
  }

  Future<Map<String, dynamic>> getVendorStoreProfile() async {
    final user = _client.auth.currentUser;
    if (user == null || user.userMetadata?['account_role'] != 'seller') {
      throw StateError('Sign in to access your vendor account.');
    }
    final profile = await _client
        .from('vendor_profiles')
        .select(
          'seller_type,first_name,last_name,business_name,store_name,store_description,store_social_media,store_category,store_address,store_opening_time,store_closing_time,contact_email,contact_phone,business_description,business_phone,business_alternative_phone,business_email,business_website,preferred_contact_method,business_contact_name,business_contact_email,business_contact_phone,verification_status',
        )
        .eq('user_id', user.id)
        .maybeSingle();
    if (profile == null) {
      throw StateError('Your vendor profile is not available.');
    }
    return profile;
  }

  Future<void> updateVendorStoreProfile({
    required String storeName,
    required String description,
    required String category,
    required String address,
    required String contactEmail,
    required String contactPhone,
    required String socialMedia,
    required String openingTime,
    required String closingTime,
    required Map<String, String> businessFields,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null || user.userMetadata?['account_role'] != 'seller') {
      throw StateError('Sign in to update your vendor profile.');
    }
    const editableBusinessFields = {
      'business_description',
      'business_phone',
      'business_alternative_phone',
      'business_email',
      'business_website',
      'preferred_contact_method',
      'business_contact_name',
      'business_contact_email',
      'business_contact_phone',
    };
    if (!editableBusinessFields.containsAll(businessFields.keys)) {
      throw ArgumentError('An unsupported vendor profile field was supplied.');
    }
    String? optional(String value) =>
        value.trim().isEmpty ? null : value.trim();
    final updated = await _client
        .from('vendor_profiles')
        .update({
          'store_name': optional(storeName),
          'store_description': optional(description),
          'store_category': optional(category),
          'store_address': optional(address),
          'contact_email': contactEmail.trim(),
          'contact_phone': contactPhone.trim(),
          'store_social_media': optional(socialMedia),
          'store_opening_time': optional(openingTime),
          'store_closing_time': optional(closingTime),
          for (final entry in businessFields.entries)
            entry.key: optional(entry.value),
        })
        .eq('user_id', user.id)
        .select('user_id')
        .maybeSingle();
    if (updated == null) {
      throw StateError('Profile was not updated. Please retry.');
    }
  }

  Future<List<Map<String, dynamic>>> getVendorProducts() async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Sign in to manage products.');
    final rows = await _client
        .from('products')
        .select(
          'id,name,description,price_kobo,stock_quantity,status,review_note,category_id,color_options,size_options,unit_weight_kg,unit_length_cm,unit_width_cm,unit_height_cm,categories(name),product_images(id,storage_path,position)',
        )
        .eq('vendor_id', user.id)
        .order('created_at', ascending: false);
    return rows.map(Map<String, dynamic>.from).toList();
  }

  Future<List<Map<String, String>>> getVendorCategories() async {
    final rows = await _client
        .from('categories')
        .select('id,name')
        .eq('is_active', true)
        .order('name');
    return rows
        .map(
          (row) => {'id': row['id'] as String, 'name': row['name'] as String},
        )
        .toList();
  }

  String productImageUrl(String path) =>
      _client.storage.from('product-images').getPublicUrl(path);

  Future<Map<String, dynamic>> getVendorProduct(String productId) async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Sign in to manage products.');
    final product = await _client
        .from('products')
        .select(
          'id,name,description,price_kobo,stock_quantity,status,review_note,category_id,color_options,size_options,unit_weight_kg,unit_length_cm,unit_width_cm,unit_height_cm,categories(name),product_images(id,storage_path,position)',
        )
        .eq('id', productId)
        .eq('vendor_id', user.id)
        .maybeSingle();
    if (product == null) throw StateError('This product could not be loaded.');
    return Map<String, dynamic>.from(product);
  }

  Future<void> updateVendorProductStock(String productId, int stock) async {
    await _client.rpc(
      'update_vendor_product_stock',
      params: {'p_product_id': productId, 'p_stock_quantity': stock},
    );
  }

  Future<void> submitVendorProduct(String productId) async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Sign in to manage products.');
    final updated = await _client
        .from('products')
        .update({'status': 'pending'})
        .eq('id', productId)
        .eq('vendor_id', user.id)
        .inFilter('status', ['draft', 'rejected'])
        .select('id');
    if (updated.isEmpty) {
      throw StateError(
        'Product could not be submitted. Refresh and try again.',
      );
    }
  }

  Future<List<String>> getCategoryNames() async {
    final rows = await _client
        .from('categories')
        .select('name')
        .eq('is_active', true)
        .order('name');
    return rows.map((row) => row['name'] as String).toList();
  }

  Future<List<Map<String, dynamic>>> getVendorOrders() async {
    final rows = await _client.rpc('get_vendor_orders');
    if (rows is! List) {
      throw StateError('Vendor orders were not in the expected format.');
    }
    return rows.map((row) => Map<String, dynamic>.from(row as Map)).toList();
  }

  Future<Map<String, dynamic>> createVendorProduct({
    required String name,
    required String category,
    required int priceKobo,
    required int stock,
    required String description,
    required List<XFile> images,
    List<String> colorOptions = const [],
    List<String> sizeOptions = const [],
    double? unitWeightKg,
    double? unitLengthCm,
    double? unitWidthCm,
    double? unitHeightCm,
    bool submitForReview = false,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Sign in to add a product.');
    final categoryRow = await _client
        .from('categories')
        .select('id')
        .eq('name', category)
        .eq('is_active', true)
        .maybeSingle();
    if (categoryRow == null) {
      throw StateError('Choose an active marketplace category.');
    }
    final row = await _client
        .from('products')
        .insert({
          'vendor_id': user.id,
          'category_id': categoryRow['id'],
          'name': name.trim(),
          'description': description.trim(),
          'price_kobo': priceKobo,
          'stock_quantity': stock,
          'color_options': colorOptions,
          'size_options': sizeOptions,
          'unit_weight_kg': unitWeightKg,
          'unit_length_cm': unitLengthCm,
          'unit_width_cm': unitWidthCm,
          'unit_height_cm': unitHeightCm,
          'status': submitForReview ? 'pending' : 'draft',
        })
        .select('id,name,price_kobo,stock_quantity,status,categories(name)')
        .single();
    if (images.isNotEmpty) {
      try {
        await _uploadProductImages(row['id'] as String, images);
      } catch (error) {
        throw StateError(
          'Product saved as a draft, but its images were not fully uploaded: $error',
        );
      }
    }
    return row;
  }

  Future<void> updateVendorProduct({
    required String productId,
    required String name,
    required String description,
    required int priceKobo,
    required int stock,
    required String? categoryId,
    required List<String> colorOptions,
    required List<String> sizeOptions,
    double? unitWeightKg,
    double? unitLengthCm,
    double? unitWidthCm,
    double? unitHeightCm,
    required List<XFile> images,
    required List<String> removeImageIds,
    required bool submitForReview,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Sign in to manage products.');
    final current = await getVendorProduct(productId);
    final status = current['status'] as String;
    if (!['draft', 'rejected', 'live'].contains(status)) {
      throw StateError('Only draft, rejected, or live products can be edited.');
    }
    final currentImages = (current['product_images'] as List? ?? const [])
        .map((image) => Map<String, dynamic>.from(image as Map))
        .toList();
    final selected = currentImages
        .where((image) => removeImageIds.contains(image['id']))
        .toList();
    if (selected.length != removeImageIds.toSet().length) {
      throw StateError(
        'One of the selected images does not belong to this product.',
      );
    }
    if (currentImages.length - selected.length + images.length > 3) {
      throw StateError('A product can have at most 3 images.');
    }
    final updated = await _client
        .from('products')
        .update({
          'category_id': categoryId,
          'name': name.trim(),
          'description': description.trim(),
          'price_kobo': priceKobo,
          'stock_quantity': stock,
          'color_options': colorOptions,
          'size_options': sizeOptions,
          'unit_weight_kg': unitWeightKg,
          'unit_length_cm': unitLengthCm,
          'unit_width_cm': unitWidthCm,
          'unit_height_cm': unitHeightCm,
          'status': status == 'live' || submitForReview ? 'pending' : 'draft',
          'review_note': null,
          'reviewed_by': null,
          'reviewed_at': null,
        })
        .eq('id', productId)
        .eq('vendor_id', user.id)
        .inFilter('status', ['draft', 'rejected', 'live'])
        .select('id')
        .maybeSingle();
    if (updated == null) {
      throw StateError('Product could not be updated. Refresh and retry.');
    }
    if (selected.isNotEmpty) {
      final deleted = await _client
          .from('product_images')
          .delete()
          .eq('product_id', productId)
          .inFilter(
            'id',
            selected.map((image) => image['id'] as String).toList(),
          )
          .select('id');
      if (deleted.length != selected.length) {
        throw StateError(
          'Product saved, but selected images could not be removed.',
        );
      }
      final paths = selected
          .map((image) => image['storage_path'] as String)
          .toList();
      await _client.storage.from('product-images').remove(paths);
    }

    if (images.isNotEmpty) {
      try {
        await _uploadProductImages(
          productId,
          images,
          startPosition: currentImages.length - selected.length,
        );
      } catch (error) {
        throw StateError('Product saved, but image upload failed: $error');
      }
    }
  }

  Future<void> deleteVendorProduct(String productId) async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Sign in to manage products.');
    final product = await getVendorProduct(productId);
    if (!['draft', 'rejected'].contains(product['status'])) {
      throw StateError('Only drafts and rejected products can be deleted.');
    }
    final images = (product['product_images'] as List? ?? const [])
        .map((image) => Map<String, dynamic>.from(image as Map))
        .toList();
    final paths = images
        .map((image) => image['storage_path'] as String)
        .toList();
    if (paths.isNotEmpty) {
      await _client.storage.from('product-images').remove(paths);
    }
    final deleted = await _client
        .from('products')
        .delete()
        .eq('id', productId)
        .eq('vendor_id', user.id)
        .inFilter('status', ['draft', 'rejected'])
        .select('id');
    if (deleted.isEmpty) throw StateError('Product could not be deleted.');
  }

  Future<void> _uploadProductImages(
    String productId,
    List<XFile> images, {
    int startPosition = 0,
  }) async {
    if (images.length > 3) throw StateError('Choose no more than 3 images.');
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Sign in to upload product images.');
    final uploadedPaths = <String>[];
    try {
      for (var index = 0; index < images.length; index++) {
        final bytes = await images[index].readAsBytes();
        if (bytes.length > 1363148) {
          throw StateError('Each product image must be 1.3 MB or smaller.');
        }
        final mime = _imageMime(bytes);
        if (mime == null) {
          throw StateError('Images must be JPG, PNG or WebP files.');
        }
        final extension = switch (mime) {
          'image/jpeg' => 'jpg',
          'image/png' => 'png',
          _ => 'webp',
        };
        final random = Random.secure();
        final suffix = List.generate(
          16,
          (_) => random.nextInt(16).toRadixString(16),
        ).join();
        final path =
            '${user.id}/$productId/${DateTime.now().microsecondsSinceEpoch}-$suffix.$extension';
        await _client.storage
            .from('product-images')
            .uploadBinary(
              path,
              bytes,
              fileOptions: FileOptions(contentType: mime, upsert: false),
            );
        uploadedPaths.add(path);
        await _client.from('product_images').insert({
          'product_id': productId,
          'storage_path': path,
          'position': startPosition + index,
        });
      }
    } catch (error) {
      if (uploadedPaths.isNotEmpty) {
        await _client.storage.from('product-images').remove(uploadedPaths);
        await _client
            .from('product_images')
            .delete()
            .eq('product_id', productId)
            .inFilter('storage_path', uploadedPaths);
      }
      rethrow;
    }
  }

  String? _imageMime(List<int> bytes) {
    if (bytes.length >= 3 &&
        bytes[0] == 0xff &&
        bytes[1] == 0xd8 &&
        bytes[2] == 0xff) {
      return 'image/jpeg';
    }
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4e &&
        bytes[3] == 0x47 &&
        bytes[4] == 0x0d &&
        bytes[5] == 0x0a &&
        bytes[6] == 0x1a &&
        bytes[7] == 0x0a) {
      return 'image/png';
    }
    if (bytes.length >= 12 &&
        String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
        String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP') {
      return 'image/webp';
    }
    return null;
  }
}
