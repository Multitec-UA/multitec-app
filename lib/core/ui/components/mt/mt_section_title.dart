import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/components/mt/mt_hover_fill.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_breakpoints.dart';
import 'package:multitec_app/core/ui/layout/mt_focus_ring.dart';

/// Section title: 13 / 700 uppercase +0.1em, a 40x4 `accent` rule below, an
/// optional link on the right (13 / 500 `accent`, 44 tall). 32 above, 12 below.
class MtSectionTitle extends StatelessWidget {
  const MtSectionTitle(
    this.title, {
    this.linkLabel,
    this.onLink,
    this.top = 32,
    this.count,
    super.key,
  });

  final String title;
  final String? linkLabel;
  final VoidCallback? onLink;
  final double top;

  /// A count on the right ("4 de 10"), 13 `textDim`, on the title's line.
  final String? count;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Padding(
      padding: EdgeInsets.only(top: top, bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  headingLevel: 2,
                  child: Text(
                    title.toUpperCase(),
                    style: TextStyle(
                      fontSize: MtFontSize.sm,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.3,
                      color: c.text,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Container(width: 40, height: 4, color: c.accent),
              ],
            ),
          ),
          if (count != null)
            Padding(
              // On the title's line, not the accent bar's.
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                count!,
                style: TextStyle(fontSize: MtFontSize.sm, color: c.textDim),
              ),
            ),
          if (linkLabel != null)
            MtFocusRing(
              radius: context.mtShape.radiusSm,
              child: InkWell(
                onTap: onLink,
                hoverColor: context.isDesktop ? mtHoverFill(context) : null,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: 44,
                    minWidth: 44,
                  ),
                  child: Align(
                    alignment: Alignment.centerRight,
                    widthFactor: 1,
                    child: Text(
                      linkLabel!,
                      style: TextStyle(
                        fontSize: MtFontSize.sm,
                        fontWeight: FontWeight.w500,
                        color: c.accent,
                      ),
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
