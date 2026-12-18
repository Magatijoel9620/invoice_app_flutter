import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../app/design_tokens.dart';
import '../core/guards/subscription_action_guard.dart';
import '../models/customer.dart';
import '../providers/app_providers.dart';
import 'customer_profile_screen.dart';
import 'widgets/app_card.dart';
import 'widgets/empty_state.dart';

class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersState();
}

class _CustomersState extends ConsumerState<CustomersScreen> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(customersProvider);
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(null),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Customer'),
      ),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorState(
          error: error,
          onRetry: () => ref.invalidate(customersProvider),
        ),
        data: (items) {
          final normalized = query.trim().toLowerCase();
          final list = items.where((customer) {
            if (normalized.isEmpty) return true;
            return customer.name.toLowerCase().contains(normalized) ||
                customer.phone.toLowerCase().contains(normalized) ||
                customer.email.toLowerCase().contains(normalized) ||
                customer.address.toLowerCase().contains(normalized) ||
                customer.taxId.toLowerCase().contains(normalized);
          }).toList();

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(customersProvider),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final horizontalPadding = constraints.maxWidth >= 720
                    ? 28.0
                    : 18.0;
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    16,
                    horizontalPadding,
                    110,
                  ),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppSizes.contentMaxWidth,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Customers',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ),
                                _CountPill(
                                  value: normalized.isEmpty
                                      ? items.length
                                      : list.length,
                                  total: items.length,
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Customer profiles, balances and invoice history.',
                              style: TextStyle(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            TextField(
                              onChanged: (value) =>
                                  setState(() => query = value),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.search),
                                hintText:
                                    'Search name, phone, email or address',
                                suffixIcon: query.isEmpty
                                    ? null
                                    : IconButton(
                                        tooltip: 'Clear search',
                                        onPressed: () =>
                                            setState(() => query = ''),
                                        icon: const Icon(Icons.close),
                                      ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AnimatedSize(
                              duration: reduceMotion
                                  ? Duration.zero
                                  : AppMotion.standard,
                              curve: AppMotion.standardCurve,
                              child: AnimatedSwitcher(
                                duration: reduceMotion
                                    ? Duration.zero
                                    : AppMotion.standard,
                                switchInCurve: AppMotion.enterCurve,
                                child: list.isEmpty
                                    ? EmptyState(
                                        key: ValueKey(normalized.isEmpty),
                                        icon: normalized.isEmpty
                                            ? Icons.people_outline
                                            : Icons.search_off_rounded,
                                        title: normalized.isEmpty
                                            ? 'No customers yet'
                                            : 'No matching customers',
                                        message: normalized.isEmpty
                                            ? 'Add a customer once and reuse them on every invoice.'
                                            : 'Try another name, phone, email or address.',
                                        actionLabel: normalized.isEmpty
                                            ? 'Add customer'
                                            : null,
                                        onAction: normalized.isEmpty
                                            ? () => _edit(null)
                                            : null,
                                      )
                                    : Column(
                                        key: ValueKey('customers-$normalized'),
                                        children: list
                                            .map(
                                              (customer) => Padding(
                                                padding: const EdgeInsets.only(
                                                  bottom: AppSpacing.sm,
                                                ),
                                                child: _CustomerCard(
                                                  customer: customer,
                                                  onTap: () =>
                                                      _openProfile(customer),
                                                  onEdit: () => _edit(customer),
                                                  onDelete: () =>
                                                      _delete(customer),
                                                ),
                                              ),
                                            )
                                            .toList(),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  void _openProfile(Customer customer) {
    Navigator.push(
      context,
      PageRouteBuilder<void>(
        transitionDuration: MediaQuery.of(context).disableAnimations
            ? Duration.zero
            : AppMotion.navigation,
        pageBuilder: (_, animation, secondaryAnimation) =>
            CustomerProfileScreen(customer: customer),
        transitionsBuilder: (_, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: AppMotion.enterCurve,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.025, 0),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  Future<void> _edit(Customer? old) async {
    if (!SubscriptionActionGuard.requireWrite(context, ref)) return;
    final result = await showDialog<Customer>(
      context: context,
      builder: (_) => CustomerFormDialog(initial: old),
    );
    if (result != null && mounted) {
      await ref.read(customersProvider.notifier).upsert(result);
    }
  }

  Future<void> _delete(Customer customer) async {
    if (!SubscriptionActionGuard.requireWrite(context, ref)) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        icon: const Icon(Icons.person_remove_outlined),
        title: const Text('Delete customer?'),
        content: Text(
          'Delete ${customer.name}? Existing invoices will remain stored.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete customer'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await ref.read(customersProvider.notifier).delete(customer.id);
    }
  }
}

class _CountPill extends StatelessWidget {
  final int value;
  final int total;

  const _CountPill({required this.value, required this.total});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Text(
        value == total ? '$total' : '$value / $total',
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: colors.onSecondaryContainer,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _CustomerCard extends StatelessWidget {
  final Customer customer;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CustomerCard({
    required this.customer,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            backgroundColor: colors.primaryContainer,
            foregroundColor: colors.onPrimaryContainer,
            child: Text(
              customer.name.isEmpty ? '?' : customer.name[0].toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customer.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                if (customer.phone.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    customer.phone,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (customer.email.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    customer.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Customer actions',
            onSelected: (value) {
              if (value == 'edit') onEdit();
              if (value == 'delete') onDelete();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
    );
  }
}

class CustomerFormDialog extends StatefulWidget {
  final Customer? initial;

  const CustomerFormDialog({super.key, this.initial});

  @override
  State<CustomerFormDialog> createState() => _CustomerFormDialogState();
}

class _CustomerFormDialogState extends State<CustomerFormDialog> {
  late final TextEditingController name;
  late final TextEditingController phone;
  late final TextEditingController email;
  late final TextEditingController address;
  late final TextEditingController taxId;

  @override
  void initState() {
    super.initState();
    final customer = widget.initial;
    name = TextEditingController(text: customer?.name ?? '');
    phone = TextEditingController(text: customer?.phone ?? '');
    email = TextEditingController(text: customer?.email ?? '');
    address = TextEditingController(text: customer?.address ?? '');
    taxId = TextEditingController(text: customer?.taxId ?? '');
  }

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    email.dispose();
    address.dispose();
    taxId.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initial == null ? 'Add customer' : 'Edit customer'),
      content: SizedBox(
        width: AppSizes.formMaxWidth,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Customer name'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: address,
                minLines: 1,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Address'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: taxId,
                decoration: const InputDecoration(
                  labelText: 'Tax ID / KRA PIN (optional)',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final customerName = name.text.trim();
            if (customerName.isEmpty) return;
            Navigator.pop(
              context,
              Customer(
                id: widget.initial?.id ?? const Uuid().v4(),
                name: customerName,
                phone: phone.text.trim(),
                email: email.text.trim(),
                address: address.text.trim(),
                taxId: taxId.text.trim(),
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
