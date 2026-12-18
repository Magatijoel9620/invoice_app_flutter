import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:invoice_easy/core/providers/subscription_providers.dart';
import 'package:invoice_easy/domain/models/subscription_models.dart';
import 'package:invoice_easy/models/invoice.dart';
import 'package:invoice_easy/providers/app_providers.dart';
import 'package:invoice_easy/screens/archived_invoices_screen.dart';
import 'package:invoice_easy/screens/subscription_screen.dart';
import 'package:invoice_easy/screens/widgets/report_trend_chart.dart';
import 'package:invoice_easy/screens/widgets/sync_status_card.dart';
import 'package:invoice_easy/services/sync_status.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase 6 presentation', () {
    testWidgets('archived invoices can be searched by number or customer', (
      tester,
    ) async {
      final now = DateTime(2026, 12, 18);
      final archivedInvoices = [
        Invoice(
          id: 'archive-1',
          businessId: 'business-1',
          customerId: 'customer-1',
          customerName: 'Amina Traders',
          number: 'INV-2001',
          issueDate: now,
          dueDate: now.add(const Duration(days: 14)),
          lines: const [],
          archived: true,
        ),
        Invoice(
          id: 'archive-2',
          businessId: 'business-1',
          customerId: 'customer-2',
          customerName: 'Baraka Supplies',
          number: 'INV-2002',
          issueDate: now,
          dueDate: now.add(const Duration(days: 14)),
          lines: const [],
          archived: true,
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            invoicesProvider.overrideWith(
              () => _FakeInvoicesNotifier(archivedInvoices),
            ),
          ],
          child: const MaterialApp(home: ArchivedInvoicesScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('INV-2001'), findsOneWidget);
      expect(find.text('INV-2002'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Baraka');
      await tester.pumpAndSettle();

      expect(find.text('INV-2001'), findsNothing);
      expect(find.text('INV-2002'), findsOneWidget);
      expect(find.text('Baraka Supplies'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('revenue trend labels fit on a compact phone width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: ReportTrendChart(
                values: const [0, 125000, 840000, 42000, 1650000, 780000],
                labels: const ['Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Jul'), findsOneWidget);
      expect(find.text('Dec'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'sync card reflects pending work and invokes the supplied action',
      (tester) async {
        final status = SyncStatus()
          ..state = SyncState.error
          ..pending = 4
          ..failed = 2
          ..lastSyncedAt = DateTime.utc(2026, 12, 17, 8, 30);
        var syncPressed = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SyncStatusCard(
                status: status,
                onSync: () => syncPressed = true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Sync needs attention'), findsOneWidget);
        expect(find.textContaining('4 changes pending'), findsOneWidget);
        expect(find.textContaining('2 need attention'), findsOneWidget);
        expect(find.textContaining('Last synced'), findsOneWidget);

        await tester.tap(find.byTooltip('Sync now'));
        expect(syncPressed, isTrue);
      },
    );

    testWidgets('syncing state disables repeat action', (tester) async {
      final status = SyncStatus()
        ..state = SyncState.syncing
        ..pending = 2;
      var syncPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SyncStatusCard(
              status: status,
              onSync: () => syncPressed = true,
            ),
          ),
        ),
      );

      expect(find.text('Syncing…'), findsOneWidget);
      await tester.tap(find.byTooltip('Sync in progress'));
      expect(syncPressed, isFalse);
    });

    testWidgets('empty subscription plan catalogue has a clear state', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentSubscriptionProvider.overrideWith((ref) async => null),
            subscriptionPlansProvider.overrideWith((ref) async => []),
            paymentTransactionsProvider.overrideWith((ref) async => []),
          ],
          child: const MaterialApp(home: SubscriptionScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No plans available'), findsOneWidget);
      expect(
        find.textContaining('Your current access status is shown above.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('subscription plan and payment states fit on a phone', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 800);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final now = DateTime.utc(2026, 12, 18);
      final subscription = Subscription(
        id: 'sub-1',
        ownerId: 'owner-1',
        planId: 'plan-monthly',
        status: SubscriptionStatus.active,
        startedAt: now,
        autoRenew: true,
        createdAt: now,
        updatedAt: now,
      );
      final plan = SubscriptionPlan(
        id: 'plan-monthly',
        code: 'monthly',
        name: 'Monthly',
        description: 'Flexible monthly access',
        durationDays: 30,
        price: 200,
        currency: 'KES',
        isActive: true,
        createdAt: now,
        updatedAt: now,
      );
      final transaction = PaymentTransaction(
        id: 'tx-1',
        ownerId: 'owner-1',
        provider: 'manual_mpesa',
        amount: 200,
        currency: 'KES',
        status: PaymentTransactionStatus.completed,
        metadata: const {},
        createdAt: now,
        updatedAt: now,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentSubscriptionProvider.overrideWith(
              (ref) async => subscription,
            ),
            subscriptionPlansProvider.overrideWith((ref) async => [plan]),
            paymentTransactionsProvider.overrideWith(
              (ref) async => [transaction],
            ),
          ],
          child: MaterialApp(home: const SubscriptionScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Access available'), findsOneWidget);
      expect(find.text('Monthly'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Payment history'), 300);
      await tester.pumpAndSettle();
      expect(find.text('Payment history'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

class _FakeInvoicesNotifier extends InvoicesNotifier {
  _FakeInvoicesNotifier(this.invoices);

  final List<Invoice> invoices;

  @override
  Future<List<Invoice>> build() async => invoices;
}
