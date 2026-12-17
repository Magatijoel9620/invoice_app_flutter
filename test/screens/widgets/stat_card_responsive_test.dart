import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:invoice_easy/screens/widgets/stat_card.dart';

void main() {
  Widget buildCard({
    required double width,
    required double height,
    double textScale = 1,
  }) {
    return MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(
        body: Center(
          child: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
            child: SizedBox(
              width: width,
              height: height,
              child: const StatCard(
                label: 'Outstanding',
                value: 'KES 1,234,567.89',
                icon: Icons.account_balance_wallet_rounded,
                trend: '12% from last month',
              ),
            ),
          ),
        ),
      ),
    );
  }

  group('StatCard responsive layout', () {
    testWidgets('fits a narrow phone dashboard tile', (tester) async {
      tester.view.physicalSize = const Size(320, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildCard(width: 136, height: 88));
      await tester.pumpAndSettle();

      expect(find.text('Outstanding'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps long financial values on one line at phone width', (
      tester,
    ) async {
      await tester.pumpWidget(buildCard(width: 168, height: 104));
      await tester.pumpAndSettle();

      expect(find.text('KES 1,234,567.89'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('handles enlarged text without a vertical overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildCard(width: 168, height: 112, textScale: 1.3),
      );
      await tester.pumpAndSettle();

      expect(find.text('Outstanding'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
