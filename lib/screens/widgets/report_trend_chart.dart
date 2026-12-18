import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/design_tokens.dart';
import '../../core/formatters.dart';

/// Presentation-only rendering for the six-period revenue trend.
///
/// Values and labels are calculated by ReportsScreen; this widget only lays
/// them out and never derives or changes report figures.
class ReportTrendChart extends StatelessWidget {
  const ReportTrendChart({
    super.key,
    required this.values,
    required this.labels,
  });

  final List<double> values;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    assert(values.length == labels.length);

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final maxValue = values.fold<double>(0, math.max);
    final summary = [
      for (var index = 0; index < values.length; index++)
        '${labels[index]}: ${values[index] == 0 ? 'no revenue' : compactMoney(values[index])}',
    ].join('; ');

    return Semantics(
      label: 'Revenue trend chart',
      value: summary,
      child: ExcludeSemantics(
        child: SizedBox(
          height: 150,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 420;
              final horizontalInset = compact ? 2.0 : 5.0;

              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(values.length, (index) {
                  final value = values[index];
                  final fraction = maxValue <= 0 ? .04 : value / maxValue;
                  final amountLabel = value == 0 ? '—' : compactMoney(value);

                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalInset,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          SizedBox(
                            height: 24,
                            width: double.infinity,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.bottomCenter,
                              child: Text(
                                amountLabel,
                                maxLines: 1,
                                softWrap: false,
                                style: textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0, end: fraction),
                            duration: AppMotion.durationFor(
                              context,
                              AppMotion.deliberate,
                            ),
                            curve: AppMotion.enterCurve,
                            builder: (context, animatedFraction, _) =>
                                Container(
                                  height: 72 * animatedFraction + 4,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: colorScheme.primary.withValues(
                                      alpha: .72,
                                    ),
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(8),
                                    ),
                                  ),
                                ),
                          ),
                          const SizedBox(height: 6),
                          SizedBox(
                            height: 18,
                            width: double.infinity,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                labels[index],
                                maxLines: 1,
                                softWrap: false,
                                style: textTheme.labelSmall,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              );
            },
          ),
        ),
      ),
    );
  }
}
