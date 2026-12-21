import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// Horizontal stepper for a flow: one labelled hexagon per step. Steps before
/// [current] show a check, the current one is filled, the rest are outlined.
class MtHexStepper extends StatelessWidget {
  const MtHexStepper({required this.labels, required this.current, super.key});

  final List<String> labels;
  final int current;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: Semantics(
              label: '${i + 1}/${labels.length} ${labels[i]}',
              selected: i == current,
              excludeSemantics: true,
              child: Column(
                children: [
                  Container(
                    width: 44,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: ShapeDecoration(
                      color: i <= current ? c.accent : null,
                      shape: MtHexagon(
                        side: i <= current
                            ? BorderSide.none
                            : BorderSide(color: c.stateOff, width: 2),
                      ),
                    ),
                    child: i < current
                        ? Icon(Icons.check_rounded, size: 22, color: c.onAccent)
                        : Text(
                            '${i + 1}',
                            style: TextStyle(
                              fontSize: MtFontSize.base,
                              fontWeight: FontWeight.w700,
                              color: i <= current ? c.onAccent : c.textDim,
                            ),
                          ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    labels[i],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: MtFontSize.sm,
                      fontWeight: i == current
                          ? FontWeight.w700
                          : FontWeight.w400,
                      color: i == current ? c.text : c.textDim,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
