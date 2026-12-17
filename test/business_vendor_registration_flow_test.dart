import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spacimore_mobile/features/auth/presentation/screens/create_account_screen.dart';
import 'package:spacimore_mobile/features/marketplace/presentation/screens/business_vendor_add_product_screen.dart';
import 'package:spacimore_mobile/features/marketplace/presentation/screens/business_vendor_product_management_screen.dart';

void main() {
  testWidgets('business vendor can complete registration and add a product', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(home: CreateAccountRoleScreen(onLogin: () {})),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Marketplace'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Register as a vendor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Business Vendor'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Vendor!'), findsOneWidget);
    expect(find.text('What You’ll Need'), findsOneWidget);
    expect(find.text('Step 1 of 12'), findsNothing);
    await _tap(tester, 'Continue');
    expect(find.text('Business Information'), findsOneWidget);

    await _enterTextVisible(
      tester,
      find.byType(TextFormField).at(0),
      'Taylor Trading Ltd',
    );
    await _tapVisible(
      tester,
      find.byType(DropdownButtonFormField<String>).at(0),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fashion & Apparel').last);
    await tester.pumpAndSettle();
    await _tapVisible(
      tester,
      find.byType(DropdownButtonFormField<String>).at(1),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Limited Liability Company').last);
    await tester.pumpAndSettle();
    await _enterTextVisible(
      tester,
      find.byType(TextFormField).at(1),
      'A family-owned business.',
    );
    await _tapVisible(
      tester,
      find.byType(DropdownButtonFormField<String>).at(2),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('1-3 years').last);
    await tester.pumpAndSettle();
    await _tap(tester, 'Next');
    expect(find.text('Owner’s Personal Information'), findsOneWidget);
    await _enterTextVisible(
      tester,
      find.byType(TextFormField).at(0),
      'Taylor Owner',
    );
    await _enterTextVisible(
      tester,
      find.byType(TextFormField).at(1),
      'taylor@example.com',
    );
    await _tapVisible(tester, find.byType(TextFormField).at(2));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15').last);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await _tapVisible(
      tester,
      find.byType(DropdownButtonFormField<String>).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Female').last);
    await tester.pumpAndSettle();
    await _enterTextVisible(
      tester,
      find.byType(TextFormField).at(3),
      '8001234567',
    );
    await _tap(tester, 'Continue');

    expect(find.text('Business Contact Information'), findsOneWidget);
    await _enterTextVisible(
      tester,
      find.byType(TextFormField).at(0),
      '8001234567',
    );
    await _enterTextVisible(
      tester,
      find.byType(TextFormField).at(1),
      '8007654321',
    );
    await _enterTextVisible(
      tester,
      find.byType(TextFormField).at(2),
      'contact@taylor.example',
    );
    await _enterTextVisible(
      tester,
      find.byType(TextFormField).at(3),
      'https://taylor.example',
    );
    await _tap(tester, 'Continue');

    expect(find.text('Business Address Information'), findsOneWidget);
    expect(find.text('Step 5 of 12'), findsNothing);
    await _enterTextVisible(
      tester,
      find.byType(TextFormField).at(0),
      '12 Main Street',
    );
    await _enterTextVisible(tester, find.byType(TextFormField).at(1), 'Lagos');
    await _tapVisible(
      tester,
      find.byType(DropdownButtonFormField<String>).at(0),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abia State').last);
    await tester.pumpAndSettle();
    await _tapVisible(
      tester,
      find.byType(DropdownButtonFormField<String>).at(1),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nigeria').last);
    await tester.pumpAndSettle();
    await _enterTextVisible(tester, find.byType(TextFormField).at(2), '100001');
    await _tap(tester, 'Continue');

    expect(find.text('Business Category & Product Type'), findsOneWidget);
    expect(find.text('Popular Categories'), findsOneWidget);
    await tester.ensureVisible(find.text('Electronics').first);
    await tester.tap(find.text('Electronics').first);
    await tester.pumpAndSettle();
    await _tapVisible(
      tester,
      find.byType(DropdownButtonFormField<String>).at(1),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Physical Products').last);
    await tester.pumpAndSettle();
    await _tap(tester, 'Continue');

    expect(find.text('Business Documents & Verification'), findsOneWidget);
    expect(find.text('Business Registration Certificate *'), findsOneWidget);
    expect(find.text('Owner’s ID Card *'), findsOneWidget);
    expect(find.text('Your information is secure'), findsOneWidget);
    expect(find.text('Step 7 of 12'), findsNothing);
    await _tap(tester, 'Continue');

    expect(find.text('Bank & Payout Information'), findsOneWidget);
    expect(find.text('Basic Info'), findsOneWidget);
    expect(find.text('Bank Info'), findsOneWidget);
    expect(
      find.text(
        'Make sure the account name matches the bank account details to avoid payment delays.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Access Bank').last);
    await tester.pumpAndSettle();
    await _enterTextVisible(
      tester,
      find.byType(TextFormField).at(0),
      '0123456789',
    );
    await _enterTextVisible(
      tester,
      find.byType(TextFormField).at(1),
      'Taylor Trading Ltd',
    );
    await _tap(tester, 'Save Bank Details');

    expect(find.text('Password Creation & Account Security'), findsOneWidget);
    expect(find.text('Minimum 8 characters'), findsOneWidget);
    expect(find.text('Include special character (@, #, etc.)'), findsOneWidget);
    await _enterTextVisible(
      tester,
      find.byType(TextFormField).at(0),
      'weakpass1',
    );
    await _enterTextVisible(
      tester,
      find.byType(TextFormField).at(1),
      'weakpass1',
    );
    await _tap(tester, 'Continue');
    expect(find.text('Meet all password requirements'), findsOneWidget);
    expect(find.text('Password Creation & Account Security'), findsOneWidget);

    const strongPassword = 'StrongPass1!';
    await _enterTextVisible(
      tester,
      find.byType(TextFormField).at(0),
      strongPassword,
    );
    await _enterTextVisible(
      tester,
      find.byType(TextFormField).at(1),
      strongPassword,
    );
    await _tap(tester, 'Continue');

    expect(find.text('Email Verification'), findsOneWidget);
    const verificationCode = '123456';
    for (var index = 0; index < verificationCode.length; index++) {
      final key = index == 0
          ? const ValueKey('business-vendor-verification-code')
          : ValueKey('business-vendor-verification-code-$index');
      await tester.enterText(
        find.byKey(key),
        verificationCode.substring(index, index + 1),
      );
      await tester.pump();
    }
    await _tap(tester, 'Verify Email');

    expect(find.text('Registration Successful!'), findsOneWidget);
    expect(find.text('Welcome to MarketPlace!'), findsOneWidget);
    await _tap(tester, 'Go to Dashboard');
    expect(find.text('Taylor Trading Ltd'), findsOneWidget);
    await tester.tap(find.text('Add\nProducts'));
    await tester.pumpAndSettle();
    expect(find.text('Add New Product'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'New Item');
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Electronics').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(1), '25000');
    await tester.enterText(find.byType(TextFormField).at(2), '5');
    await tester.enterText(
      find.byType(TextFormField).at(3),
      'A new electronic item.',
    );
    await _tap(tester, 'Add Product');

    expect(find.text('Product Management'), findsOneWidget);
    expect(find.text('New Item'), findsOneWidget);
    expect(find.text('₦25000'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('business product screens fit without layout exceptions', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: BusinessVendorProductManagementScreen(
          storeName: 'Taylor Trading Ltd',
          initialProducts: [],
        ),
      ),
    );
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      const MaterialApp(
        home: BusinessVendorAddProductScreen(storeName: 'Taylor Trading Ltd'),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}

Future<void> _tap(WidgetTester tester, String label) async {
  final finder = find.widgetWithText(FilledButton, label);
  tester.testTextInput.hide();
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  for (var attempt = 0; attempt < 5; attempt++) {
    if (finder.evaluate().isEmpty) {
      await tester.drag(find.byType(ListView).last, const Offset(0, -260));
      await tester.pumpAndSettle();
      continue;
    }
    final rect = tester.getRect(finder);
    if (rect.top >= 0 && rect.bottom <= tester.view.physicalSize.height - 150) {
      break;
    }
    await tester.drag(
      find.byType(ListView).last,
      Offset(
        0,
        rect.bottom > tester.view.physicalSize.height - 150 ? -260 : 260,
      ),
    );
    await tester.pumpAndSettle();
  }
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
  final exception = tester.takeException();
  expect(exception, isNull, reason: 'after tapping $label');
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _enterTextVisible(
  WidgetTester tester,
  Finder finder,
  String value,
) async {
  await tester.ensureVisible(finder);
  await tester.enterText(finder, value);
}
