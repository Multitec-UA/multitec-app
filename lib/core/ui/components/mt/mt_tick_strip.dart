import 'package:flutter/material.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// Countdown of a seat to its next charge: [total] ticks, the last
/// [remaining] ones red. The unit is always written next to it by the caller.
class MtTickStrip extends StatelessWidget {
  const MtTickStrip({
    required this.total,
    required this.remaining,
    this.semanticLabel,
    super.key,
  });

  final int total;
  final int remaining;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final left = remaining.clamp(0, total);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: SizedBox(
        height: 28,
        child: Row(
          children: [
            for (var i = 0; i < total; i++) ...[
              if (i > 0) const SizedBox(width: 2),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: i >= total - left ? c.accent : c.line,
                    borderRadius: BorderRadius.circular(1),
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
