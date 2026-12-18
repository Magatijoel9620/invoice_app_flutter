import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:invoice_easy/screens/widgets/invoice_workspace_section.dart';

void main() {
  testWidgets('invoice form section expands and collapses with semantics', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();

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
    final toggle = find.byKey(
      const ValueKey('invoice-section-Invoice details-toggle'),
    );
    expect(tester.getSize(toggle).height, greaterThanOrEqualTo(48));
    expect(
      tester
          .getSemantics(toggle)
          .getSemanticsData()
          .hasAction(SemanticsAction.tap),
      isTrue,
    );
    expect(
      tester
          .getSize(
            find.byKey(const ValueKey('invoice-section-Invoice details-size')),
          )
          .height,
      greaterThan(0),
    );

    await tester.tap(toggle);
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

    await tester.tap(toggle);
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
    semantics.dispose();
  });

  testWidgets(
    'invoice section collapses immediately when reduced motion is on',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: const Scaffold(
            body: InvoiceWorkspaceSection(
              title: 'Payment details',
              child: Text('Payment methods'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('invoice-section-Payment details-toggle')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Payment methods'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
