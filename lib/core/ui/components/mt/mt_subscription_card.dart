import 'package:flutter/material.dart';
import 'package:multitec_app/core/ui/components/mt/mt_status_pill.dart';
import 'package:multitec_app/core/ui/components/mt/mt_tone.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

class MtCardAction {
  const MtCardAction({required this.label, required this.onPressed});
  final String label;
  final VoidCallback? onPressed;
}

/// One card for both subscriptions. Header (kicker + status pill), a meter
/// slot (ring or ticks), one sentence, and up to two actions of 44 px or more.
///
/// [meterBeside] puts the meter left of the sentence (the ring); otherwise it
/// sits above the sentence and spans the card (the ticks).
class MtSubscriptionCard extends StatelessWidget {
  const MtSubscriptionCard({
    required this.kicker,
    required this.statusLabel,
    required this.headline,
    this.tone = MtTone.neutral,
    this.meter,
    this.meterBeside = true,
    this.detail,
    this.primary,
    this.secondary,
    this.primaryIsOutlined = false,
    this.footer,
    super.key,
  });

  final String kicker;
  final String statusLabel;
  final MtTone tone;
  final Widget? meter;
  final bool meterBeside;

  /// The one sentence that says the state (bold).
  final String headline;

  /// Optional second line (regular weight).
  final String? detail;
  final MtCardAction? primary;
  final MtCardAction? secondary;

  /// Calm states use a line button as primary; action states a filled one.
  final bool primaryIsOutlined;

  /// Extra content under the sentence (the year strip in the manage screen).
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          headline,
          style: TextStyle(
            fontSize: MtFontSize.md,
            height: 1.3,
            fontWeight: FontWeight.w700,
            color: c.text,
          ),
        ),
        if (detail != null) ...[
          const SizedBox(height: 4),
          Text(
            detail!,
            style: TextStyle(
              fontSize: MtFontSize.base,
              height: 1.4,
              color: c.textDim,
            ),
          ),
        ],
      ],
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.inkRaised,
        borderRadius: context.mtShape.radiusXl,
        border: Border.all(color: c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    kicker.toUpperCase(),
                    style: TextStyle(
                      fontSize: MtFontSize.sm,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                      height: 1.3,
                      color: c.accent,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 156),
                child: MtStatusPill(label: statusLabel, tone: tone),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (meter != null && meterBeside)
            Row(
              children: [
                meter!,
                const SizedBox(width: 16),
                Expanded(child: text),
              ],
            )
          else ...[
            if (meter != null) ...[meter!, const SizedBox(height: 12)],
            text,
          ],
          if (footer != null) ...[const SizedBox(height: 16), footer!],
          if (primary != null || secondary != null) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                if (primary != null)
                  Expanded(
                    child: _button(
                      context,
                      primary!,
                      outlined: primaryIsOutlined,
                    ),
                  ),
                if (primary != null && secondary != null)
                  const SizedBox(width: 8),
                if (secondary != null)
                  Expanded(child: _button(context, secondary!, outlined: true)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _button(
    BuildContext context,
    MtCardAction a, {
    required bool outlined,
  }) {
    final textDim = context.mtColors.textDim;
    final child = Text(a.label, textAlign: TextAlign.center, maxLines: 2);
    const style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(0, 48)),
      // A label that wraps grows the button instead of spilling over it.
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      ),
    );
    return outlined
        ? OutlinedButton(
            onPressed: a.onPressed,
            style: style.merge(
              OutlinedButton.styleFrom(
                disabledForegroundColor: textDim,
                disabledBackgroundColor: Colors.transparent,
              ),
            ),
            child: child,
          )
        : FilledButton(onPressed: a.onPressed, style: style, child: child);
  }
}
