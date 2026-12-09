import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spacimore_mobile/features/onboarding/presentation/screens/onboarding_flow.dart';
import 'package:spacimore_mobile/features/onboarding/presentation/screens/splash_screen.dart';

Finder imageAsset(String name) => find.byWidgetPredicate(
  (widget) =>
      widget is Image &&
      widget.image is AssetImage &&
      (widget.image as AssetImage).assetName == 'assets/images/$name',
);

Finder imageTransition(String name, Type type) =>
    find.ancestor(of: imageAsset(name), matching: find.byType(type)).first;

void main() {
  testWidgets('logo pops and wordmark slides in before welcome', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));

    final logo = imageTransition('splash-mark.png', ScaleTransition);
    final wordmark = imageTransition('splash-wordmark.png', SlideTransition);
    expect(tester.widget<ScaleTransition>(logo).scale.value, 0.6);
    expect(tester.widget<SlideTransition>(wordmark).position.value.dx, 0.25);

    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.widget<ScaleTransition>(logo).scale.value, greaterThan(0.6));
    expect(
      tester.widget<SlideTransition>(wordmark).position.value.dx,
      lessThan(0.25),
    );

    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.widget<ScaleTransition>(logo).scale.value, closeTo(1, 0.001));
    expect(
      tester.widget<SlideTransition>(wordmark).position.value,
      Offset.zero,
    );
    expect(find.byType(OnboardingFlow), findsNothing);

    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingWelcomeScreen), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
  });

  testWidgets('welcome continues to the first feature onboarding page', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: OnboardingWelcomeScreen()),
    );

    expect(find.text('Welcome to SpaciMore'), findsOneWidget);
    expect(find.byType(OnboardingFlow), findsNothing);
    expect(
      tester
          .getSize(find.widgetWithText(FilledButton, 'Continue'))
          .height,
      50,
    );

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingFlow), findsOneWidget);
    expect(find.text('Buy Products,\nSell Goods'), findsOneWidget);
    expect(find.text('Welcome to SpaciMore'), findsNothing);
    expect(
      tester
          .getSize(find.widgetWithText(FilledButton, 'Continue'))
          .height,
      50,
    );
    final continueButton = tester.getRect(
      find.widgetWithText(FilledButton, 'Continue'),
    );
    final skipButton = tester.getRect(find.widgetWithText(TextButton, 'Skip'));
    final previousGap = 800 * 0.862 - (800 * 0.751 + 50);
    expect(
      skipButton.top - continueButton.bottom,
      closeTo(previousGap / 2, 0.01),
    );
  });

  testWidgets('reduced motion displays the completed splash immediately', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: SplashScreen(),
        ),
      ),
    );

    expect(
      tester
          .widget<ScaleTransition>(
            imageTransition('splash-mark.png', ScaleTransition),
          )
          .scale
          .value,
      1,
    );
    expect(
      tester
          .widget<SlideTransition>(
            imageTransition('splash-wordmark.png', SlideTransition),
          )
          .position
          .value,
      Offset.zero,
    );
    for (final name in ['splash-mark.png', 'splash-wordmark.png']) {
      expect(
        tester
            .widget<FadeTransition>(imageTransition(name, FadeTransition))
            .opacity
            .value,
        1,
      );
    }

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  });
}
