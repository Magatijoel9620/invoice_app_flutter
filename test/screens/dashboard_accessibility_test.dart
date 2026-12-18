import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:invoice_easy/models/business_profile.dart';
import 'package:invoice_easy/models/invoice.dart';
import 'package:invoice_easy/providers/app_providers.dart';
import 'package:invoice_easy/screens/dashboard_screen.dart';

void main() {
  testWidgets(
    'dashboard collection trend exposes screen-reader adjustment actions',
    (tester) async {
      final semantics = tester.ensureSemantics();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final now = DateTime.now();
      final invoice = Invoice(
        id: 'trend-invoice',
        businessId: 'business-1',
        customerId: 'customer-1',
        customerName: 'Test Customer',
        number: 'INV-TEST-1',
        issueDate: DateTime(now.year, now.month, 1),
        dueDate: DateTime(now.year, now.month + 1, 1),
        lines: const [
          InvoiceLine(
            id: 'line-1',
            description: 'Service',
            quantity: 1,
            unitPrice: 12500,
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            businessProvider.overrideWith(
              () => _FakeBusinessNotifier(
                BusinessProfile(
                  id: 'business-1',
                  name: 'Test Business',
                  businessType: 'Other',
                ),
              ),
            ),
            invoicesProvider.overrideWith(
              () => _FakeInvoicesNotifier([invoice]),
            ),
          ],
          child: const MaterialApp(
            home: Scaffold(body: DashboardScreen(onCreateInvoice: _noop)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Collection trend'),
        240,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      final chartFinder = find.bySemanticsLabel(
        'Monthly invoice and collection trend for the last six months',
      );
      expect(chartFinder, findsOneWidget);
      final chartNode = tester.getSemantics(chartFinder);
      expect(
        chartNode.getSemanticsData().hasAction(SemanticsAction.increase),
        isTrue,
      );
      expect(
        chartNode.getSemanticsData().hasAction(SemanticsAction.decrease),
        isTrue,
      );

      tester.binding.rootPipelineOwner.semanticsOwner!.performAction(
        chartNode.id,
        SemanticsAction.increase,
      );
      await tester.pump();

      expect(tester.getSemantics(chartFinder).value, contains('invoiced'));
      expect(tester.takeException(), isNull);
      semantics.dispose();
    },
  );
}

void _noop() {}

class _FakeBusinessNotifier extends BusinessNotifier {
  _FakeBusinessNotifier(this.business);

  final BusinessProfile business;

  @override
  Future<BusinessProfile> build() async => business;
}

class _FakeInvoicesNotifier extends InvoicesNotifier {
  _FakeInvoicesNotifier(this.invoices);

  final List<Invoice> invoices;

  @override
  Future<List<Invoice>> build() async => invoices;
}
