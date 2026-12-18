import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/design_tokens.dart';
import '../core/errors/app_error.dart';
import '../core/formatters.dart';
import '../core/guards/subscription_action_guard.dart';
import '../models/invoice.dart';
import '../providers/app_providers.dart';
import 'invoice_details_screen.dart';
import 'widgets/empty_state.dart';

class ArchivedInvoicesScreen extends ConsumerStatefulWidget {
  const ArchivedInvoicesScreen({super.key});

  @override
  ConsumerState<ArchivedInvoicesScreen> createState() =>
      _ArchivedInvoicesScreenState();
}

class _ArchivedInvoicesScreenState
    extends ConsumerState<ArchivedInvoicesScreen> {
  String _query = '';
  final Set<String> _busyInvoiceIds = <String>{};

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(invoicesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Archived invoices')),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorState(
          error: e,
          onRetry: () => ref.invalidate(invoicesProvider),
        ),
        data: (items) {
          final archived = items.where((i) => i.archived).toList();
          if (archived.isEmpty) {
            return const EmptyState(
              icon: Icons.archive_outlined,
              title: 'No archived invoices',
              message: 'Invoices you archive will appear here.',
            );
          }

          final normalizedQuery = _query.trim().toLowerCase();
          final visible = normalizedQuery.isEmpty
              ? archived
              : archived
                    .where(
                      (invoice) =>
                          invoice.number.toLowerCase().contains(
                            normalizedQuery,
                          ) ||
                          invoice.customerName.toLowerCase().contains(
                            normalizedQuery,
                          ),
                    )
                    .toList();

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.contentMaxWidth,
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: TextField(
                      onChanged: (value) => setState(() => _query = value),
                      decoration: InputDecoration(
                        hintText: 'Search invoice number or customer',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                onPressed: () => setState(() => _query = ''),
                                icon: const Icon(Icons.close_rounded),
                              ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 4,
                    ),
                    child: Row(
                      children: [
                        Text(
                          normalizedQuery.isEmpty
                              ? '${archived.length} archived invoice${archived.length == 1 ? '' : 's'}'
                              : '${visible.length} of ${archived.length} archived invoices',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: MediaQuery.of(context).disableAnimations
                          ? Duration.zero
                          : AppMotion.quick,
                      transitionBuilder: (child, animation) =>
                          FadeTransition(opacity: animation, child: child),
                      child: visible.isEmpty
                          ? EmptyState(
                              key: ValueKey('no-match:$_query'),
                              icon: Icons.search_off_rounded,
                              title: 'No archived invoices match',
                              message:
                                  'Try another invoice number or customer name, or clear the search above.',
                            )
                          : ListView.separated(
                              key: ValueKey('archive-list:$_query'),
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
                              itemCount: visible.length,
                              itemBuilder: (context, index) {
                                final invoice = visible[index];
                                final busy = _busyInvoiceIds.contains(
                                  invoice.id,
                                );
                                return Card(
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(
                                      AppRadii.lg,
                                    ),
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => InvoiceDetailsScreen(
                                          invoiceId: invoice.id,
                                        ),
                                      ),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(14),
                                      child: Row(
                                        children: [
                                          CircleAvatar(
                                            backgroundColor: Theme.of(
                                              context,
                                            ).colorScheme.secondaryContainer,
                                            child: Icon(
                                              Icons.archive_outlined,
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSecondaryContainer,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  invoice.number,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                                const SizedBox(height: 3),
                                                Text(
                                                  invoice.customerName,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                const SizedBox(height: 3),
                                                Text(
                                                  shortDate.format(
                                                    invoice.issueDate,
                                                  ),
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall
                                                      ?.copyWith(
                                                        color: Theme.of(context)
                                                            .colorScheme
                                                            .onSurfaceVariant,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          if (busy)
                                            SizedBox(
                                              width: 40,
                                              height: 40,
                                              child: Padding(
                                                padding: const EdgeInsets.all(
                                                  10,
                                                ),
                                                child:
                                                    MediaQuery.of(
                                                      context,
                                                    ).disableAnimations
                                                    ? const Icon(
                                                        Icons
                                                            .hourglass_top_rounded,
                                                      )
                                                    : const CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                      ),
                                              ),
                                            )
                                          else
                                            PopupMenuButton<String>(
                                              tooltip: 'Invoice actions',
                                              onSelected: (value) =>
                                                  _handleAction(
                                                    context,
                                                    invoice,
                                                    value,
                                                  ),
                                              itemBuilder: (_) => const [
                                                PopupMenuItem(
                                                  value: 'restore',
                                                  child: Text('Restore'),
                                                ),
                                                PopupMenuItem(
                                                  value: 'delete',
                                                  child: Text(
                                                    'Delete permanently',
                                                  ),
                                                ),
                                              ],
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 8),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _handleAction(
    BuildContext context,
    Invoice invoice,
    String value,
  ) async {
    if (value == 'restore') {
      if (!SubscriptionActionGuard.requireWrite(context, ref)) return;
      await _runArchiveAction(
        context,
        invoice,
        successMessage: 'Invoice restored.',
        operation: () => ref
            .read(invoicesProvider.notifier)
            .upsert(invoice.copyWith(archived: false)),
      );
      return;
    }

    if (value != 'delete') return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete permanently?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    if (!SubscriptionActionGuard.requireWrite(context, ref)) return;

    await _runArchiveAction(
      context,
      invoice,
      successMessage: 'Invoice permanently deleted.',
      operation: () => ref.read(invoicesProvider.notifier).delete(invoice.id),
    );
  }

  Future<void> _runArchiveAction(
    BuildContext context,
    Invoice invoice, {
    required String successMessage,
    required Future<void> Function() operation,
  }) async {
    setState(() => _busyInvoiceIds.add(invoice.id));
    try {
      await operation();
      if (!mounted || !context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(successMessage)));
    } catch (error) {
      if (!mounted || !context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppErrorHandler.message(
              error,
              operation: 'invoices.archive_action',
            ),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _busyInvoiceIds.remove(invoice.id);
        });
      }
    }
  }
}
