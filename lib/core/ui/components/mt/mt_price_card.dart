import 'package:flutter/material.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

class MtPriceRow {
  const MtPriceRow({
    required this.label,
    required this.value,
    this.struck = false,
    this.accent = false,
  });

  final String label;
  final String value;

  /// Crossed out (list price).
  final bool struck;

  /// Red and bold (the saving).
  final bool accent;
}

/// Price ladder: heading, rows, one highlighted "you pay today" line and a
/// closing row for what comes after.
class MtPriceCard extends StatelessWidget {
  const MtPriceCard({
    required this.heading,
    required this.rows,
    required this.highlightLabel,
    required this.highlightValue,
    this.highlightNote,
    this.footerLabel,
    this.footerValue,
    super.key,
  });

  final String heading;
  final List<MtPriceRow> rows;
  final String highlightLabel;
  final String highlightValue;
  final String? highlightNote;
  final String? footerLabel;
  final String? footerValue;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final amount = TextStyle(
      fontSize: MtFontSize.md,
      fontWeight: FontWeight.w700,
      color: c.text,
      fontFamily: MtTypography.mono,
      fontFeatures: MtTypography.tabularFigures,
    );
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: c.inkRaised,
        borderRadius: context.mtShape.radiusXl,
        border: Border.all(color: c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading.toUpperCase(),
            style: TextStyle(
              fontSize: MtFontSize.sm,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.6,
              color: c.textDim,
            ),
          ),
          const SizedBox(height: 8),
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      r.label,
                      style: TextStyle(
                        fontSize: MtFontSize.md,
                        color: c.textDim,
                      ),
                    ),
                  ),
                  Text(
                    r.value,
                    style: amount.copyWith(
                      color: r.accent ? c.accent : c.textDim,
                      decoration: r.struck ? TextDecoration.lineThrough : null,
                      fontWeight: r.accent ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          Divider(height: 24, color: c.line),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  highlightLabel,
                  style: TextStyle(
                    fontSize: MtFontSize.md,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
              ),
              Text(
                highlightValue,
                style: TextStyle(
                  fontSize: MtFontSize.xl,
                  fontWeight: FontWeight.w700,
                  color: c.accent,
                  fontFamily: MtTypography.mono,
                  fontFeatures: MtTypography.tabularFigures,
                ),
              ),
            ],
          ),
          if (highlightNote != null)
            Padding(
              padding: const EdgeInsets.only(top: 2, bottom: 8),
              child: Text(
                highlightNote!,
                style: TextStyle(fontSize: MtFontSize.base, color: c.textDim),
              ),
            ),
          if (footerLabel != null && footerValue != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      footerLabel!,
                      style: TextStyle(
                        fontSize: MtFontSize.md,
                        color: c.textDim,
                      ),
                    ),
                  ),
                  Text(footerValue!, style: amount),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
