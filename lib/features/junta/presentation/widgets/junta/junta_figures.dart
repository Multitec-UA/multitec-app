import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// A figure card of the board (desktop): Martian Mono 34, label 13; with
/// [of], "/ 150" after the number and a bar of the share in use.
class JuntaFigure extends StatelessWidget {
  const JuntaFigure({
    required this.value,
    required this.label,
    this.of,
    super.key,
  });

  final String value;
  final String label;
  final int? of;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final used = int.tryParse(value) ?? 0;
    final total = of;
    return MtBox(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              text: value,
              children: [
                if (total != null)
                  TextSpan(
                    text: ' / $total',
                    style: mtMono(c.textDim, MtFontSize.md),
                  ),
              ],
            ),
            style: mtMono(c.text, MtFontSize.xl),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: MtFontSize.sm, color: c.textDim),
          ),
          if (total != null && total > 0) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: SizedBox(
                height: 8,
                // stretch: a ColoredBox with no child takes the smallest
                // height it is allowed, so under the Row's loose height the
                // bar was 0 px and never painted (R4-desktop 8).
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: used.clamp(0, total),
                      child: ColoredBox(color: c.accent),
                    ),
                    Expanded(
                      flex: (total - used).clamp(0, total),
                      // Dark: Gris 4 itself, as in mockup 05 (2.09 : 1);
                      // sunkenFill read as a faint smudge (R6-desktop 3).
                      child: ColoredBox(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? MtPalette.gris4
                            : c.sunkenFill,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A figure of the board on a phone: the number over its label.
class JuntaStat extends StatelessWidget {
  const JuntaStat(this.value, this.label, {super.key});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: MtFontSize.xl,
              height: 1.1,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: MtFontSize.base,
              height: 1.3,
              color: c.textDim,
            ),
          ),
        ],
      ),
    );
  }
}
