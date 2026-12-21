import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// Twelve hexagons for the paid year: months gone are pale, today is dark,
/// months still to come are red.
class MtYearHexStrip extends StatelessWidget {
  const MtYearHexStrip({
    required this.todayIndex,
    required this.startLabel,
    required this.endLabel,
    required this.todayLabel,
    this.months = 12,
    super.key,
  });

  /// Month of the paid year that contains today (0 to months - 1), or -1 when
  /// the year has not started and months, or `months` when it is over.
  final int todayIndex;
  final String startLabel;
  final String endLabel;
  final String todayLabel;
  final int months;

  /// Index of the month containing [now] in a year that ends on [end].
  static int indexFor(DateTime now, DateTime end) {
    final start = DateTime(end.year - 1, end.month, end.day);
    final i = (now.year - start.year) * 12 + now.month - start.month;
    // The month of the end date itself still belongs to the paid year.
    if (i >= 12 && now.isBefore(end)) return 11;
    return i.clamp(-1, 12);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final labelStyle = TextStyle(fontSize: MtFontSize.sm, color: c.textDim);
    return Semantics(
      label: '$startLabel, $todayLabel, $endLabel',
      excludeSemantics: true,
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, box) {
              const gap = 4.0;
              final w = (box.maxWidth - gap * (months - 1)) / months;
              return Row(
                children: [
                  for (var i = 0; i < months; i++) ...[
                    if (i > 0) const SizedBox(width: gap),
                    Container(
                      width: w,
                      height: w * 0.92,
                      decoration: ShapeDecoration(
                        shape: const MtHexagon(),
                        color: i < todayIndex
                            ? c.line
                            : i == todayIndex
                            ? c.text
                            : c.accent,
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(startLabel, style: labelStyle),
              if (todayIndex >= 0 && todayIndex < months)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 9,
                      decoration: ShapeDecoration(
                        shape: const MtHexagon(),
                        color: c.text,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(todayLabel, style: labelStyle),
                  ],
                ),
              Text(endLabel, style: labelStyle),
            ],
          ),
        ],
      ),
    );
  }
}
