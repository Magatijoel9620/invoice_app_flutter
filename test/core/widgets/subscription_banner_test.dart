import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:invoice_easy/core/providers/subscription_providers.dart';
import 'package:invoice_easy/core/widgets/subscription_banner.dart';
import 'package:invoice_easy/domain/models/subscription_models.dart';
import 'package:invoice_easy/screens/subscription_screen.dart';

void main() {
  final now = DateTime.now().toUtc();

  Subscription makeSubscription({
    required SubscriptionStatus status,
    DateTime? expiresAt,
    DateTime? trialEndsAt,
  }) {
    return Subscription(
      id: 'subscription-1',
      ownerId: 'owner-1',
      planId: 'plan-1',
      status: status,
      startedAt: now.subtract(const Duration(days: 14)),
      expiresAt: expiresAt,
      autoRenew: false,
      trialEndsAt: trialEndsAt,
      createdAt: now.subtract(const Duration(days: 14)),
      updatedAt: now,
    );
  }

  Future<void> pumpBanner(
    WidgetTester tester, {
    required Subscription subscription,
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentSubscriptionProvider.overrideWith((ref) async => subscription),
        ],
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: const Scaffold(
            body: Align(
              alignment: Alignment.topCenter,
              child: SubscriptionBanner(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('trial ending soon uses the trial-specific message', (
    tester,
  ) async {
    await pumpBanner(
      tester,
      subscription: makeSubscription(
        status: SubscriptionStatus.trialing,
        trialEndsAt: now.add(const Duration(days: 2)),
      ),
    );

    expect(find.text('Trial ending soon'), findsOneWidget);
    expect(find.text('Subscription ending soon'), findsNothing);
    expect(find.byIcon(Icons.workspace_premium_outlined), findsOneWidget);
    expect(
      tester.getSize(find.byType(SubscriptionBanner)).height,
      lessThan(100),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('paid subscription ending soon uses paid-plan wording', (
    tester,
  ) async {
    await pumpBanner(
      tester,
      subscription: makeSubscription(
        status: SubscriptionStatus.active,
        expiresAt: now.add(const Duration(days: 2)),
      ),
    );

    expect(find.text('Subscription ending soon'), findsOneWidget);
    expect(find.text('2 days left on your subscription.'), findsOneWidget);
    expect(find.text('Trial ending soon'), findsNothing);
    expect(find.text('Plans'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('paid subscription ending tomorrow is labelled correctly', (
    tester,
  ) async {
    await pumpBanner(
      tester,
      subscription: makeSubscription(
        status: SubscriptionStatus.active,
        expiresAt: now.add(const Duration(days: 1)),
      ),
    );

    expect(find.text('Subscription ends tomorrow'), findsOneWidget);
    expect(find.text('1 day left on your subscription.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('expired trial shows lock and opens subscription plans', (
    tester,
  ) async {
    await pumpBanner(
      tester,
      subscription: makeSubscription(
        status: SubscriptionStatus.trialing,
        trialEndsAt: now.subtract(const Duration(minutes: 1)),
      ),
    );

    expect(find.text('Read-only · Editing locked'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);

    await tester.tap(find.text('Plans'));
    await tester.pumpAndSettle();

    expect(find.byType(SubscriptionScreen), findsOneWidget);
    expect(find.text('Subscription & billing'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('expired paid subscription shows the lock treatment', (
    tester,
  ) async {
    await pumpBanner(
      tester,
      subscription: makeSubscription(
        status: SubscriptionStatus.active,
        expiresAt: now.subtract(const Duration(minutes: 1)),
      ),
    );

    expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
    expect(find.text('Read-only · Editing locked'), findsOneWidget);
    expect(find.text('Subscription ending soon'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('valid paid subscription outside warning window is quiet', (
    tester,
  ) async {
    await pumpBanner(
      tester,
      subscription: makeSubscription(
        status: SubscriptionStatus.active,
        expiresAt: now.add(const Duration(days: 10)),
      ),
    );

    expect(find.byType(SubscriptionBanner), findsOneWidget);
    expect(find.text('Subscription ending soon'), findsNothing);
    expect(find.text('Read-only · Editing locked'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
