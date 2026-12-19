import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spacimore_mobile/core/backend/marketplace_repository.dart';
import 'package:spacimore_mobile/features/marketplace/presentation/models/business_vendor_product.dart';
import 'package:spacimore_mobile/features/marketplace/presentation/screens/business_vendor_product_management_screen.dart';

class _VendorRepository extends MarketplaceRepository {
  int? savedStock;
  String? submittedId;

  @override
  Future<void> updateVendorProductStock(String productId, int stock) async {
    savedStock = stock;
  }

  @override
  Future<void> submitVendorProduct(String productId) async {
    submittedId = productId;
  }

  @override
  Future<Map<String, dynamic>> getVendorProduct(String productId) async => {
    'id': productId,
    'name': 'Live product',
    'description': 'Current description',
    'price_kobo': 10000,
    'stock_quantity': 5,
    'status': 'live',
    'review_note': null,
    'category_id': 'category-1',
    'color_options': ['Blue'],
    'size_options': ['M'],
    'categories': {'name': 'Fashion'},
    'product_images': const [],
  };
}

void main() {
  testWidgets('vendor can update stock and submit a draft', (tester) async {
    tester.view.physicalSize = const Size(500, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _VendorRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: BusinessVendorProductManagementScreen(
          storeName: 'Test store',
          repository: repository,
          initialProducts: const [
            BusinessVendorProduct(
              id: 'product-1',
              name: 'Test product',
              category: 'Fashion',
              price: 100,
              stock: 5,
              persistedStatus: 'Draft',
            ),
          ],
        ),
      ),
    );
    final actions = find.byTooltip('Product actions');
    await tester.ensureVisible(actions);
    await tester.tap(actions);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Update stock'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '1000000');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a whole number from 0 to 999999.'), findsOneWidget);
    expect(repository.savedStock, isNull);
    await tester.enterText(find.byType(TextFormField), '12');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repository.savedStock, 12);
    expect(find.text('Stock: 12'), findsOneWidget);

    await tester.tap(actions);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit for review'));
    await tester.pumpAndSettle();
    expect(repository.submittedId, 'product-1');
    expect(find.text('Pending review'), findsNWidgets(2));
  });

  testWidgets('vendor can edit a live product and it returns to review', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(500, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _VendorRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: BusinessVendorProductManagementScreen(
          storeName: 'Test store',
          repository: repository,
          initialProducts: const [
            BusinessVendorProduct(
              id: 'product-live',
              name: 'Live product',
              category: 'Fashion',
              price: 100,
              stock: 5,
              persistedStatus: 'Active',
            ),
          ],
        ),
      ),
    );
    final actions = find.byTooltip('Product actions');
    await tester.ensureVisible(actions);
    await tester.tap(actions);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit product'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Product'), findsOneWidget);
    final name = find.byType(TextFormField).first;
    await tester.ensureVisible(name);
    await tester.enterText(name, 'Updated product');
    final save = find.text('Save and submit for review');
    final formList = find.descendant(
      of: find.byType(Form).last,
      matching: find.byType(ListView),
    ).first;
    await tester.scrollUntilVisible(
      save,
      300,
      scrollable: find.descendant(
        of: formList,
        matching: find.byType(Scrollable),
      ).first,
    );
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Updated product'), findsOneWidget);
    expect(find.text('Pending review'), findsNWidgets(2));
  });

  testWidgets(
    'status filters show rejection reason and out-of-stock products',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          home: BusinessVendorProductManagementScreen(
            storeName: 'Test store',
            initialProducts: const [
              BusinessVendorProduct(
                id: 'rejected',
                name: 'Rejected product',
                category: 'Fashion',
                price: 100,
                stock: 5,
                persistedStatus: 'Rejected',
                reviewNote: 'Provide a clearer image',
              ),
              BusinessVendorProduct(
                id: 'active',
                name: 'Sold out product',
                category: 'Fashion',
                price: 100,
                stock: 0,
                persistedStatus: 'Active',
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.widgetWithText(ChoiceChip, 'Rejected'));
      await tester.pumpAndSettle();
      expect(find.text('Rejected product'), findsOneWidget);
      expect(
        find.text('Review reason: Provide a clearer image'),
        findsOneWidget,
      );
      expect(find.text('Sold out product'), findsNothing);
      final outOfStock = find.widgetWithText(ChoiceChip, 'Out of Stock');
      await tester.ensureVisible(outOfStock);
      await tester.tap(outOfStock);
      await tester.pumpAndSettle();
      expect(find.text('Sold out product'), findsOneWidget);
      expect(find.text('Rejected product'), findsNothing);
    },
  );
}
