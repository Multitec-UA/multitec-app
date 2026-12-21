import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// The v2 switch (S-4): blocky 52x32 track, radius 5, and a flat-top hexagon
/// thumb 24x22 that keeps 5 px clear on every side and travels 18 px.
///
/// Off: no fill, inset border 2 `stateOff`, thumb `stateOff`. On: fill
/// `accent`, thumb Blanco (light) / Gris 1 (dark). Disabled: border and thumb
/// `line`. Tap target 60x48.
class MtSwitch extends StatelessWidget {
  const MtSwitch({
    required this.value,
    required this.onChanged,
    required this.label,
    super.key,
  });

  final bool value;

  /// Null: disabled.
  final ValueChanged<bool>? onChanged;
  final String label;

  static const double trackWidth = 52;
  static const double trackHeight = 32;
  static const double thumbWidth = 24;
  static const double thumbHeight = 22;
  static const double inset = 5;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final enabled = onChanged != null;
    final Color thumb;
    final Color? fill;
    final Color? border;
    if (!enabled) {
      thumb = c.line;
      fill = null;
      border = c.line;
    } else if (value) {
      thumb = dark ? MtPalette.gris1 : MtPalette.blanco;
      fill = c.accent;
      border = null;
    } else {
      thumb = c.stateOff;
      fill = null;
      border = c.stateOff;
    }
    return Semantics(
      toggled: value,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => onChanged!(!value) : null,
        child: SizedBox(
          width: 60,
          height: 48,
          child: Center(
            child: AnimatedContainer(
              key: const ValueKey('mt-switch-track'),
              duration: MtMotion.of(context),
              curve: MtMotion.ease,
              width: trackWidth,
              height: trackHeight,
              decoration: BoxDecoration(
                color: fill,
                borderRadius: context.mtShape.radius,
                border: border == null
                    ? null
                    : Border.all(color: border, width: 2),
              ),
              child: Stack(
                children: [
                  AnimatedPositioned(
                    duration: MtMotion.of(context),
                    curve: MtMotion.ease,
                    // The border is drawn inside the box, so the thumb is
                    // placed from the outer edge minus it: 5 px clear either way.
                    left:
                        (value ? trackWidth - inset - thumbWidth : inset) -
                        (border == null ? 0 : 2),
                    top:
                        (trackHeight - thumbHeight) / 2 -
                        (border == null ? 0 : 2),
                    child: Container(
                      key: const ValueKey('mt-switch-thumb'),
                      width: thumbWidth,
                      height: thumbHeight,
                      decoration: ShapeDecoration(
                        shape: const MtHexagon(),
                        color: thumb,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Setting row: 16 px bold title, 13 px description, switch on the right; min
/// height 64, hairline between rows (not after the last).
class MtSettingRow extends StatelessWidget {
  const MtSettingRow({
    required this.title,
    required this.value,
    required this.onChanged,
    this.description,
    this.last = false,
    super.key,
  });

  final String title;
  final String? description;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: c.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: MtFontSize.base,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                    color: c.text,
                  ),
                ),
                if (description != null)
                  Text(
                    description!,
                    style: TextStyle(
                      fontSize: MtFontSize.sm,
                      height: 1.35,
                      color: c.textDim,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          MtSwitch(value: value, onChanged: onChanged, label: title),
        ],
      ),
    );
  }
}
