import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/backend/marketplace_repository.dart';
import '../../../../core/backend/supabase_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';
import '../models/business_vendor_product.dart';
import 'business_vendor_components.dart';

class BusinessVendorAddProductScreen extends StatefulWidget {
  const BusinessVendorAddProductScreen({
    required this.storeName,
    this.product,
    this.repository,
    super.key,
  });

  final String storeName;
  final Map<String, dynamic>? product;
  final MarketplaceRepository? repository;

  @override
  State<BusinessVendorAddProductScreen> createState() =>
      _BusinessVendorAddProductScreenState();
}

class _BusinessVendorAddProductScreenState
    extends State<BusinessVendorAddProductScreen> {
  static const _previewCategories = [
    'Fashion',
    'Electronics',
    'Home & Living',
    'Beauty & Personal Care',
    'Groceries & Beverages',
    'Sports & Outdoors',
    'Other',
  ];

  late final MarketplaceRepository _repository;
  List<String> _categories = List.of(_previewCategories);
  final Map<String, String> _categoryIds = {};
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _colorsController = TextEditingController();
  final _sizesController = TextEditingController();
  final _unitWeightController = TextEditingController();
  final _unitLengthController = TextEditingController();
  final _unitWidthController = TextEditingController();
  final _unitHeightController = TextEditingController();
  final _picker = ImagePicker();
  final List<XFile> _newImages = [];
  final Set<String> _removedImageIds = {};
  List<Map<String, dynamic>> _existingImages = [];
  String _category = '';
  String? _categoryError;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _descriptionController.dispose();
    _colorsController.dispose();
    _sizesController.dispose();
    _unitWeightController.dispose();
    _unitLengthController.dispose();
    _unitWidthController.dispose();
    _unitHeightController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? MarketplaceRepository();
    final product = widget.product;
    if (product != null) {
      _nameController.text = product['name'] as String? ?? '';
      _priceController.text = ((product['price_kobo'] as num) / 100)
          .toStringAsFixed(2);
      _stockController.text = (product['stock_quantity'] as num)
          .toInt()
          .toString();
      _descriptionController.text = product['description'] as String? ?? '';
      _colorsController.text = _joinOptions(product['color_options']);
      _sizesController.text = _joinOptions(product['size_options']);
      _unitWeightController.text = _measurementText(product['unit_weight_kg']);
      _unitLengthController.text = _measurementText(product['unit_length_cm']);
      _unitWidthController.text = _measurementText(product['unit_width_cm']);
      _unitHeightController.text = _measurementText(product['unit_height_cm']);
      final category = product['categories'];
      _category = category is Map<String, dynamic>
          ? category['name'] as String? ?? ''
          : '';
      if (_category.isNotEmpty && !_categories.contains(_category)) {
        _categories.add(_category);
      }
      _existingImages =
          (product['product_images'] as List? ?? const [])
              .map((image) => Map<String, dynamic>.from(image as Map))
              .toList()
            ..sort(
              (a, b) => (a['position'] as num).compareTo(b['position'] as num),
            );
    }
    if (SupabaseConfig.isConfigured) _loadCategories();
  }

  bool get _editing => widget.product != null;

  String _joinOptions(Object? options) =>
      options is List ? options.whereType<String>().join(', ') : '';

  String _measurementText(Object? value) =>
      value is num ? value.toString() : '';

  String? _validateShippingMeasurements(String? _) {
    final values = [
      _unitWeightController.text.trim(),
      _unitLengthController.text.trim(),
      _unitWidthController.text.trim(),
      _unitHeightController.text.trim(),
    ];
    if (values.every((value) => value.isEmpty)) return null;
    if (values.any((value) => value.isEmpty)) {
      return 'Enter weight and all dimensions, or leave all blank.';
    }
    for (final value in values) {
      final measurement = double.tryParse(value);
      if (measurement == null ||
          !measurement.isFinite ||
          measurement <= 0 ||
          measurement > 100000 ||
          (value.contains('.') && value.split('.').last.length > 3)) {
        return 'Use positive measurements with at most 3 decimal places.';
      }
    }
    return null;
  }

  List<String> _splitOptions(String value) => value
      .split(',')
      .map((option) => option.trim())
      .where((option) => option.isNotEmpty)
      .toSet()
      .take(20)
      .toList();

  double? _optionalMeasurement(String value) =>
      value.trim().isEmpty ? null : double.parse(value.trim());

  String? _validateOptions(String? value) {
    final options = (value ?? '')
        .split(',')
        .map((option) => option.trim())
        .where((option) => option.isNotEmpty)
        .toSet();
    return options.length > 20 ? 'Enter no more than 20 options.' : null;
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await _repository.getVendorCategories();
      if (mounted) {
        setState(() {
          _categories = categories.map((item) => item['name']!).toList();
          _categoryIds
            ..clear()
            ..addEntries(
              categories.map((item) => MapEntry(item['name']!, item['id']!)),
            );
          final current = widget.product?['categories'];
          if (current is Map<String, dynamic>) {
            final name = current['name'] as String?;
            if (name != null && !_categories.contains(name)) {
              _categories.add(name);
            }
          }
        });
      }
    } catch (error) {
      if (mounted) setState(() => _categoryError = error.toString());
    }
  }

  Future<void> _saveProduct({bool submitForReview = false}) async {
    if (!_formKey.currentState!.validate()) return;
    if (SupabaseConfig.isConfigured) {
      setState(() => _saving = true);
      try {
        late Map<String, dynamic> row;
        if (_editing) {
          await _repository.updateVendorProduct(
            productId: widget.product!['id'] as String,
            name: _nameController.text,
            description: _descriptionController.text,
            priceKobo: (double.parse(_priceController.text.trim()) * 100)
                .round(),
            stock: int.parse(_stockController.text.trim()),
            categoryId:
                _categoryIds[_category] ??
                (widget.product!['category_id'] as String?),
            colorOptions: _splitOptions(_colorsController.text),
            sizeOptions: _splitOptions(_sizesController.text),
            unitWeightKg: _optionalMeasurement(_unitWeightController.text),
            unitLengthCm: _optionalMeasurement(_unitLengthController.text),
            unitWidthCm: _optionalMeasurement(_unitWidthController.text),
            unitHeightCm: _optionalMeasurement(_unitHeightController.text),
            images: _newImages,
            removeImageIds: _removedImageIds.toList(),
            submitForReview: submitForReview,
          );
          row = await _repository.getVendorProduct(
            widget.product!['id'] as String,
          );
        } else {
          row = await _repository.createVendorProduct(
            name: _nameController.text,
            category: _category,
            priceKobo: (double.parse(_priceController.text.trim()) * 100)
                .round(),
            stock: int.parse(_stockController.text.trim()),
            description: _descriptionController.text,
            images: _newImages,
            colorOptions: _splitOptions(_colorsController.text),
            sizeOptions: _splitOptions(_sizesController.text),
            unitWeightKg: _optionalMeasurement(_unitWeightController.text),
            unitLengthCm: _optionalMeasurement(_unitLengthController.text),
            unitWidthCm: _optionalMeasurement(_unitWidthController.text),
            unitHeightCm: _optionalMeasurement(_unitHeightController.text),
            submitForReview: submitForReview,
          );
          if (_newImages.isNotEmpty) {
            row = await _repository.getVendorProduct(row['id'] as String);
          }
        }
        final category = row['categories'];
        final productImages =
            (row['product_images'] as List? ?? const [])
                .whereType<Map>()
                .where((image) => image['storage_path'] is String)
                .toList()
              ..sort(
                (a, b) => ((a['position'] as num?) ?? 0).compareTo(
                  (b['position'] as num?) ?? 0,
                ),
              );
        if (!mounted) return;
        Navigator.of(context).pop(
          BusinessVendorProduct(
            id: row['id'] as String,
            name: row['name'] as String,
            category: category is Map<String, dynamic>
                ? category['name'] as String? ?? _category
                : _category,
            price: (row['price_kobo'] as num) / 100,
            stock: (row['stock_quantity'] as num).toInt(),
            persistedStatus: row['status'] == 'pending'
                ? 'Pending review'
                : row['status'] == 'live'
                ? 'Active'
                : row['status'] == 'rejected'
                ? 'Rejected'
                : 'Draft',
            reviewNote: row['review_note'] as String?,
            imageUrl: productImages.isEmpty
                ? null
                : _repository.productImageUrl(
                    productImages.first['storage_path'] as String,
                  ),
          ),
        );
      } catch (error) {
        if (mounted) {
          showAppNotice(
            context,
            error.toString().replaceFirst('Bad state: ', ''),
          );
        }
      } finally {
        if (mounted) setState(() => _saving = false);
      }
      return;
    }
    final product = BusinessVendorProduct(
      id: widget.product?['id'] as String?,
      name: _nameController.text.trim(),
      category: _category,
      price: double.parse(_priceController.text.trim()),
      stock: int.parse(_stockController.text.trim()),
      description: _descriptionController.text.trim(),
      persistedStatus: (submitForReview || widget.product?['status'] == 'live')
          ? 'Pending review'
          : 'Draft',
    );
    Navigator.of(context).pop(product);
  }

  Future<void> _pickImages() async {
    final remaining =
        3 -
        (_existingImages.length - _removedImageIds.length + _newImages.length);
    if (remaining <= 0) {
      showAppNotice(context, 'A product can have at most 3 images.');
      return;
    }
    try {
      final images = await _picker.pickMultiImage(
        limit: remaining,
        imageQuality: 85,
        maxWidth: 2000,
        maxHeight: 2000,
      );
      if (!mounted || images.isEmpty) return;
      setState(() => _newImages.addAll(images.take(remaining)));
    } catch (error) {
      if (mounted) {
        showAppNotice(context, 'Images could not be selected: $error');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFBFF),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
            children: [
              BusinessVendorHeader(onBack: () => Navigator.of(context).pop()),
              const SizedBox(height: 16),
              BusinessVendorPageTitle(
                title: _editing ? 'Edit Product' : 'Add New Product',
                subtitle: _editing
                    ? 'Update your listing details, options, and images.'
                    : 'List your product and reach more customers.',
              ),
              const SizedBox(height: 18),
              _imageUploadPanel(context),
              if (_categoryError != null)
                Text('Could not load categories: $_categoryError'),
              const SizedBox(height: 16),
              _input(
                controller: _nameController,
                label: 'Product Name *',
                hint: 'Enter product name',
                icon: Icons.sell_outlined,
                validator: (value) {
                  final name = value?.trim() ?? '';
                  if (name.length < 2) return 'Enter at least 2 characters.';
                  if (name.length > 160) return 'Product name is too long.';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              _categoryField(),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _input(
                      controller: _priceController,
                      label: 'Price (₦) *',
                      hint: 'Enter price',
                      icon: Icons.currency_exchange,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (value) {
                        final price = double.tryParse(value ?? '');
                        if (price == null ||
                            !price.isFinite ||
                            price <= 0 ||
                            price > 1000000000) {
                          return 'Enter a valid price';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _input(
                      controller: _stockController,
                      label: 'Stock Quantity *',
                      hint: 'Enter quantity',
                      icon: Icons.inventory_2_outlined,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        final stock = int.tryParse(value ?? '');
                        if (stock == null || stock < 0 || stock > 999999) {
                          return 'Enter a valid quantity';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _input(
                controller: _descriptionController,
                label: 'Product Description *',
                hint: 'Describe your product...',
                icon: Icons.description_outlined,
                maxLines: 4,
                maxLength: 5000,
                validator: (value) => requiredFieldValidator(
                  value,
                  'Enter a product description',
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Shipping measurements (optional)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              const Text(
                'Enter the packed unit weight and dimensions. Shipbubble booking requires all four values.',
                style: TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 10),
              _input(
                controller: _unitWeightController,
                label: 'Unit weight (kg)',
                hint: 'e.g. 0.5',
                icon: Icons.scale_outlined,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: _validateShippingMeasurements,
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _input(
                      controller: _unitLengthController,
                      label: 'Unit length (cm)',
                      hint: 'e.g. 20',
                      icon: Icons.straighten_outlined,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: _validateShippingMeasurements,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _input(
                      controller: _unitWidthController,
                      label: 'Unit width (cm)',
                      hint: 'e.g. 15',
                      icon: Icons.straighten_outlined,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: _validateShippingMeasurements,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _input(
                controller: _unitHeightController,
                label: 'Unit height (cm)',
                hint: 'e.g. 5',
                icon: Icons.straighten_outlined,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: _validateShippingMeasurements,
              ),
              const SizedBox(height: 14),
              _input(
                controller: _colorsController,
                label: 'Colors (optional)',
                hint: 'Black, White, Navy',
                icon: Icons.palette_outlined,
                validator: (value) => _validateOptions(value),
                maxLength: 819,
              ),
              const SizedBox(height: 14),
              _input(
                controller: _sizesController,
                label: 'Sizes (optional)',
                hint: 'S, M, L, XL',
                icon: Icons.straighten_outlined,
                validator: (value) => _validateOptions(value),
                maxLength: 819,
              ),
              const Padding(
                padding: EdgeInsets.only(top: 5),
                child: Text(
                  'Separate options with commas. All choices share this product’s price and stock.',
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                height: 56,
                child: FilledButton(
                  onPressed: _saving
                      ? null
                      : () => _saveProduct(
                          submitForReview:
                              _editing && widget.product!['status'] == 'live',
                        ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.onboardingPurple,
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: Text(
                    _saving
                        ? 'Saving...'
                        : _editing && widget.product!['status'] == 'live'
                        ? 'Save and submit for review'
                        : _editing
                        ? 'Save changes'
                        : 'Add Product',
                  ),
                ),
              ),
              if (!(_editing && widget.product!['status'] == 'live')) ...[
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: _saving
                      ? null
                      : () => _saveProduct(submitForReview: true),
                  child: Text(_saving ? 'Submitting...' : 'Submit for review'),
                ),
              ],
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  'Cancel',
                  style: TextStyle(
                    color: AppColors.deepPurple,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _imageUploadPanel(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF8FF),
        border: Border.all(color: AppColors.onboardingPurple, width: 1.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final image in _existingImages) _existingImageTile(image),
              for (final image in _newImages) _newImageTile(image),
            ],
          ),
          TextButton.icon(
            onPressed: _pickImages,
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: Text(
              _existingImages.isEmpty && _newImages.isEmpty
                  ? 'Choose product images'
                  : 'Add or replace images',
            ),
          ),
          const Text(
            'Up to 3 images. JPG, PNG or WebP; maximum 1.3 MB each.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.deepPurple, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _existingImageTile(Map<String, dynamic> image) {
    final path = image['storage_path'] as String;
    return SizedBox(
      width: 84,
      height: 94,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Opacity(
            opacity: _removedImageIds.contains(image['id']) ? 0.35 : 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                _repository.productImageUrl(path),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Icon(Icons.broken_image),
              ),
            ),
          ),
          Align(
            alignment: Alignment.topRight,
            child: IconButton.filled(
              visualDensity: VisualDensity.compact,
              onPressed: () => setState(() {
                final id = image['id'] as String;
                if (_removedImageIds.contains(id)) {
                  final kept =
                      _existingImages.length -
                      _removedImageIds.length +
                      _newImages.length;
                  if (kept >= 3) {
                    showAppNotice(
                      context,
                      'A product can have at most 3 images.',
                    );
                    return;
                  }
                  _removedImageIds.remove(id);
                } else {
                  _removedImageIds.add(id);
                }
              }),
              icon: Icon(
                _removedImageIds.contains(image['id'])
                    ? Icons.undo
                    : Icons.close,
                size: 16,
              ),
              tooltip: _removedImageIds.contains(image['id'])
                  ? 'Keep image'
                  : 'Remove image',
            ),
          ),
        ],
      ),
    );
  }

  Widget _newImageTile(XFile image) => SizedBox(
    width: 84,
    height: 94,
    child: Stack(
      fit: StackFit.expand,
      children: [
        FutureBuilder<Uint8List>(
          future: image.readAsBytes(),
          builder: (context, snapshot) => snapshot.hasData
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.memory(snapshot.data!, fit: BoxFit.cover),
                )
              : const Center(child: CircularProgressIndicator()),
        ),
        Align(
          alignment: Alignment.topRight,
          child: IconButton.filled(
            visualDensity: VisualDensity.compact,
            onPressed: () => setState(() => _newImages.remove(image)),
            icon: const Icon(Icons.close, size: 16),
            tooltip: 'Remove selected image',
          ),
        ),
      ],
    ),
  );

  Widget _input({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    int maxLines = 1,
    int? maxLength,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 7),
          child: Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          maxLines: maxLines,
          maxLength: maxLength,
          inputFormatters: keyboardType == TextInputType.number
              ? [FilteringTextInputFormatter.digitsOnly]
              : null,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.muted),
            prefixIcon: Icon(icon, color: AppColors.onboardingPurple),
            alignLabelWithHint: maxLines > 1,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFCEB6F9)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFCEB6F9)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: AppColors.onboardingPurple,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _categoryField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 2, bottom: 7),
          child: Text(
            'Category *',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: _category.isEmpty ? null : _category,
          validator: (value) => value == null ? 'Select a category' : null,
          decoration: InputDecoration(
            hintText: 'Select category',
            prefixIcon: const Icon(
              Icons.grid_view_rounded,
              color: AppColors.onboardingPurple,
            ),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFCEB6F9)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFCEB6F9)),
            ),
          ),
          items: [
            for (final category in _categories)
              DropdownMenuItem(value: category, child: Text(category)),
          ],
          onChanged: (value) => setState(() => _category = value ?? ''),
        ),
      ],
    );
  }
}
