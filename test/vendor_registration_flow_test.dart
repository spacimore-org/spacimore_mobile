import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spacimore_mobile/core/theme/app_colors.dart';
import 'package:spacimore_mobile/features/auth/presentation/screens/create_account_screen.dart';
import 'package:spacimore_mobile/features/auth/presentation/screens/indven_screen6.dart';
import 'package:spacimore_mobile/features/auth/presentation/models/vendor_registration_data.dart';

void main() {
  testWidgets('password screen lays out without overflow', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: IndvenScreen6(
          data: const VendorRegistrationData(),
          onBack: () {},
          onContinue: (_) {},
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'individual vendor can complete the prototype flow and open the store',
    (tester) async {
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
      expect(find.text('Vendor Category'), findsOneWidget);

      await tester.tap(find.text('Individual Vendor'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome Vendor!'), findsOneWidget);
      await _tapFilled(tester, 'Continue');
      _expectNoLayoutException(tester, 'after vendor introduction');

      expect(find.text('Store Name *'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).at(0), 'Taylor Goods');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'Everyday essentials made with care.',
      );
      await _tapFilled(tester, 'Continue');
      _expectNoLayoutException(tester, 'after store information');

      expect(find.text('Owner’s Personal Information'), findsOneWidget);
      _expectActiveProgressStep(tester, 'Owner\nInfo');
      await _tapFilled(tester, 'Continue');
      expect(find.text('Enter the owner’s full name'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).at(0), 'Taylor Owner');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'taylor@example.com',
      );
      await tester.tap(find.byType(TextFormField).at(2));
      await tester.pumpAndSettle();
      await tester.tap(find.text('${DateTime.now().day}').last);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      final genderDropdown = find.byType(DropdownButtonFormField<String>).first;
      await _makeVisible(tester, genderDropdown);
      await tester.tap(genderDropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Female').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(3), '8001234567');
      await _tapFilled(tester, 'Continue');
      _expectNoLayoutException(tester, 'after owner information');

      expect(find.text('Store Media'), findsOneWidget);
      _expectActiveProgressStep(tester, 'Store\nLogo');
      await _tapText(tester, 'Skip for now');
      _expectNoLayoutException(tester, 'after store media');

      expect(find.text('Business Category'), findsOneWidget);
      _expectActiveProgressStep(tester, 'Store\nCategory');
      await tester.tap(find.byType(DropdownButtonFormField<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fashion & Clothing').last);
      await tester.pumpAndSettle();
      _expectNoLayoutException(tester, 'after selecting store category');
      await tester.enterText(
        find.byType(TextFormField).first,
        'Lagos, Nigeria',
      );
      await _tapFilled(tester, 'Continue');
      _expectNoLayoutException(tester, 'after category information');

      expect(find.text('Bank & Payout Information'), findsOneWidget);
      _expectActiveProgressStep(tester, 'Bank\nInfo');
      await tester.tap(find.byType(DropdownButtonFormField<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Access Bank').last);
      await tester.pumpAndSettle();
      _expectNoLayoutException(tester, 'after selecting bank');
      await tester.enterText(find.byType(TextFormField).at(0), '0123456789');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'Taylor Customer',
      );
      await _tapFilled(tester, 'Continue');
      _expectNoLayoutException(tester, 'after bank information');

      expect(find.text('Email Verification'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).first,
        'taylor@example.com',
      );
      _expectNoLayoutException(tester, 'after entering vendor email');
      for (var index = 0; index < 6; index++) {
        await tester.enterText(
          find.byKey(ValueKey('vendor-verification-digit-$index')),
          '123456'[index],
        );
      }
      _expectNoLayoutException(tester, 'after entering vendor code');
      await _tapFilled(tester, 'Verify Email');
      _expectNoLayoutException(tester, 'after email verification');

      expect(find.text('Password Creation & Account Security'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'SecurePass123!',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'SecurePass123!',
      );
      await _tapFilled(tester, 'Continue');
      _expectNoLayoutException(tester, 'after password creation');

      expect(find.text('Store Created'), findsOneWidget);
      expect(find.text('Taylor Goods'), findsOneWidget);
      await _tapFilled(tester, 'Go to Store');
      _expectNoLayoutException(tester, 'after opening store');

      expect(find.text('Welcome back,'), findsOneWidget);
      expect(find.text('Taylor Goods'), findsOneWidget);
      expect(find.text('Recent Orders'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

void _expectNoLayoutException(WidgetTester tester, String phase) {
  expect(tester.takeException(), isNull, reason: phase);
}

void _expectActiveProgressStep(WidgetTester tester, String label) {
  final stepLabel = tester.widget<Text>(find.text(label));
  expect(stepLabel.style?.color, AppColors.onboardingPurple);
  expect(find.text('6'), findsOneWidget);
}

Future<void> _tapFilled(WidgetTester tester, String label) async {
  final finder = find.widgetWithText(FilledButton, label);
  await _makeVisible(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _tapText(WidgetTester tester, String label) async {
  final finder = find.text(label);
  await _makeVisible(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _makeVisible(WidgetTester tester, Finder finder) async {
  for (var attempt = 0; attempt < 4; attempt++) {
    if (finder.evaluate().isEmpty) {
      await tester.drag(find.byType(ListView).last, const Offset(0, -260));
      await tester.pumpAndSettle();
      continue;
    }
    final rect = tester.getRect(finder.first);
    if (rect.top >= 0 && rect.bottom <= tester.view.physicalSize.height) return;
    await tester.drag(
      find.byType(ListView).last,
      Offset(0, rect.bottom > tester.view.physicalSize.height ? -260 : 260),
    );
    await tester.pumpAndSettle();
  }
}
