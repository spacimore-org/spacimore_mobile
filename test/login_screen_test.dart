import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spacimore_mobile/features/auth/presentation/models/marketplace_login_type.dart';
import 'package:spacimore_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:spacimore_mobile/shared/widgets/auth_components.dart';

void main() {
  for (final type in MarketplaceLoginType.values) {
    testWidgets('login social buttons are stacked and enlarged for $type', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(500, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(home: LoginScreen(initialType: type)),
      );

      final logo = find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'assets/images/marketplace-logo.png',
      );
      final heading = find.byType(ScreenHeading);
      expect(tester.getTopLeft(heading).dy - tester.getBottomLeft(logo).dy, 20);

      final google = find.widgetWithText(SocialButton, 'Continue with Google');
      final apple = find.widgetWithText(SocialButton, 'Continue with Apple');
      await tester.scrollUntilVisible(
        find.text('Continue with Apple'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(tester.getSize(google).height, closeTo(70.2, 0.01));
      expect(tester.getSize(apple).height, closeTo(70.2, 0.01));
      expect(tester.getSize(google).width, 452);
      expect(tester.getSize(apple).width, 452);
      expect(tester.getTopLeft(apple).dy - tester.getBottomLeft(google).dy, 12);
      expect(
        find.descendant(of: apple, matching: find.byIcon(Icons.apple)),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.phone_iphone), findsNothing);

      await tester.tap(find.text('Continue with Apple'));
      await tester.pump();
      expect(find.text('Social sign in is not connected yet.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
