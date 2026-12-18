import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/design_tokens.dart';
import '../../domain/models/subscription_models.dart';
import '../../screens/subscription_screen.dart';
import '../providers/subscription_providers.dart';

class SubscriptionBanner extends ConsumerWidget {
  const SubscriptionBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = ref.watch(subscriptionAccessProvider);
    final isLocked = !access.canWrite;

    // Expired trials and paid subscriptions use the locked/read-only treatment.
    if (isLocked) {
      return _buildBanner(
        context,
        title: 'Read-only · Editing locked',
        message: 'Choose a plan to continue editing.',
        icon: Icons.lock_outline_rounded,
        isLocked: true,
      );
    }

    final days = access.daysRemaining;

    if (access.status == SubscriptionStatus.trialing) {
      if (days == null || days > 3) {
        return const SizedBox.shrink();
      }

      final title = days == 0
          ? 'Trial ends today'
          : days == 1
          ? 'Trial ends tomorrow'
          : 'Trial ending soon';
      final message = days == 0
          ? 'Upgrade to keep full access.'
          : days == 1
          ? '1 day left on your trial.'
          : '$days days left on your trial.';

      return _buildBanner(
        context,
        title: title,
        message: message,
        icon: Icons.workspace_premium_outlined,
      );
    }

    if (access.status == SubscriptionStatus.active) {
      // A valid paid subscription receives its own warning, distinct from trial.
      if (days == null || days > 3) {
        return const SizedBox.shrink();
      }

      final title = days == 0
          ? 'Subscription ends today'
          : days == 1
          ? 'Subscription ends tomorrow'
          : 'Subscription ending soon';
      final message = days == 0
          ? 'Renew your plan to keep full access.'
          : days == 1
          ? '1 day left on your subscription.'
          : '$days days left on your subscription.';

      return _buildBanner(
        context,
        title: title,
        message: message,
        icon: Icons.workspace_premium_outlined,
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildBanner(
    BuildContext context, {
    required String title,
    required String message,
    required IconData icon,
    bool isLocked = false,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final foreground = isLocked
        ? colorScheme.onErrorContainer
        : colorScheme.onSecondaryContainer;
    final background = isLocked
        ? colorScheme.errorContainer
        : colorScheme.secondaryContainer;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final textScale = MediaQuery.textScalerOf(context).scale(1);
          final compact = constraints.maxWidth < 480 || textScale > 1.3;

          final action = TextButton(
            onPressed: () => _openSubscription(context),
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 12),
              tapTargetSize: MaterialTapTargetSize.padded,
              foregroundColor: foreground,
            ),
            child: Text(compact ? 'Plans' : 'View plans'),
          );

          final details = Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: foreground,
                  ),
                ),
                Text(
                  message,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: foreground),
                ),
              ],
            ),
          );

          if (compact) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: foreground),
                const SizedBox(width: 8),
                details,
                const SizedBox(width: 4),
                action,
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: foreground),
              const SizedBox(width: 8),
              details,
              const SizedBox(width: 4),
              action,
            ],
          );
        },
      ),
    );
  }

  void _openSubscription(BuildContext context) {
    Navigator.of(context).push(
      AppMotion.pageRoute<void>(
        context,
        builder: (_) => const SubscriptionScreen(),
      ),
    );
  }
}
