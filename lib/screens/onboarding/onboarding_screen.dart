import 'package:flutter/material.dart';

import '../../app/design_tokens.dart';
import '../../services/onboarding_service.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.userId,
    required this.onFinished,
  });

  final String userId;
  final VoidCallback onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _steps = <_OnboardingStep>[
    _OnboardingStep(
      title: 'Your business, clearly presented',
      description:
          'Add your business name, contact details, address and optional KRA PIN. These details form the identity shown on your invoices.',
      detail: 'Open More → Business settings to review or update your profile.',
      icon: Icons.storefront_outlined,
    ),
    _OnboardingStep(
      title: 'Set your invoice defaults',
      description:
          'Choose your currency, invoice prefix and default due period. If your business is VAT registered, configure the VAT setting and rate. Add the payment details and footer message you want customers to see.',
      detail:
          'You can change these settings later; they do not rewrite existing invoice records.',
      icon: Icons.tune_rounded,
    ),
    _OnboardingStep(
      title: 'Keep customer details together',
      description:
          'Create customer records with the contact information you need when preparing invoices. Search and open a customer record when you need to review it.',
      detail: 'Customers is available from the main navigation.',
      icon: Icons.people_alt_outlined,
    ),
    _OnboardingStep(
      title: 'Build your products and services catalogue',
      description:
          'Save commonly used products or services so their descriptions and prices are easier to reuse when creating invoices.',
      detail: 'Open Catalog from the main navigation to manage these entries.',
      icon: Icons.inventory_2_outlined,
    ),
    _OnboardingStep(
      title: 'Create and manage invoices',
      description:
          'Start an invoice, select a customer, add line items and review the invoice before saving. Use the invoice list and invoice details to find and manage existing records.',
      detail: 'The Invoice action is available from Home and Invoices.',
      icon: Icons.receipt_long_outlined,
    ),
    _OnboardingStep(
      title: 'Review activity and documents',
      description:
          'Use the dashboard for a quick business overview and Reports for sales and payment summaries. Invoice documents can be previewed or shared from the existing invoice actions.',
      detail:
          'Archived invoices are available under More when you need to review or restore them.',
      icon: Icons.insights_outlined,
    ),
    _OnboardingStep(
      title: 'Understand offline work and sync',
      description:
          'InvoiceEasy keeps working with the data stored on this device. When a connection is available, sync can send pending changes to the cloud. Check the sync status in Account if work is waiting or needs attention.',
      detail:
          'A pending or failed sync status is not the same as a completed cloud sync.',
      icon: Icons.cloud_sync_outlined,
    ),
    _OnboardingStep(
      title: 'Account and access stay separate',
      description:
          'Account contains your sign-in profile, password reset, sync status and account actions. Subscription shows the current plan and access information.',
      detail:
          'You can return to this guide at any time from Business settings or Account.',
      icon: Icons.manage_accounts_outlined,
    ),
  ];

  final _service = OnboardingService();
  int _index = 0;
  bool _saving = false;

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);

    try {
      await _service.markCompleted(widget.userId);
      if (!mounted) return;
      widget.onFinished();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'We could not save your onboarding preference. Please try again.',
          ),
        ),
      );
      setState(() => _saving = false);
    }
  }

  void _back() {
    if (_saving || _index == 0) return;
    setState(() => _index--);
  }

  void _next() {
    if (_saving) return;
    if (_index == _steps.length - 1) {
      _finish();
      return;
    }
    setState(() => _index++);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final step = _steps[_index];
    final duration = reduceMotion ? Duration.zero : AppMotion.deliberate;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 8,
        title: LayoutBuilder(
          builder: (context, constraints) {
            return FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                constraints.maxWidth < 180
                    ? 'InvoiceEasy'
                    : 'Welcome to InvoiceEasy',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge?.copyWith(fontSize: 18),
              ),
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : _finish,
            child: const Text('Skip'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'STEP ${_index + 1} OF ${_steps.length}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ),
                      Text(
                        '${((_index + 1) / _steps.length * 100).round()}%',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Semantics(
                    label: 'Onboarding progress',
                    value: 'Step ${_index + 1} of ${_steps.length}',
                    child: ExcludeSemantics(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        child: LinearProgressIndicator(
                          value: (_index + 1) / _steps.length,
                          minHeight: 7,
                          backgroundColor: colors.surfaceContainerHighest,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: duration,
                      reverseDuration: duration,
                      switchInCurve: AppMotion.enterCurve,
                      transitionBuilder: (child, animation) {
                        final slide = Tween<Offset>(
                          begin: const Offset(0.035, 0),
                          end: Offset.zero,
                        ).animate(animation);
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(position: slide, child: child),
                        );
                      },
                      child: _StepContent(
                        key: ValueKey(_index),
                        step: step,
                        index: _index,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final compact = constraints.maxWidth < 360;
                      final backButton = OutlinedButton.icon(
                        onPressed: _index == 0 || _saving ? null : _back,
                        icon: const Icon(Icons.arrow_back_rounded),
                        label: const Text('Back'),
                      );
                      final nextButton = FilledButton.icon(
                        onPressed: _saving ? null : _next,
                        icon: Icon(
                          _index == _steps.length - 1
                              ? Icons.check_rounded
                              : Icons.arrow_forward_rounded,
                        ),
                        label: AnimatedSwitcher(
                          duration: duration,
                          child: Text(
                            _saving
                                ? 'Saving…'
                                : _index == _steps.length - 1
                                ? 'Get started'
                                : 'Next',
                            key: ValueKey('onboarding-action-$_saving-$_index'),
                          ),
                        ),
                      );

                      if (compact) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(width: double.infinity, child: nextButton),
                            const SizedBox(height: 8),
                            SizedBox(width: double.infinity, child: backButton),
                          ],
                        );
                      }

                      return Row(
                        children: [backButton, const Spacer(), nextButton],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StepContent extends StatelessWidget {
  const _StepContent({super.key, required this.step, required this.index});

  final _OnboardingStep step;
  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SingleChildScrollView(
      key: ValueKey('onboarding-content-$index'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(AppRadii.lg),
              ),
              alignment: Alignment.center,
              child: Icon(
                step.icon,
                size: 36,
                color: colors.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Semantics(
            header: true,
            child: Text(
              step.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                height: 1.15,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            step.description,
            style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(AppRadii.md),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb_outline_rounded, color: colors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    step.detail,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingStep {
  const _OnboardingStep({
    required this.title,
    required this.description,
    required this.detail,
    required this.icon,
  });

  final String title;
  final String description;
  final String detail;
  final IconData icon;
}
