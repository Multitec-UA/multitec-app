import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_breakpoints.dart';
import 'package:multitec_app/core/ui/layout/mt_focus_ring.dart';

/// Hover state and focus ring for one option of a chip row or a segmented
/// control (DESKTOP.md §9: hover = border `stateOff`; focus = 2 px ring).
class _Hoverable extends StatefulWidget {
  const _Hoverable({required this.radius, required this.builder});

  final BorderRadius radius;
  // ignore: avoid_positional_boolean_parameters
  final Widget Function(bool hovered, ValueChanged<bool> onHover) builder;

  @override
  State<_Hoverable> createState() => _HoverableState();
}

class _HoverableState extends State<_Hoverable> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) => MtFocusRing(
    radius: widget.radius,
    child: widget.builder(_hover && context.isDesktop, (h) {
      if (h != _hover) setState(() => _hover = h);
    }),
  );
}

/// Segmented control: container border 1 `line`, radius 5, padding 3, gap 3;
/// options 38 tall (44 with the container), selected fill `accent`.
class MtSegmented<T> extends StatelessWidget {
  const MtSegmented({
    required this.options,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<(T, String, IconData?)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      decoration: BoxDecoration(
        color: c.inkRaised,
        borderRadius: context.mtShape.radius,
        border: Border.all(color: c.line),
      ),
      child: Row(
        children: [
          for (var i = 0; i < options.length; i++) ...[
            if (i > 0) const SizedBox(width: 3),
            Expanded(
              child: _Hoverable(
                radius: context.mtShape.radiusSm,
                builder: (hovered, onHover) {
                  final on = options[i].$1 == selected;
                  final fg = on ? c.onAccent : c.textDim;
                  return Semantics(
                    button: true,
                    selected: on,
                    label: options[i].$2,
                    excludeSemantics: true,
                    // The 38 px fill sits inside a 44 px tap area that
                    // reaches over the container's padding (R2-8).
                    child: InkWell(
                      onTap: () => onSelected(options[i].$1),
                      onHover: onHover,
                      hoverColor: context.isDesktop ? Colors.transparent : null,
                      focusColor: context.isDesktop ? Colors.transparent : null,
                      borderRadius: context.mtShape.radiusSm,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Container(
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: on ? c.accent : null,
                            borderRadius: context.mtShape.radiusSm,
                            border: hovered && !on
                                ? Border.all(color: c.stateOff)
                                : null,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (options[i].$3 != null) ...[
                                Icon(options[i].$3, size: 16, color: fg),
                                const SizedBox(width: 6),
                              ],
                              Flexible(
                                child: Text(
                                  options[i].$2,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: MtFontSize.sm,
                                    fontWeight: on
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: fg,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Filter chips: blocky 36 px (44 tap), radius 5, border 1 `line`; selected =
/// text-colour fill. Never pills; [counts] only on a desktop (Servicios).
class MtChips<T> extends StatelessWidget {
  const MtChips({
    required this.options,
    required this.selected,
    required this.onSelected,
    this.counts,
    super.key,
  });

  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  /// A number after each label ("Google 5").
  final Map<T, int>? counts;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Wrap(
      spacing: 8,
      children: [
        for (final (value, label) in options)
          _Hoverable(
            radius: context.mtShape.radius,
            builder: (hovered, onHover) {
              final on = value == selected;
              final n = counts?[value];
              return Semantics(
                button: true,
                selected: on,
                label: n == null ? label : '$label $n',
                excludeSemantics: true,
                child: InkWell(
                  onTap: () => onSelected(value),
                  onHover: onHover,
                  hoverColor: context.isDesktop ? Colors.transparent : null,
                  focusColor: context.isDesktop ? Colors.transparent : null,
                  child: SizedBox(
                    height: 44,
                    child: Center(
                      widthFactor: 1,
                      // No `alignment` on this box: with one it grows to the
                      // full width the Wrap offers, and the four chips become
                      // four bars (R2-2). The label centres itself instead.
                      child: Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: on ? c.text : c.inkRaised,
                          borderRadius: context.mtShape.radius,
                          border: Border.all(
                            color: on
                                ? c.text
                                : hovered
                                ? c.stateOff
                                : c.line,
                          ),
                        ),
                        child: Center(
                          widthFactor: 1,
                          child: Text.rich(
                            TextSpan(
                              text: label,
                              children: [
                                if (n != null)
                                  TextSpan(
                                    text: '  $n',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: on ? c.ink : c.textDim,
                                    ),
                                  ),
                              ],
                            ),
                            style: TextStyle(
                              fontSize: MtFontSize.sm,
                              fontWeight: on
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: on ? c.ink : c.text,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
