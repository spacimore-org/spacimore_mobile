import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spacimore_mobile/features/marketplace/presentation/screens/customer_dashboard_screen.dart';

void main() {
  testWidgets('home is a compact landing page without marketing sections', (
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

    expect(find.text('Deliver to'), findsOneWidget);
    expect(find.text('Search products...'), findsOneWidget);
    expect(find.text('What are you looking for?'), findsOneWidget);
    expect(find.text('Marketplace'), findsOneWidget);
    expect(find.text('Artisans'), findsOneWidget);
    expect(find.text('Food'), findsOneWidget);
    expect(find.text('Storage'), findsOneWidget);
    await _scrollToHome(tester, find.text('Popular products'));
    expect(find.text('Fresh market produce basket'), findsOneWidget);
    await _scrollToHome(tester, find.text('Popular professionals'));
    expect(find.text('Osaro Plumbing Works'), findsOneWidget);
    await _scrollToHome(tester, find.text('Popular restaurants'));
    expect(find.text('Buka 24'), findsOneWidget);
    await _scrollToHome(tester, find.text('Storage spaces to explore'));
    expect(find.text('Bodija stock room'), findsOneWidget);
    expect(find.text('Popular Restaurants Near You'), findsNothing);
    expect(find.text('Built on Trust & Transparency'), findsNothing);
    expect(find.text('Deliver With SpaciMore'), findsNothing);
    expect(find.text('PAYMENT METHODS'), findsNothing);
    expect(find.text('Got Questions?'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('hub menu opens marketplace, artisans, food and storage', (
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

    await _openHub(tester, 'Marketplace');
    expect(find.text('Popular products'), findsOneWidget);

    await _openHub(tester, 'Artisans');
    expect(find.text('Find the right pro for every job.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _openHub(tester, 'Food');
    expect(find.text('What are you craving today?'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _openHub(tester, 'Storage');
    expect(find.text('Find storage close to your customers.'), findsOneWidget);
    expect(find.text('Bodija stock room'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('service screen shows listing cards', (tester) async {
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
    await _openHub(tester, 'Artisans');
    expect(find.text('Find the right pro for every job.'), findsOneWidget);
    expect(find.text('Osaro Plumbing Works'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home cards open the matching marketplace and hub details', (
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

    await _scrollToHome(tester, find.text('Fresh market produce basket'));
    await tester.tap(find.text('Fresh market produce basket').first);
    await tester.pumpAndSettle();
    expect(find.text('Marketplace'), findsOneWidget);
    expect(find.text('Add to cart'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _scrollToHome(tester, find.text('Osaro Plumbing Works'));
    await tester.tap(find.text('Osaro Plumbing Works').first);
    await tester.pumpAndSettle();
    expect(find.text('Osaro Plumbing Works'), findsOneWidget);
    expect(
      find.text(
        'Preview listing. Please confirm current availability and details with SpaciMore support.',
      ),
      findsOneWidget,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _scrollToHome(tester, find.text('Buka 24'));
    await tester.tap(find.text('Buka 24').first);
    await tester.pumpAndSettle();
    expect(find.text('Buka 24'), findsOneWidget);
    expect(find.text('Food'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _scrollToHome(tester, find.text('Bodija stock room'));
    await tester.tap(find.text('Bodija stock room').first);
    await tester.pumpAndSettle();
    expect(find.text('Bodija stock room'), findsOneWidget);
    expect(find.text('Storage'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('service and restaurant categories filter their listings', (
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
    await _openHub(tester, 'Artisans');

    await tester.tap(find.widgetWithText(ChoiceChip, 'Plumbing'));
    await tester.pumpAndSettle();
    expect(find.text('Osaro Plumbing Works'), findsOneWidget);
    expect(find.text('Ada Sparkle Cleaning'), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await _openHub(tester, 'Food');
    await tester.tap(find.widgetWithText(ChoiceChip, 'African'));
    await tester.pumpAndSettle();
    expect(find.text('Buka 24'), findsOneWidget);
    expect(find.text('Golden Fork'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('delivery city can be selected from the home header', (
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

    await tester.tap(find.text('Select your city'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Lagos'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Lagos').last);
    await tester.pumpAndSettle();

    expect(find.text('Lagos'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('marketplace products open details and add to cart', (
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
    await _openHub(tester, 'Marketplace');

    final product = find.text('Fresh market produce basket');
    await _scrollToMarketplace(tester, product);
    await tester.tap(product);
    await tester.pumpAndSettle();
    expect(find.text('Add to cart'), findsOneWidget);

    await tester.tap(find.text('Add to cart'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cart').last);
    await tester.pumpAndSettle();

    expect(find.text('Your cart (1)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _openHub(WidgetTester tester, String title) async {
  await tester.tap(find.text('Hubs').last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(title).last);
  await tester.pumpAndSettle();
}

Future<void> _scrollToHome(WidgetTester tester, Finder target) async {
  await tester.scrollUntilVisible(
    target,
    400,
    scrollable: find
        .descendant(
          of: find.byKey(const ValueKey('customer-home-scroll')),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
}

Future<void> _scrollToMarketplace(WidgetTester tester, Finder target) async {
  await tester.scrollUntilVisible(
    target,
    400,
    scrollable: find
        .descendant(
          of: find.byKey(const ValueKey('customer-marketplace-scroll')),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
}
