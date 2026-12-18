import 'package:flutter/material.dart';

import '../../app/design_tokens.dart';
import 'app_card.dart';

/// Compact financial summary card that adapts its internal layout to the
/// width allocated by the dashboard grid.
///
/// The value remains a single visual line (scaled down when necessary) so
/// narrow phone cards do not wrap financial amounts into a tall column.
class StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final String? trend;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.trend,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 190;
        final dense = constraints.maxWidth < 150;
        final padding = dense
            ? const EdgeInsets.all(6)
            : compact
            ? const EdgeInsets.all(AppSpacing.xs)
            : const EdgeInsets.all(AppSpacing.lg);
        final labelStyle = Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant);
        final valueStyle =
            (dense
                    ? Theme.of(context).textTheme.titleMedium
                    : Theme.of(context).textTheme.titleLarge)
                ?.copyWith(fontWeight: FontWeight.w800);
        final trendStyle = Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: colorScheme.primary);

        final content = dense
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(AppRadii.xs),
                        ),
                        alignment: Alignment.center,
                        child: Icon(icon, size: 16, color: colorScheme.primary),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          softWrap: false,
                          style: labelStyle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  _ScaleDownText(value, style: valueStyle),
                  if (trend != null) ...[
                    const SizedBox(height: 1),
                    _ScaleDownText(trend!, style: trendStyle),
                  ],
                ],
              )
            : Row(
                children: [
                  Container(
                    width: compact ? 36 : 44,
                    height: compact ? 36 : 44,
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      icon,
                      size: compact ? 21 : AppSizes.iconLarge,
                      color: colorScheme.primary,
                    ),
                  ),
                  SizedBox(width: compact ? AppSpacing.xs : AppSpacing.sm),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          softWrap: false,
                          style: labelStyle,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        _ScaleDownText(value, style: valueStyle),
                        if (trend != null) ...[
                          const SizedBox(height: 2),
                          _ScaleDownText(trend!, style: trendStyle),
                        ],
                      ],
                    ),
                  ),
                ],
              );

        return AppCard(
          padding: padding,
          child: SizedBox.expand(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth - padding.horizontal,
                ),
                child: content,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Keeps important numbers on one line without clipping or forcing the card
/// to grow beyond the grid tile's height.
class _ScaleDownText extends StatelessWidget {
  const _ScaleDownText(this.text, {this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Text(text, maxLines: 1, softWrap: false, style: style),
      ),
    );
  }
}
