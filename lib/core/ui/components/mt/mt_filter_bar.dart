import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// One row of filter chips that scrolls when the labels do not fit. Each
/// chip looks like one of `MtChips`: 36 px in a 44 px tap area, radius 5,
/// selected = text-colour fill.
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
        height: 44,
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
                child: Center(
                  widthFactor: 1,
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: on ? c.text : c.inkRaised,
                      borderRadius: context.mtShape.radius,
                      border: Border.all(color: on ? c.text : c.line),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: MtFontSize.sm,
                        fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                        color: on ? c.ink : c.text,
                      ),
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
