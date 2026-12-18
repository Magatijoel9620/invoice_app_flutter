import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../app/design_tokens.dart';
import '../core/formatters.dart';
import '../core/guards/subscription_action_guard.dart';
import '../models/product.dart';
import '../providers/app_providers.dart';
import 'widgets/app_card.dart';
import 'widgets/empty_state.dart';

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key});

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  String query = '';
  ProductType? selectedType;

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(productsProvider);
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(null),
        icon: const Icon(Icons.add),
        label: const Text('Add item'),
      ),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorState(
          error: error,
          onRetry: () => ref.invalidate(productsProvider),
        ),
        data: (items) {
          final normalized = query.trim().toLowerCase();
          final filtered = items.where((item) {
            final matchesQuery =
                normalized.isEmpty ||
                item.name.toLowerCase().contains(normalized) ||
                item.unit.toLowerCase().contains(normalized);
            final matchesType =
                selectedType == null || item.type == selectedType;
            return matchesQuery && matchesType;
          }).toList();

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(productsProvider),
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
                                    'Products & Services',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ),
                                _CatalogueCount(
                                  visible: filtered.length,
                                  total: items.length,
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Build your reusable business catalogue.',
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
                                hintText: 'Search catalogue',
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
                            const SizedBox(height: AppSpacing.sm),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  _typeFilter('All', null),
                                  const SizedBox(width: AppSpacing.xs),
                                  _typeFilter('Products', ProductType.product),
                                  const SizedBox(width: AppSpacing.xs),
                                  _typeFilter('Services', ProductType.service),
                                ],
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
                                child: filtered.isEmpty
                                    ? EmptyState(
                                        key: ValueKey(
                                          'empty-${items.isEmpty}-$normalized-$selectedType',
                                        ),
                                        icon: items.isEmpty
                                            ? Icons.inventory_2_outlined
                                            : Icons.search_off_rounded,
                                        title: items.isEmpty
                                            ? 'Your catalogue is empty'
                                            : 'No matching items',
                                        message: items.isEmpty
                                            ? 'Add products or services once and reuse them when creating invoices.'
                                            : 'Try another search or change the selected category.',
                                        actionLabel: items.isEmpty
                                            ? 'Add item'
                                            : null,
                                        onAction: items.isEmpty
                                            ? () => _edit(null)
                                            : null,
                                      )
                                    : Column(
                                        key: ValueKey(
                                          'catalogue-$normalized-$selectedType',
                                        ),
                                        children: filtered
                                            .map(
                                              (item) => Padding(
                                                padding: const EdgeInsets.only(
                                                  bottom: AppSpacing.sm,
                                                ),
                                                child: _ProductCard(
                                                  item: item,
                                                  onTap: () => _edit(item),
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

  Widget _typeFilter(String label, ProductType? type) {
    return FilterChip(
      label: Text(label),
      selected: selectedType == type,
      onSelected: (_) => setState(() => selectedType = type),
    );
  }

  Future<void> _edit(ProductItem? old) async {
    if (!SubscriptionActionGuard.requireWrite(context, ref)) return;
    final result = await showDialog<ProductItem>(
      context: context,
      builder: (_) => ProductFormDialog(initial: old),
    );
    if (result != null && mounted && result.name.isNotEmpty) {
      await ref.read(productsProvider.notifier).upsert(result);
    }
  }
}

class _CatalogueCount extends StatelessWidget {
  final int visible;
  final int total;

  const _CatalogueCount({required this.visible, required this.total});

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
        visible == total ? '$total items' : '$visible / $total',
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: colors.onSecondaryContainer,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final ProductItem item;
  final VoidCallback onTap;

  const _ProductCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isProduct = item.type == ProductType.product;
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            child: Icon(
              isProduct ? Icons.inventory_2_outlined : Icons.handyman_outlined,
              color: colors.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 3),
                Text(
                  '${isProduct ? 'Product' : 'Service'} · ${item.unit}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              money.format(item.price),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          const Icon(Icons.chevron_right, size: AppSizes.iconMedium),
        ],
      ),
    );
  }
}

class ProductFormDialog extends StatefulWidget {
  final ProductItem? initial;

  const ProductFormDialog({super.key, this.initial});

  @override
  State<ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<ProductFormDialog> {
  late final TextEditingController name;
  late final TextEditingController price;

  @override
  void initState() {
    super.initState();
    name = TextEditingController(text: widget.initial?.name ?? '');
    price = TextEditingController(text: widget.initial?.price.toString() ?? '');
  }

  @override
  void dispose() {
    name.dispose();
    price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.initial == null ? 'Add catalogue item' : 'Edit catalogue item',
      ),
      content: SizedBox(
        width: AppSizes.formMaxWidth,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: price,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Price'),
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
          onPressed: () => Navigator.pop(
            context,
            ProductItem(
              id: widget.initial?.id ?? const Uuid().v4(),
              name: name.text.trim(),
              type: widget.initial?.type ?? ProductType.service,
              price: double.tryParse(price.text) ?? 0,
              unit: widget.initial?.unit ?? 'item',
              taxable: widget.initial?.taxable ?? false,
            ),
          ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
