import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:invoice_easy/app/design_tokens.dart';
import 'package:invoice_easy/app/theme.dart';

void main() {
  group('InvoiceEasy design tokens', () {
    test('spacing, radii, and touch target scales are ordered', () {
      expect(AppSpacing.xxs, lessThan(AppSpacing.xs));
      expect(AppSpacing.xs, lessThan(AppSpacing.sm));
      expect(AppSpacing.sm, lessThan(AppSpacing.md));
      expect(AppRadii.sm, lessThan(AppRadii.md));
      expect(AppRadii.md, lessThan(AppRadii.lg));
      expect(AppSizes.minTouchTarget, greaterThanOrEqualTo(44));
    });

    test('motion tokens provide non-zero durations', () {
      expect(AppMotion.quick.inMilliseconds, greaterThan(0));
      expect(
        AppMotion.standard.inMilliseconds,
        greaterThan(AppMotion.quick.inMilliseconds),
      );
      expect(
        AppMotion.deliberate.inMilliseconds,
        greaterThan(AppMotion.standard.inMilliseconds),
      );
      expect(
        AppMotion.navigation.inMilliseconds,
        greaterThanOrEqualTo(AppMotion.standard.inMilliseconds),
      );
      expect(
        AppMotion.pageReveal.inMilliseconds,
        greaterThan(AppMotion.quick.inMilliseconds),
      );
      expect(
        AppMotion.overlay.inMilliseconds,
        greaterThan(AppMotion.quick.inMilliseconds),
      );
    });
  });

  testWidgets('shared overlay and route motion honour reduced animations', (
    tester,
  ) async {
    late AnimationStyle overlayStyle;
    late PageRouteBuilder<void> route;

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: Builder(
          builder: (context) {
            overlayStyle = AppMotion.overlayStyle(context);
            route = AppMotion.pageRoute<void>(
              context,
              builder: (_) => const SizedBox.shrink(),
            );
            return const Scaffold(body: Text('Motion policy test'));
          },
        ),
      ),
    );

    expect(overlayStyle.duration, Duration.zero);
    expect(overlayStyle.reverseDuration, Duration.zero);
    expect(route.transitionDuration, Duration.zero);
    expect(route.reverseTransitionDuration, Duration.zero);
  });

  group('InvoiceEasy themes', () {
    test('light and dark themes use Material 3 and matching brightness', () {
      final light = AppTheme.light();
      final dark = AppTheme.dark();

      expect(light.useMaterial3, isTrue);
      expect(dark.useMaterial3, isTrue);
      expect(light.brightness, Brightness.light);
      expect(dark.brightness, Brightness.dark);
      expect(light.colorScheme.primary, isNot(dark.colorScheme.primary));
    });

    test('shared controls expose the expected minimum touch height', () {
      final theme = AppTheme.light();
      final buttonSize = theme.filledButtonTheme.style?.minimumSize?.resolve(
        const <WidgetState>{},
      );

      expect(buttonSize?.height, AppSizes.minTouchTarget);
      expect(theme.cardTheme.margin, EdgeInsets.zero);
      expect(theme.inputDecorationTheme.filled, isTrue);
      final iconButtonSize = theme.iconButtonTheme.style?.minimumSize?.resolve(
        const <WidgetState>{},
      );
      expect(
        iconButtonSize,
        const Size(AppSizes.minTouchTarget, AppSizes.minTouchTarget),
      );
    });
  });
}
