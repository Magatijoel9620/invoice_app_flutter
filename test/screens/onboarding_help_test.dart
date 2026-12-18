import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:invoice_easy/screens/help_guide_screen.dart';
import 'package:invoice_easy/screens/onboarding/onboarding_gate.dart';
import 'package:invoice_easy/screens/onboarding/onboarding_screen.dart';
import 'package:invoice_easy/services/onboarding_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Onboarding preference', () {
    test('completion is isolated to each authenticated user', () async {
      final service = OnboardingService();

      expect(await service.isCompleted('user-a'), isFalse);
      expect(await service.isCompleted('user-b'), isFalse);

      await service.markCompleted('user-a');

      expect(await service.isCompleted('user-a'), isTrue);
      expect(await service.isCompleted('user-b'), isFalse);
    });

    test(
      'empty user id does not create an anonymous onboarding record',
      () async {
        final service = OnboardingService();

        expect(await service.isCompleted(''), isTrue);
        await service.markCompleted('');

        final preferences = await SharedPreferences.getInstance();
        expect(preferences.getKeys(), isEmpty);
      },
    );
  });

  testWidgets('first-run gate shows the tour and skip completes it', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: OnboardingGate(
          userId: 'first-run-user',
          child: const Scaffold(body: Text('App home')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome to InvoiceEasy'), findsOneWidget);
    expect(find.text('Your business, clearly presented'), findsOneWidget);
    expect(find.text('App home'), findsNothing);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('App home'), findsOneWidget);
    expect(await OnboardingService().isCompleted('first-run-user'), isTrue);
  });

  testWidgets('returning users bypass first-run onboarding', (tester) async {
    await OnboardingService().markCompleted('returning-user');

    await tester.pumpWidget(
      MaterialApp(
        home: OnboardingGate(
          userId: 'returning-user',
          child: const Scaffold(body: Text('App home')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('App home'), findsOneWidget);
    expect(find.text('Welcome to InvoiceEasy'), findsNothing);
  });

  testWidgets('tour advances and can be completed from its final step', (
    tester,
  ) async {
    var finished = false;

    await tester.pumpWidget(
      MaterialApp(
        home: OnboardingScreen(
          userId: 'tour-user',
          onFinished: () => finished = true,
        ),
      ),
    );

    for (var i = 0; i < 7; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }

    expect(find.text('Account and access stay separate'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(finished, isTrue);
    expect(await OnboardingService().isCompleted('tour-user'), isTrue);
  });

  testWidgets('help guide can replay onboarding without clearing completion', (
    tester,
  ) async {
    await OnboardingService().markCompleted('replay-user');

    await tester.pumpWidget(
      const MaterialApp(home: HelpGuideScreen(userId: 'replay-user')),
    );

    await tester.tap(find.text('Replay welcome tour'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to InvoiceEasy'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Help & Guide'), findsOneWidget);
    expect(await OnboardingService().isCompleted('replay-user'), isTrue);
  });

  testWidgets('help topics can be searched and show a no-results state', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: HelpGuideScreen(userId: 'help-user')),
    );

    expect(find.text('Business profile and branding'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'VAT');
    await tester.pumpAndSettle();

    expect(find.text('Invoice defaults and payment details'), findsOneWidget);
    expect(find.text('Business profile and branding'), findsNothing);

    await tester.enterText(find.byType(TextField), 'nothing-matches-this');
    await tester.pumpAndSettle();

    expect(find.text('No matching help topics'), findsOneWidget);
  });
}
