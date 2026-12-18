import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app/design_tokens.dart';
import '../core/errors/app_error.dart';
import '../core/providers/payment_engine_billing_providers.dart';
import '../core/providers/subscription_providers.dart';
import '../domain/models/subscription_models.dart';
import 'widgets/empty_state.dart';

class SubscriptionScreen extends ConsumerWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscription = ref.watch(currentSubscriptionProvider);
    final plans = ref.watch(subscriptionPlansProvider);
    final transactions = ref.watch(paymentTransactionsProvider);

    Future<void> refresh() async {
      ref.invalidate(currentSubscriptionProvider);
      ref.invalidate(subscriptionPlansProvider);
      ref.invalidate(paymentTransactionsProvider);
      await ref.read(currentSubscriptionProvider.future);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Subscription & billing')),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
              children: [
                AnimatedSwitcher(
                  duration: MediaQuery.of(context).disableAnimations
                      ? Duration.zero
                      : AppMotion.quick,
                  child: _AccessCard(
                    key: ValueKey<String>(
                      '${subscription.valueOrNull?.status.name ?? 'none'}:'
                      '${subscription.isLoading}:${subscription.hasError}',
                    ),
                    subscription: subscription.valueOrNull,
                    isLoading:
                        subscription.isLoading &&
                        subscription.valueOrNull == null,
                    hasError: subscription.hasError,
                  ),
                ),
                if (subscription.hasError) ...[
                  const SizedBox(height: 8),
                  _ErrorCard(
                    message:
                        'Unable to retrieve your subscription status. Your current access has not been changed.',
                    onRetry: () => ref.invalidate(currentSubscriptionProvider),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'Choose your plan',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Keep full InvoiceEasy access with monthly or yearly billing.',
                ),
                const SizedBox(height: AppSpacing.md),
                AnimatedSwitcher(
                  duration: MediaQuery.of(context).disableAnimations
                      ? Duration.zero
                      : AppMotion.quick,
                  child: plans.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.all(30),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (error, _) => _ErrorCard(
                      message:
                          'Unable to load plans. Check your internet connection and try again.',
                      onRetry: () => ref.invalidate(subscriptionPlansProvider),
                    ),
                    data: (items) => LayoutBuilder(
                      builder: (context, constraints) {
                        final paid = items
                            .where((p) => p.isActive && !p.isTrial)
                            .toList();
                        if (paid.isEmpty) {
                          return const EmptyState(
                            icon: Icons.event_busy_outlined,
                            title: 'No plans available',
                            message:
                                'Subscription plans are temporarily unavailable. Your current access status is shown above.',
                          );
                        }
                        final columns = constraints.maxWidth >= 760 ? 2 : 1;
                        final cardWidth = columns == 2
                            ? (constraints.maxWidth - AppSpacing.md) / 2
                            : constraints.maxWidth;
                        return Wrap(
                          spacing: AppSpacing.md,
                          runSpacing: AppSpacing.md,
                          children: paid
                              .map(
                                (plan) => SizedBox(
                                  width: cardWidth,
                                  child: _PlanCard(
                                    plan: plan,
                                    onSubscribe: () =>
                                        _choosePayment(context, ref, plan),
                                  ),
                                ),
                              )
                              .toList(),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const _InformationCard(
                  icon: Icons.verified_user_outlined,
                  title: 'Your subscription is secure',
                  message:
                      'Your subscription status is securely verified before access is activated. Payments and subscription access are managed through our secure billing system.',
                ),
                const SizedBox(height: AppSpacing.sm),
                const _InformationCard(
                  icon: Icons.support_agent_outlined,
                  title: 'Need an alternative payment method?',
                  message:
                      'If you do not have access to M-Pesa, you can contact us to arrange an alternative payment method.\n\nCall / WhatsApp: +254 738 219 953\nEmail: hempongroup@gmail.com\n\nPlease include your account details and the subscription plan you want to activate.',
                ),
                const SizedBox(height: AppSpacing.md),
                AnimatedSwitcher(
                  duration: MediaQuery.of(context).disableAnimations
                      ? Duration.zero
                      : AppMotion.quick,
                  child: transactions.when(
                    loading: () => const Padding(
                      key: ValueKey('transactions-loading'),
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (_, __) => _ErrorCard(
                      key: const ValueKey('transactions-error'),
                      message:
                          'Unable to load payment history. Please try again.',
                      onRetry: () =>
                          ref.invalidate(paymentTransactionsProvider),
                    ),
                    data: (items) => items.isEmpty
                        ? const SizedBox.shrink(
                            key: ValueKey('transactions-empty'),
                          )
                        : _PaymentHistoryCard(
                            key: const ValueKey('transactions-loaded'),
                            transactions: items.take(8).toList(),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _choosePayment(
    BuildContext context,
    WidgetRef ref,
    SubscriptionPlan plan,
  ) async {
    final method = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text(
                'Choose payment method',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.phone_android_outlined),
              title: const Text('IntaSend'),
              subtitle: const Text('Secure hosted checkout with M-Pesa/card.'),
              onTap: () => Navigator.pop(sheetContext, 'intasend'),
            ),
            ListTile(
              leading: const Icon(Icons.payments_outlined),
              title: const Text('Manual M-Pesa'),
              subtitle: const Text(
                'Pay the InvoiceEasy Till and submit the reference.',
              ),
              onTap: () => Navigator.pop(sheetContext, 'manual_mpesa'),
            ),
          ],
        ),
      ),
    );
    if (method == null || !context.mounted) return;
    if (method == 'intasend') {
      await _startIntaSend(context, ref, plan);
    } else {
      await _startManual(context, ref, plan);
    }
  }

  Future<void> _startIntaSend(
    BuildContext context,
    WidgetRef ref,
    SubscriptionPlan plan,
  ) async {
    try {
      final service = ref.read(paymentEngineBillingServiceProvider);
      final intent = await service.createPaymentIntent(
        planId: plan.id,
        provider: 'intasend',
        idempotencyKey:
            'invoice_easy_${plan.code}_${DateTime.now().microsecondsSinceEpoch}',
      );
      final started = await service.startPayment(
        paymentIntentId: intent['id'].toString(),
        provider: 'intasend',
        method: 'mpesa',
      );
      if (!context.mounted) return;
      await _showPaymentStartedDialog(context, started);
      ref.invalidate(currentSubscriptionProvider);
      ref.invalidate(subscriptionStatusProvider);
      ref.invalidate(paymentTransactionsProvider);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'We could not start the payment. Check your payment status before trying again.',
          ),
        ),
      );
    }
  }

  Future<void> _startManual(
    BuildContext context,
    WidgetRef ref,
    SubscriptionPlan plan,
  ) async {
    try {
      final service = ref.read(paymentEngineBillingServiceProvider);
      final snapshot = await service.snapshot();
      final settings = Map<String, dynamic>.from(
        snapshot['manual_payment'] as Map? ?? const {},
      );
      final intent = await service.createPaymentIntent(
        planId: plan.id,
        provider: 'manual_mpesa',
        idempotencyKey:
            'invoice_easy_manual_${plan.code}_${DateTime.now().microsecondsSinceEpoch}',
      );
      if (!context.mounted) return;
      final reference = await _manualReferenceDialog(context, settings, plan);
      if (reference == null || reference.trim().isEmpty || !context.mounted) {
        return;
      }
      await service.submitManualPayment(
        paymentIntentId: intent['id'].toString(),
        reference: reference,
      );
      if (!context.mounted) return;
      ref.invalidate(paymentTransactionsProvider);
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Payment submitted'),
          content: const Text(
            'Your M-Pesa reference has been submitted for verification. Your subscription will be activated once your payment is confirmed.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Done'),
            ),
          ],
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppErrorHandler.message(error, operation: 'billing.manual_payment'),
          ),
        ),
      );
    }
  }

  Future<String?> _manualReferenceDialog(
    BuildContext context,
    Map<String, dynamic> settings,
    SubscriptionPlan plan,
  ) async {
    final controller = TextEditingController();
    final till = settings['till_number']?.toString() ?? '';
    final name = settings['till_name']?.toString() ?? 'InvoiceEasy';
    final instructions = settings['instructions']?.toString() ?? '';
    try {
      return await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Manual M-Pesa'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pay KSh ${plan.price.toStringAsFixed(0)} to $name${till.isEmpty ? '' : ' (Till $till)'}.',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              if (instructions.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(instructions),
              ],
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'M-Pesa transaction code',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, controller.text.trim()),
              child: const Text('Submit reference'),
            ),
          ],
        ),
      );
    } finally {
      controller.dispose();
    }
  }

  Future<void> _showPaymentStartedDialog(
    BuildContext context,
    Map<String, dynamic> response,
  ) async {
    final url = response['checkout_url']?.toString();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Payment started'),
        content: Text(
          response['customer_message']?.toString() ??
              'Complete payment using the secure checkout. Your subscription will activate after server-side verification.',
        ),
        actions: [
          if (url != null && url.isNotEmpty)
            TextButton(
              onPressed: () async {
                final uri = Uri.tryParse(url);
                if (uri != null) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              child: const Text('Open payment'),
            ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }
}

class _AccessCard extends StatelessWidget {
  const _AccessCard({
    super.key,
    required this.subscription,
    required this.isLoading,
    required this.hasError,
  });

  final Subscription? subscription;
  final bool isLoading;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final sub = subscription;
    final status = sub == null
        ? isLoading
              ? 'Checking access…'
              : hasError
              ? 'Status unavailable'
              : 'No subscription'
        : switch (sub.status) {
            SubscriptionStatus.trialing => 'Free trial',
            SubscriptionStatus.active => 'Active',
            SubscriptionStatus.expired => 'Expired',
            SubscriptionStatus.cancelled => 'Cancelled',
            SubscriptionStatus.pastDue => 'Payment due',
            SubscriptionStatus.none => 'No subscription',
          };
    final days = sub?.daysRemaining;
    final tone = switch (sub?.status) {
      SubscriptionStatus.trialing ||
      SubscriptionStatus.active => Theme.of(context).colorScheme.primary,
      SubscriptionStatus.expired ||
      SubscriptionStatus.pastDue => Theme.of(context).colorScheme.error,
      _ => Theme.of(context).colorScheme.onSurfaceVariant,
    };
    final colorScheme = Theme.of(context).colorScheme;
    final detail = days == null
        ? isLoading
              ? 'Retrieving your current subscription and access status.'
              : hasError
              ? 'Your current access has not been changed while status is unavailable.'
              : 'Your subscription and billing status are managed securely by InvoiceEasy.'
        : days == 1
        ? '1 day remaining'
        : '$days days remaining';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(AppRadii.md),
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.workspace_premium_rounded,
                color: colorScheme.primary,
                size: 28,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        status,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xxs,
                        ),
                        decoration: BoxDecoration(
                          color: tone.withValues(alpha: .12),
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                        child: Text(
                          sub?.hasAccess == true
                              ? 'Access available'
                              : sub == null && (isLoading || hasError)
                              ? 'Verification pending'
                              : 'Access restricted',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: tone,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(detail, style: Theme.of(context).textTheme.bodyMedium),
                  if (isLoading && sub == null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    const LinearProgressIndicator(),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.plan, required this.onSubscribe});

  final SubscriptionPlan plan;
  final VoidCallback onSubscribe;

  @override
  Widget build(BuildContext context) {
    final annual = plan.isAnnual;
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              plan.name,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
            if ((plan.description ?? '').isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(plan.description!),
            ],
            const SizedBox(height: AppSpacing.md),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                'KSh ${plan.price.toStringAsFixed(0)}',
                maxLines: 1,
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            Text(annual ? 'per year' : 'per month'),
            if (annual)
              const Padding(
                padding: EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  'Save KSh 400 vs monthly billing',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            const Divider(),
            const SizedBox(height: AppSpacing.xs),
            ...const [
              'Unlimited invoices',
              'Customers & products',
              'Professional PDF invoices',
              'Cloud backup & sync',
              'Reports & business records',
            ].map(
              (feature) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      size: 19,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: Text(feature)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onSubscribe,
                icon: const Icon(Icons.payments_outlined),
                label: const Text('Continue to payment'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InformationCard extends StatelessWidget {
  const _InformationCard({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: colorScheme.primary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(message),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentHistoryCard extends StatelessWidget {
  const _PaymentHistoryCard({super.key, required this.transactions});

  final List<PaymentTransaction> transactions;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Payment history',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            ...transactions.map((tx) {
              final statusColor = switch (tx.status) {
                PaymentTransactionStatus.completed => Theme.of(
                  context,
                ).colorScheme.primary,
                PaymentTransactionStatus.failed => Theme.of(
                  context,
                ).colorScheme.error,
                PaymentTransactionStatus.pending => Theme.of(
                  context,
                ).colorScheme.tertiary,
                PaymentTransactionStatus.cancelled ||
                PaymentTransactionStatus.refunded => Theme.of(
                  context,
                ).colorScheme.onSurfaceVariant,
              };
              final statusLabel = switch (tx.status) {
                PaymentTransactionStatus.pending => 'Pending',
                PaymentTransactionStatus.completed => 'Completed',
                PaymentTransactionStatus.failed => 'Failed',
                PaymentTransactionStatus.cancelled => 'Cancelled',
                PaymentTransactionStatus.refunded => 'Refunded',
              };
              final date = MaterialLocalizations.of(
                context,
              ).formatMediumDate(tx.createdAt.toLocal());
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(AppRadii.sm),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(Icons.receipt_long_outlined, size: 20),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '${tx.currency} ${tx.amount.toStringAsFixed(0)}',
                                maxLines: 1,
                                softWrap: false,
                                style: textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xxs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                date,
                                style: textTheme.bodySmall?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: .12),
                                  borderRadius: BorderRadius.circular(
                                    AppRadii.pill,
                                  ),
                                ),
                                child: Text(
                                  statusLabel,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: statusColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Unable to load information',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(message),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ),
        ],
      ),
    ),
  );
}
