import 'package:flutter/material.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// Button variants of the v2 component sheet (DESIGN-V2 "Component inventory").
enum MtBtnKind {
  /// One per region: the main action.
  filled,

  /// Secondary action: transparent, border `line`, text `text`.
  line,

  /// "Añadir cuenta": transparent, border and text `accent`.
  outline,

  /// "Cancelar esta cuenta": no border, text `accent`.
  ghost,

  /// "Salir de Multitec": border and text `warnText`.
  danger,
}

/// Blocky button: min height 44 (large 52), radius 5, border 2, Ubuntu 500 16
/// (large 700), icon 18 with a gap of 8. Disabled: transparent, border `line`,
/// text `stateOff`.
class MtBtn extends StatelessWidget {
  const MtBtn({
    required this.label,
    required this.onPressed,
    this.kind = MtBtnKind.filled,
    this.large = false,
    this.icon,
    this.trailingIcon,
    this.expand = false,
    this.semanticsHint,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final MtBtnKind kind;
  final bool large;
  final IconData? icon;

  /// After the label, e.g. open-in-new for a page outside the app.
  final IconData? trailingIcon;

  /// Full width.
  final bool expand;
  final String? semanticsHint;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final enabled = onPressed != null;
    late Color fill;
    late Color border;
    late Color fg;
    switch (kind) {
      case MtBtnKind.filled:
        fill = c.accent;
        border = c.accent;
        fg = c.onAccent;
      case MtBtnKind.line:
        fill = Colors.transparent;
        border = c.line;
        fg = c.text;
      case MtBtnKind.outline:
        fill = Colors.transparent;
        border = c.accent;
        fg = c.accent;
      case MtBtnKind.ghost:
        fill = Colors.transparent;
        border = Colors.transparent;
        fg = c.accent;
      case MtBtnKind.danger:
        fill = Colors.transparent;
        border = c.warnText;
        fg = c.warnText;
    }
    if (!enabled) {
      fill = Colors.transparent;
      border = kind == MtBtnKind.ghost ? Colors.transparent : c.line;
      fg = c.stateOff;
    }
    final style = TextStyle(
      fontFamily: MtTypography.family,
      fontSize: MtFontSize.base,
      fontWeight: large ? FontWeight.w700 : FontWeight.w500,
      height: 1.2,
      color: fg,
    );
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            label,
            style: style,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (trailingIcon != null) ...[
          const SizedBox(width: 8),
          Icon(trailingIcon, size: 18, color: fg),
        ],
      ],
    );
    final radius = context.mtShape.radius;
    return Semantics(
      button: true,
      enabled: enabled,
      hint: semanticsHint,
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: border, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: large ? 52 : 44,
              minWidth: expand ? double.infinity : 0,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: kind == MtBtnKind.ghost ? 12 : 20,
                vertical: 8,
              ),
              child: Center(widthFactor: expand ? null : 1, child: content),
            ),
          ),
        ),
      ),
    );
  }
}
