import 'package:flutter/material.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// Horizontal row of filters, 44 px tall, scrolls when the labels do not fit.
class MtFilterBar<T> extends StatelessWidget {
  const MtFilterBar({
    required this.options,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  /// Label for each value, in display order.
  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    // A soft fade at the right edge says the row scrolls.
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) => const LinearGradient(
        colors: [Colors.black, Colors.black, Colors.transparent],
        stops: [0, 0.92, 1],
      ).createShader(rect),
      child: SizedBox(
        height: 48,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: options.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, i) {
            final (value, label) = options[i];
            final on = value == selected;
            return Semantics(
              button: true,
              selected: on,
              label: label,
              excludeSemantics: true,
              child: InkWell(
                onTap: () => onSelected(value),
                borderRadius: context.mtShape.radius,
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 64,
                    minHeight: 44,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: on ? c.accent : c.inkRaised,
                    borderRadius: context.mtShape.radius,
                    border: Border.all(color: on ? c.accent : c.line),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: MtFontSize.base,
                      fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                      color: on ? c.onAccent : c.textDim,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Fixed-width segmented control (theme, language): all options visible.
class MtSegmented<T> extends StatelessWidget {
  const MtSegmented({
    required this.options,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    // 44 px options inside a 1 px border.
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: c.inkRaised,
        borderRadius: context.mtShape.radius,
        border: Border.all(color: c.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (value, label) in options)
            Semantics(
              button: true,
              selected: value == selected,
              label: label,
              excludeSemantics: true,
              child: InkWell(
                onTap: () => onSelected(value),
                child: Container(
                  constraints: const BoxConstraints(minWidth: 72),
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  color: value == selected ? c.accent : null,
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: MtFontSize.sm,
                      fontWeight: value == selected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: value == selected ? c.onAccent : c.textDim,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
