import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:invoice_easy/app/theme.dart';
import 'package:invoice_easy/screens/widgets/report_trend_chart.dart';
import 'package:invoice_easy/screens/widgets/sync_status_card.dart';
import 'package:invoice_easy/services/sync_status.dart';

void main() {
  testWidgets('revenue chart exposes its period values to screen readers', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.3),
            disableAnimations: true,
          ),
          child: child!,
        ),
        home: const Scaffold(
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: ReportTrendChart(
              values: [0, 125000, 840000, 42000, 1650000, 780000],
              labels: ['Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final barAnimation = tester.widget<TweenAnimationBuilder<double>>(
      find.byType(TweenAnimationBuilder<double>).first,
    );
    expect(barAnimation.duration, Duration.zero);

    final chart = tester.getSemantics(
      find.bySemanticsLabel('Revenue trend chart'),
    );
    expect(chart.value, contains('Jul'));
    expect(chart.value, contains('Dec'));
    expect(chart.value, contains('KSh'));
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('sync action retains a large, discoverable touch target', (
    tester,
  ) async {
    final status = SyncStatus()..state = SyncState.idle;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: SyncStatusCard(status: status, onSync: () {}),
        ),
      ),
    );

    final syncAction = find.byTooltip('Sync now');
    expect(syncAction, findsOneWidget);
    expect(tester.getSize(syncAction).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(syncAction).height, greaterThanOrEqualTo(48));
    expect(tester.takeException(), isNull);
  });
}
