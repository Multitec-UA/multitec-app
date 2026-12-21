import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// Status as a word (13 / 700, uppercase, +0.06em) after a 10 px hexagon.
enum MtStatusKind {
  /// Filled `stateOff` hexagon: all is well.
  ok,

  /// Hollow hexagon, dim text: ending, paused.
  off,

  /// `warnText` hexagon and text: action needed.
  warn,
}

class MtStatusWord extends StatelessWidget {
  const MtStatusWord(this.label, {this.kind = MtStatusKind.ok, super.key});

  final String label;
  final MtStatusKind kind;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final color = switch (kind) {
      MtStatusKind.ok => c.text,
      MtStatusKind.off => c.textDim,
      MtStatusKind.warn => c.warnText,
    };
    final dot = switch (kind) {
      MtStatusKind.warn => c.warnText,
      _ => c.stateOff,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: ShapeDecoration(
            shape: MtHexagon(
              side: kind == MtStatusKind.off
                  ? BorderSide(color: dot, width: 2)
                  : BorderSide.none,
            ),
            color: kind == MtStatusKind.off ? null : dot,
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: MtFontSize.sm,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.78,
              height: 1.2,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
