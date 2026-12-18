import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:invoice_easy/screens/widgets/invoice_workspace_section.dart';

void main() {
  testWidgets('invoice form section expands and collapses with semantics', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: InvoiceWorkspaceSection(
              title: 'Invoice details',
              child: Text('Customer selector'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Customer selector'), findsOneWidget);
    expect(
      tester
          .getSize(
            find.byKey(const ValueKey('invoice-section-Invoice details-size')),
          )
          .height,
      greaterThan(0),
    );

    await tester.tap(
      find.byKey(const ValueKey('invoice-section-Invoice details-toggle')),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester
          .getSize(
            find.byKey(const ValueKey('invoice-section-Invoice details-size')),
          )
          .height,
      0,
    );

    await tester.tap(
      find.byKey(const ValueKey('invoice-section-Invoice details-toggle')),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .getSize(
            find.byKey(const ValueKey('invoice-section-Invoice details-size')),
          )
          .height,
      greaterThan(0),
    );
    expect(tester.takeException(), isNull);
  });
}
