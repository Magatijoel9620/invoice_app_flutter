import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:invoice_easy/app/app_shell.dart';
import 'package:invoice_easy/app/theme.dart';
import 'package:invoice_easy/screens/customers_screen.dart';
import 'package:invoice_easy/screens/invoice_list_screen.dart';
import 'package:invoice_easy/providers/app_providers.dart';
import 'package:invoice_easy/services/connectivity_service.dart';
import 'package:invoice_easy/services/local_store.dart';

void main() {
  const businessJson =
      '{"id":"default","name":"Test Business","businessType":"Other",'
      '"phone":"","email":"","address":"","kraPin":"","currency":"KES",'
      '"invoicePrefix":"INV","nextInvoiceNumber":1,"defaultDueDays":14,'
      '"vatRegistered":false,"vatRate":16,"logoPath":"",'
      '"thankYouMessage":"Thank you for your business!",'
      '"mpesaTill":"","paybill":"","bankName":"","bankAccount":'
      '"","updatedAt":"2000-01-01T00:00:00.000"}';

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'ie_local_scope_v1/anonymous/ie_business_profile_v2': businessJson,
    });
    await LocalStore.initialize();
  });

  Future<void> pumpShell(
    WidgetTester tester, {
    required Size size,
    double textScale = 1,
    bool disableAnimations = false,
    double keyboardInset = 0,
    EdgeInsets systemPadding = EdgeInsets.zero,
    Brightness brightness = Brightness.light,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final connectivity = ConnectivityService(
      checkConnectivity: () async => [],
      reachabilityProbe: () async => false,
    );
    connectivity.state = ConnectivityState.online;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [connectivityProvider.overrideWith((ref) => connectivity)],
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: brightness == Brightness.dark
              ? ThemeMode.dark
              : ThemeMode.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              disableAnimations: disableAnimations,
              padding: systemPadding,
              viewPadding: systemPadding,
              viewInsets: EdgeInsets.only(bottom: keyboardInset),
            ),
            child: child!,
          ),
          home: AppShell(onThemeModeChanged: (_) {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.takeException(),
      isNull,
      reason:
          'The full shell and initial dashboard must lay out without errors.',
    );
  }

  group('adaptive shell navigation', () {
    testWidgets('phone shows bottom navigation with active label only', (
      tester,
    ) async {
      await pumpShell(tester, size: const Size(390, 844));

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);

      final navigation = tester.widget<NavigationBar>(
        find.byType(NavigationBar),
      );
      expect(
        navigation.labelBehavior,
        NavigationDestinationLabelBehavior.onlyShowSelected,
      );
      expect(navigation.selectedIndex, 0);
      expect(navigation.destinations, hasLength(5));
      expect(find.byType(InvoiceListScreen), findsNothing);

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.byIcon(Icons.receipt_long_outlined),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      final updatedNavigation = tester.widget<NavigationBar>(
        find.byType(NavigationBar),
      );
      expect(updatedNavigation.selectedIndex, 1);
      expect(find.byType(InvoiceListScreen), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Invoices'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('tablet uses a rail with active label only', (tester) async {
      await pumpShell(tester, size: const Size(720, 960));

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.labelType, NavigationRailLabelType.selected);
      expect(rail.destinations, hasLength(5));
      expect(rail.selectedIndex, 0);
      expect(find.byType(CustomersScreen), findsNothing);

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationRail),
          matching: find.byIcon(Icons.people_outline),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      final updatedRail = tester.widget<NavigationRail>(
        find.byType(NavigationRail),
      );
      expect(updatedRail.selectedIndex, 2);
      expect(find.byType(CustomersScreen), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Customers'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationRail),
          matching: find.byIcon(Icons.more_horiz_rounded),
        ),
      );
      await tester.pumpAndSettle();
      final railWithMoreSelected = tester.widget<NavigationRail>(
        find.byType(NavigationRail),
      );
      expect(railWithMoreSelected.selectedIndex, 4);
      expect(find.byType(DraggableScrollableSheet), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<NavigationRail>(find.byType(NavigationRail))
            .selectedIndex,
        2,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('More opens a scrollable sheet with all secondary routes', (
      tester,
    ) async {
      await pumpShell(tester, size: const Size(390, 844));

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.byIcon(Icons.receipt_long_outlined),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('More destinations'));
      await tester.pumpAndSettle();

      final navigation = tester.widget<NavigationBar>(
        find.byType(NavigationBar),
      );
      expect(navigation.selectedIndex, 4);
      expect(find.byType(DraggableScrollableSheet), findsOneWidget);
      expect(find.text('Reports'), findsOneWidget);
      expect(find.text('Archived invoices'), findsOneWidget);
      expect(find.text('Business settings'), findsOneWidget);
      expect(find.text('Account'), findsOneWidget);
      expect(find.text('Subscription'), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Reports'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Reports & analytics'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Invoices'),
        ),
        findsOneWidget,
      );
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        1,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('More sheet fits compact phone height without overflow', (
      tester,
    ) async {
      await pumpShell(tester, size: const Size(320, 640));
      await tester.tap(find.byTooltip('More destinations'));
      await tester.pumpAndSettle();

      expect(find.byType(DraggableScrollableSheet), findsOneWidget);
      expect(find.text('Reports'), findsOneWidget);
      expect(find.text('Account'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'global shell survives compact, landscape and enlarged-text conditions',
      (tester) async {
        final scenarios = [
          (
            size: const Size(320, 568),
            scale: 1.0,
            reduceMotion: true,
            keyboardInset: 0.0,
            safePadding: const EdgeInsets.fromLTRB(0, 24, 0, 12),
            brightness: Brightness.light,
          ),
          (
            size: const Size(320, 640),
            scale: 1.25,
            reduceMotion: true,
            keyboardInset: 220.0,
            safePadding: const EdgeInsets.fromLTRB(0, 26, 0, 16),
            brightness: Brightness.light,
          ),
          (
            size: const Size(390, 844),
            scale: 1.0,
            reduceMotion: false,
            keyboardInset: 0.0,
            safePadding: EdgeInsets.zero,
            brightness: Brightness.light,
          ),
          (
            size: const Size(844, 390),
            scale: 1.15,
            reduceMotion: true,
            keyboardInset: 0.0,
            safePadding: EdgeInsets.zero,
            brightness: Brightness.dark,
          ),
          (
            size: const Size(720, 960),
            scale: 1.3,
            reduceMotion: false,
            keyboardInset: 0.0,
            safePadding: EdgeInsets.zero,
            brightness: Brightness.light,
          ),
        ];

        for (final scenario in scenarios) {
          await pumpShell(
            tester,
            size: scenario.size,
            textScale: scenario.scale,
            disableAnimations: scenario.reduceMotion,
            keyboardInset: scenario.keyboardInset,
            systemPadding: scenario.safePadding,
            brightness: scenario.brightness,
          );
          expect(
            tester.takeException(),
            isNull,
            reason:
                'Shell should remain stable at ${scenario.size}, text scale ${scenario.scale}, reduced motion ${scenario.reduceMotion}.',
          );
        }
      },
    );

    testWidgets('reduced motion keeps secondary navigation immediately usable', (
      tester,
    ) async {
      await pumpShell(
        tester,
        size: const Size(360, 740),
        disableAnimations: true,
      );

      await tester.tap(find.byTooltip('More destinations'));
      await tester.pumpAndSettle();
      expect(find.text('Reports'), findsOneWidget);

      await tester.tap(find.text('Reports'));
      await tester.pumpAndSettle();
      expect(find.text('Reports & analytics'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('compact phone width does not overflow dashboard cards', (
      tester,
    ) async {
      await pumpShell(tester, size: const Size(320, 740));
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'dashboard shell remains stable at compact and standard widths',
      (tester) async {
        for (final size in [
          const Size(320, 740),
          const Size(360, 800),
          const Size(390, 844),
        ]) {
          await pumpShell(tester, size: size);
          expect(find.byType(NavigationBar), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      },
    );
  });
}
