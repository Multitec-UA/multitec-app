import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

class MtStep {
  const MtStep({required this.title, this.subtitle});
  final String title;
  final String? subtitle;
}

/// Vertical stepper with hexagon numbers: done steps carry a check, the
/// current one is filled red, the rest are outlined.
class MtHexTimeline extends StatelessWidget {
  const MtHexTimeline({required this.steps, required this.current, super.key});

  final List<MtStep> steps;

  /// Zero-based index of the current step; steps before it are done.
  final int current;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 40,
                  child: Column(
                    children: [
                      _badge(c, i),
                      if (i < steps.length - 1)
                        Expanded(child: Container(width: 2, color: c.line)),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: 4,
                      bottom: i < steps.length - 1 ? 20 : 0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          steps[i].title,
                          style: TextStyle(
                            fontSize: MtFontSize.md,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                            color: c.text,
                          ),
                        ),
                        if (steps[i].subtitle != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            steps[i].subtitle!,
                            style: TextStyle(
                              fontSize: MtFontSize.base,
                              height: 1.4,
                              color: c.textDim,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _badge(MtColors c, int i) {
    final done = i < current;
    final now = i == current;
    final filled = done || now;
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: filled ? c.accent : null,
        shape: MtHexagon(
          side: filled
              ? BorderSide.none
              : BorderSide(color: c.stateOff, width: 2),
        ),
      ),
      child: done
          ? Icon(Icons.check_rounded, size: 20, color: c.onAccent)
          : Text(
              '${i + 1}',
              style: TextStyle(
                fontSize: MtFontSize.base,
                fontWeight: FontWeight.w700,
                color: filled ? c.onAccent : c.textDim,
              ),
            ),
    );
  }
}
