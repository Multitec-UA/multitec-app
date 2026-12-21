import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/components/mt/mt_hex_dot.dart';
import 'package:multitec_app/core/ui/components/mt/mt_tone.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// Hexagon dot plus an uppercase status word. The word carries the meaning;
/// the dot is grey for healthy states and red for action or alarm.
class MtStatusPill extends StatelessWidget {
  const MtStatusPill({
    required this.label,
    this.tone = MtTone.neutral,
    this.textColor,
    super.key,
  });

  final String label;
  final MtTone tone;

  /// For a dark surface that does not follow the theme.
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          MtHexDot(color: tone.dot(context), size: 13),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label.toUpperCase(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: MtFontSize.sm,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                height: 1.25,
                color:
                    textColor ?? (tone == MtTone.alarm ? c.warnText : c.text),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
