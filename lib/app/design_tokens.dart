import 'package:flutter/material.dart';

/// Shared presentation tokens for InvoiceEasy.
///
/// Keep these values presentation-only. Business and financial rules must not
/// depend on design tokens.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;
}

abstract final class AppRadii {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double pill = 999;
}

abstract final class AppSizes {
  static const double minTouchTarget = 48;
  static const double iconSmall = 18;
  static const double iconMedium = 22;
  static const double iconLarge = 28;
  static const double contentMaxWidth = 1200;
  static const double formMaxWidth = 640;
}

abstract final class AppMotion {
  static const Duration quick = Duration(milliseconds: 120);
  static const Duration standard = Duration(milliseconds: 200);
  static const Duration deliberate = Duration(milliseconds: 280);
  static const Duration navigation = Duration(milliseconds: 260);
  static const Duration pageReveal = Duration(milliseconds: 260);
  static const Duration overlay = Duration(milliseconds: 240);
  static const Curve standardCurve = Curves.easeInOut;
  static const Curve enterCurve = Curves.easeOutCubic;

  /// Resolves a motion duration against the platform's reduced-animation
  /// preference. Business actions never wait for these presentation timings.
  static Duration durationFor(BuildContext context, Duration duration) {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return reduceMotion ? Duration.zero : duration;
  }

  /// Shared timing and easing for dialogs and modal sheets.
  static AnimationStyle overlayStyle(
    BuildContext context, {
    Duration? duration,
    Duration? reverseDuration,
  }) {
    return AnimationStyle(
      duration: durationFor(context, duration ?? overlay),
      reverseDuration: durationFor(context, reverseDuration ?? standard),
      curve: enterCurve,
      reverseCurve: Curves.easeInCubic,
    );
  }

  /// Shared subtle route transition for in-app destinations.
  ///
  /// The transition becomes immediate when the user requests reduced motion.
  static PageRouteBuilder<T> pageRoute<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    RouteSettings? settings,
  }) {
    final routeDuration = durationFor(context, navigation);
    final reverseDuration = durationFor(context, standard);

    return PageRouteBuilder<T>(
      settings: settings,
      transitionDuration: routeDuration,
      reverseTransitionDuration: reverseDuration,
      pageBuilder: (context, animation, secondaryAnimation) => builder(context),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: enterCurve,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.018, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}

