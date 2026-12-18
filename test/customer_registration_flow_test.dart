import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spacimore_mobile/features/auth/presentation/models/customer_registration_data.dart';
import 'package:spacimore_mobile/features/auth/presentation/services/customer_email_verification.dart';
import 'package:spacimore_mobile/features/auth/presentation/screens/customer_registration_flow.dart';

void main() {
  testWidgets('customer can complete demo registration and shop sample items', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: CustomerRegistrationFlow(
          verification: _FakeCustomerEmailVerification(),
        ),
      ),
    );

    expect(find.text('First Name *'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'Taylor');
    await tester.enterText(find.byType(TextFormField).at(1), 'Customer');
    await _tap(tester, 'Continue');

    expect(find.text('Email Address *'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'taylor@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '8001234567');
    await _tap(tester, 'Continue');

    expect(find.text('New Password *'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'Password123!');
    await tester.enterText(find.byType(TextFormField).at(1), 'Password123!');
    await _tap(tester, 'Continue');

    expect(
      find.text('Enter the 6-digit code sent to your email address.'),
      findsOneWidget,
    );
    for (var index = 0; index < 6; index++) {
      await tester.enterText(
        find.byKey(ValueKey('verification-digit-$index')),
        '123456'[index],
      );
    }
    await _tap(tester, 'Verify');

    expect(find.text('Registration Success'), findsOneWidget);
    expect(find.text('Taylor Customer'), findsOneWidget);
    await _tap(tester, 'Go to Dashboard');

    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('What would you like to do?'), findsOneWidget);
    expect(find.text('Popular Near you'), findsOneWidget);

    await tester.tap(find.text('Hubs').last);
    await tester.pumpAndSettle();
    expect(find.text('Explore hubs'), findsOneWidget);
    await tester.tap(find.text('Marketplace').last);
    await tester.pumpAndSettle();
    expect(find.text('Explore categories'), findsOneWidget);
    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    final addButton = find.text('Add').first;
    await tester.ensureVisible(addButton);
    await tester.pumpAndSettle();
    await tester.tap(addButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cart').last);
    await tester.pumpAndSettle();

    expect(find.text('Your cart (1)'), findsOneWidget);
    expect(find.text('Continue to checkout'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _FakeCustomerEmailVerification implements CustomerEmailVerification {
  @override
  Future<bool> createAccount(CustomerRegistrationData data) async => true;

  @override
  Future<EmailVerificationResult> verifyCode(String email, String code) async =>
      code == '123456'
      ? EmailVerificationResult.verified
      : EmailVerificationResult.invalidCode;

  @override
  Future<void> resendCode(String email) async {}
}

Future<void> _tap(WidgetTester tester, String label) async {
  final finder = find.widgetWithText(FilledButton, label);
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
