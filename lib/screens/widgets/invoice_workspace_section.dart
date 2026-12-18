import 'package:flutter/material.dart';

import '../../app/design_tokens.dart';
import 'app_card.dart';

/// Expandable invoice form group with restrained, reduced-motion-aware motion.
class InvoiceWorkspaceSection extends StatefulWidget {
  const InvoiceWorkspaceSection({
    super.key,
    required this.title,
    required this.child,
    this.initiallyExpanded = true,
  });

  final String title;
  final Widget child;
  final bool initiallyExpanded;

  @override
  State<InvoiceWorkspaceSection> createState() =>
      _InvoiceWorkspaceSectionState();
}

class _InvoiceWorkspaceSectionState extends State<InvoiceWorkspaceSection> {
  late bool expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: expanded,
            child: InkWell(
              key: ValueKey('invoice-section-${widget.title}-toggle'),
              borderRadius: BorderRadius.circular(AppRadii.sm),
              onTap: () => setState(() => expanded = !expanded),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSizes.minTouchTarget,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.title,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      AnimatedRotation(
                        turns: expanded ? 0 : -.25,
                        duration: reduceMotion
                            ? Duration.zero
                            : AppMotion.quick,
                        child: const Icon(Icons.expand_more_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          ClipRect(
            child: reduceMotion
                ? SizedBox(
                    key: ValueKey('invoice-section-${widget.title}-size'),
                    child: _sectionContent(),
                  )
                : AnimatedSize(
                    key: ValueKey('invoice-section-${widget.title}-size'),
                    duration: AppMotion.standard,
                    curve: AppMotion.enterCurve,
                    alignment: Alignment.topCenter,
                    child: _sectionContent(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _sectionContent() => expanded
      ? Padding(
          key: ValueKey('invoice-section-${widget.title}-content'),
          padding: const EdgeInsets.only(top: 8),
          child: widget.child,
        )
      : const SizedBox(
          key: ValueKey('invoice-section-collapsed'),
          width: double.infinity,
          height: 0,
        );
}
