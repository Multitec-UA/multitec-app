import 'package:flutter/material.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// On/off switch with a square thumb, 44 px tap target.
class MtToggle extends StatelessWidget {
  const MtToggle({
    required this.value,
    required this.onChanged,
    required this.label,
    super.key,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Semantics(
      toggled: value,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: () => onChanged(!value),
        child: SizedBox(
          width: 64,
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: MtMotion.of(context),
              curve: MtMotion.ease,
              width: 52,
              height: 30,
              padding: const EdgeInsets.all(3),
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              decoration: BoxDecoration(
                color: value ? c.accent : c.line,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: value ? c.onAccent : c.textDim,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
