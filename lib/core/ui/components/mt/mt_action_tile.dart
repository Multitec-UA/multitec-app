import 'package:flutter/material.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// A tappable row: hexagon icon, title, optional subtitle, trailing arrow or
/// the "opens outside the app" mark. At least 44 px tall.
class MtActionTile extends StatelessWidget {
  const MtActionTile({
    required this.title,
    required this.onTap,
    this.subtitle,
    this.icon,
    this.external = false,
    this.trailing = true,
    this.leading,
    super.key,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? leading;
  final bool external;

  /// Arrow (or the outside-link mark); off when another control sits at the
  /// end of the row.
  final bool trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Semantics(
      button: true,
      label: title,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                if (leading != null || icon != null) ...[
                  leading ??
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: ShapeDecoration(
                          shape: const MtHexagon(),
                          color: c.inkSunken == c.ink ? c.line : c.inkSunken,
                        ),
                        child: Icon(icon, size: 22, color: c.text),
                      ),
                  const SizedBox(width: 16),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: MtFontSize.base,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                          color: c.text,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: TextStyle(
                            fontSize: MtFontSize.sm,
                            height: 1.35,
                            color: c.textDim,
                          ),
                        ),
                    ],
                  ),
                ),
                if (trailing) ...[
                  const SizedBox(width: 8),
                  Icon(
                    external ? Icons.open_in_new_rounded : Icons.arrow_forward,
                    size: 22,
                    color: c.textDim,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
