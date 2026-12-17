import 'package:flutter_test/flutter_test.dart';
import 'package:spacimore_mobile/core/backend/marketplace_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('catalog products retain prices, options and image URLs', () {
    final client = SupabaseClient('https://example.supabase.co', 'public-key');
    final product = MarketplaceProduct.fromRow({
      'id': 'product-1',
      'name': 'Shirt',
      'price_kobo': 12345,
      'stock_quantity': 3,
      'categories': {'name': 'Fashion'},
      'color_options': ['Blue', 'Green'],
      'size_options': ['M', 'L'],
      'product_images': [
        {'storage_path': 'vendor/shirt.jpg'},
      ],
    }, client);

    expect(product.price, 123.45);
    expect(product.colorOptions, ['Blue', 'Green']);
    expect(product.sizeOptions, ['M', 'L']);
    expect(product.imageUrl, contains('product-images/vendor/shirt.jpg'));
    client.dispose();
  });
}
