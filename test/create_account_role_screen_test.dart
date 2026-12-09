import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spacimore_mobile/features/auth/presentation/screens/create_account_screen.dart';

const roles = ['Marketplace', 'Artisans', 'Storage', 'Marketers', 'Agents'];

Finder transitionFor(String role, Type type) =>
    find.ancestor(of: find.text(role), matching: find.byType(type)).first;

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  testWidgets('role cards alternate sides every 333ms and remain selectable', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(600, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(home: CreateAccountRoleScreen(onLogin: () {})),
    );

    for (var index = 0; index < roles.length; index++) {
      final role = roles[index];
      expect(
        tester
            .widget<SlideTransition>(transitionFor(role, SlideTransition))
            .position
            .value
            .dx,
        index.isEven ? 1 : -1,
      );
      expect(
        tester
            .widget<FadeTransition>(transitionFor(role, FadeTransition))
            .opacity
            .value,
        0,
      );
    }

    for (var index = 0; index < roles.length; index++) {
      await tester.pump(const Duration(milliseconds: 166));
      final offset = tester
          .widget<SlideTransition>(transitionFor(roles[index], SlideTransition))
          .position
          .value;
      expect(offset.dx, index.isEven ? greaterThan(0) : lessThan(0));
      expect(offset.dx.abs(), lessThan(1));
      expect(offset.dy, 0);
      if (index + 1 < roles.length) {
        expect(
          tester
              .widget<SlideTransition>(
                transitionFor(roles[index + 1], SlideTransition),
              )
              .position
              .value
              .dx,
          index.isEven ? -1 : 1,
        );
      }
      await tester.pump(const Duration(milliseconds: 167));
      expect(
        tester
            .widget<SlideTransition>(
              transitionFor(roles[index], SlideTransition),
            )
            .position
            .value
            .dx,
        closeTo(0, 0.00001),
      );
    }

    for (final role in roles) {
      expect(
        tester
            .widget<SlideTransition>(transitionFor(role, SlideTransition))
            .position
            .value,
        Offset.zero,
      );
      expect(
        tester
            .widget<FadeTransition>(transitionFor(role, FadeTransition))
            .opacity
            .value,
        1,
      );
      await tester.tap(find.text(role));
      await tester.pumpAndSettle();
      if (role == 'Marketplace') {
        expect(find.text('Register as a customer'), findsOneWidget);
        expect(find.text('Register as a vendor'), findsOneWidget);

        await tester.tap(find.text('Register as a customer'));
        await tester.pumpAndSettle();
        expect(find.text('First Name *'), findsOneWidget);
        expect(find.text('Last Name *'), findsOneWidget);
        expect(find.text('Continue'), findsOneWidget);
        expect(
          tester.getSize(find.widgetWithText(FilledButton, 'Continue')).height,
          50,
        );
        await tester.pageBack();
        await tester.pumpAndSettle();

        await tester.tap(find.text('Register as a vendor'));
        await tester.pumpAndSettle();
        expect(find.text('Vendor Category'), findsOneWidget);
        await tester.tap(find.text('Individual Vendor'));
        await tester.pumpAndSettle();
        expect(find.text('Welcome Vendor!'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text('Vendor Category'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
      } else {
        expect(
          find.text('Create your $role account to get started'),
          findsOneWidget,
        );
      }
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('all five role cards fit without scrolling', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            disableAnimations: true,
            padding: EdgeInsets.only(top: 24, bottom: 24),
          ),
          child: CreateAccountRoleScreen(onLogin: () {}),
        ),
      ),
    );

    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    for (final role in roles) {
      expect(find.text(role), findsOneWidget);
      expect(
        tester.getSize(find.byKey(ValueKey('role-card-$role'))).height,
        closeTo(101, 0.1),
      );
    }
    expect(scrollable.position.maxScrollExtent, 0);
  });

  testWidgets('reduced motion shows cards immediately and disposal is safe', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(600, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: CreateAccountRoleScreen(onLogin: () {}),
        ),
      ),
    );

    for (final role in roles) {
      expect(
        tester
            .widget<SlideTransition>(transitionFor(role, SlideTransition))
            .position
            .value,
        Offset.zero,
      );
      expect(
        tester
            .widget<FadeTransition>(transitionFor(role, FadeTransition))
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
