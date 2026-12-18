import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spacimore_mobile/features/marketplace/presentation/screens/customer_dashboard_screen.dart';

void main() {
  testWidgets(
    'customer home includes discovery, trust, FAQ and footer sections',
    (tester) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: CustomerDashboardScreen(
            customerName: 'Taylor Customer',
            email: 'taylor@example.com',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Top Rated & Verified Artisans Near You'),
        findsOneWidget,
      );
      expect(find.text('Popular Restaurants Near You'), findsOneWidget);
      expect(find.text('Deliver With SpaciMore'), findsOneWidget);
      expect(find.text('Store Closer\nDeliver Faster'), findsOneWidget);
      expect(find.text('Built on Trust & Transparency'), findsOneWidget);
      expect(find.text('Turn your network into income'), findsOneWidget);
      expect(find.text('Got Questions?'), findsOneWidget);
      expect(find.text('PAYMENT METHODS'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('service filters and homepage FAQs respond to taps', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: CustomerDashboardScreen(
          customerName: 'Taylor Customer',
          email: 'taylor@example.com',
        ),
      ),
    );
    await tester.pumpAndSettle();

    final serviceFilter = find.widgetWithText(ChoiceChip, 'Plumbing');
    await tester.ensureVisible(serviceFilter);
    await tester.tap(serviceFilter);
    await tester.pumpAndSettle();
    expect(find.text('Osaro Plumbing Works'), findsOneWidget);
    expect(find.text('Ada Sparkle Cleaning'), findsNothing);

    final faq = find.text('How does SpaciMore work?');
    await tester.ensureVisible(faq);
    await tester.tap(faq);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Browse products, services and storage listings.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
