import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spacimore_mobile/core/backend/marketplace_repository.dart';
import 'package:spacimore_mobile/features/marketplace/presentation/models/vendor_order.dart';
import 'package:spacimore_mobile/features/marketplace/presentation/screens/vendor_orders_screen.dart';
import 'package:spacimore_mobile/features/marketplace/presentation/screens/vendor_analytics_screen.dart';
import 'package:spacimore_mobile/features/marketplace/presentation/screens/vendor_profile_screen.dart';

Map<String, dynamic> item(
  String orderId,
  String name,
  int line,
  int subtotal, {
  String status = 'processing',
  String payment = 'paid',
}) => {
  'order_id': orderId,
  'order_status': status,
  'payment_status': payment,
  'created_at': DateTime.now().toIso8601String(),
  'product_name': name,
  'unit_price_kobo': line,
  'quantity': 1,
  'line_total_kobo': line,
  'vendor_subtotal_kobo': subtotal,
  'selected_options': {'color': 'Blue', 'size': 'M'},
};

class _Repository extends MarketplaceRepository {
  final rows = [
    item('12345678-0000', 'Shirt', 10000, 9000),
    item('12345678-0000', 'Shoes', 20000, 18000),
    item('87654321-0000', 'Other', 5000, 4500, status: 'cancelled'),
  ];
  String? savedName;
  Map<String, String> savedBusinessFields = {};
  Map<String, dynamic> profileRow = {
    'store_name': 'Old store',
    'contact_email': 'vendor@example.com',
    'contact_phone': '08012345678',
    'verification_status': 'approved',
    'seller_type': 'individual',
  };

  @override
  Future<List<Map<String, dynamic>>> getVendorOrders() async => rows;

  @override
  Future<List<Map<String, dynamic>>> getVendorProducts() async => [
    {'status': 'live', 'stock_quantity': 4},
  ];

  @override
  Future<Map<String, dynamic>> getVendorStoreProfile() async => profileRow;

  @override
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
    savedName = storeName;
    savedBusinessFields = businessFields;
  }
}

void main() {
  test('summarizes all order lines and uses web gross-sales rules', () {
    final repository = _Repository();
    final orders = VendorOrder.fromRows(repository.rows);
    expect(orders.length, 2);
    expect(orders.first.subtotalKobo, 27000);
    expect(orders.first.items.length, 2);
    expect(vendorGrossSalesKobo(repository.rows), 30000);
  });

  testWidgets('orders show all items and selected options', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: VendorOrdersScreen(repository: _Repository())),
    );
    await tester.pumpAndSettle();
    expect(find.text('2 items · paid · processing'), findsOneWidget);
    expect(find.text('₦270.00'), findsOneWidget);
    await tester.tap(find.text('Order #12345678'));
    await tester.pumpAndSettle();
    expect(find.text('Shirt'), findsOneWidget);
    expect(find.text('Shoes'), findsOneWidget);
    expect(find.textContaining('Color: Blue'), findsNWidgets(2));
  });

  testWidgets('analytics show seller metrics and seven-day gross sales', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: VendorAnalyticsScreen(repository: _Repository())),
    );
    await tester.pumpAndSettle();
    expect(find.text('Gross sales'), findsOneWidget);
    expect(find.text('₦300.00'), findsNWidgets(2));
    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('Low stock'), findsOneWidget);
  });

  testWidgets('store profile validates and saves changes', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _Repository();
    await tester.pumpWidget(
      MaterialApp(home: VendorProfileScreen(repository: repository)),
    );
    await tester.pumpAndSettle();
    final name = find.widgetWithText(TextFormField, 'Store name');
    await tester.enterText(name, 'X');
    final save = find.text('Save profile');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Enter at least 2 characters.'), findsOneWidget);
    expect(repository.savedName, isNull);
    await tester.enterText(name, 'New store');
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(repository.savedName, 'New store');
    expect(find.text('Profile saved.'), findsOneWidget);
  });

  testWidgets('business profile edits web-shared contact fields', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _Repository()
      ..profileRow = {
        ..._Repository().profileRow,
        'seller_type': 'business',
        'business_contact_name': 'Vendor contact',
        'business_contact_email': 'contact@example.com',
        'business_contact_phone': '08012345678',
        'preferred_contact_method': 'email',
      };
    await tester.pumpWidget(
      MaterialApp(home: VendorProfileScreen(repository: repository)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Business contact name'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Business website'),
      'https://vendor.example',
    );
    final save = find.text('Save profile');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(
      repository.savedBusinessFields['business_website'],
      'https://vendor.example',
    );
    expect(
      repository.savedBusinessFields['business_contact_name'],
      'Vendor contact',
    );
  });
}
