import 'package:flutter/material.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// Uppercase heading with the short red underline of the brand.
class MtSectionHeader extends StatelessWidget {
  const MtSectionHeader(this.title, {this.trailing, super.key});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title.toUpperCase(),
                    style: TextStyle(
                      fontSize: MtFontSize.base,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.6,
                      color: c.text,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Container(width: 40, height: 3, color: c.accent),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
