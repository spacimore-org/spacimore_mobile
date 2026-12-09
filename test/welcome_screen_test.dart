import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spacimore_mobile/features/auth/presentation/screens/welcome_screen.dart';

void main() {
  testWidgets('account login sits close below Get started', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: AuthWelcomeScreen()));

    final getStarted = tester.getRect(
      find.widgetWithText(FilledButton, 'Get started'),
    );
    final accountRow = tester.getRect(
      find.byKey(const ValueKey('accountLoginRow')),
    );
    expect(accountRow.top - getStarted.bottom, 12);

    final accountText = tester.getRect(find.text('Already have an account?'));
    final loginText = tester.getRect(find.text('Login'));
    expect(loginText.left - accountText.right, lessThan(20));
    expect((loginText.center.dy - accountText.center.dy).abs(), lessThan(1));
  });
}
