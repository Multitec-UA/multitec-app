import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_breakpoints.dart';
import 'package:multitec_app/core/ui/layout/mt_focus_ring.dart';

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
///
/// Desktop (>= 1024 px, DESKTOP.md §6 and §9): never full width ([expand] is
/// ignored: min 160, max 360), a hover state per kind and a 2 px focus ring.
class MtBtn extends StatefulWidget {
  const MtBtn({
    required this.label,
    required this.onPressed,
    this.kind = MtBtnKind.filled,
    this.large = false,
    this.icon,
    this.trailingIcon,
    this.expand = false,
    this.semanticsHint,
    this.autofocus = false,
    this.fillOnDesktop = false,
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
  final bool autofocus;

  /// The one exception to "no full-width button on a desktop": the pay
  /// button that is the only action of the checkout summary card.
  final bool fillOnDesktop;

  @override
  State<MtBtn> createState() => _MtBtnState();
}

class _MtBtnState extends State<MtBtn> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final kind = widget.kind;
    final large = widget.large;
    final icon = widget.icon;
    final trailingIcon = widget.trailingIcon;
    final label = widget.label;
    final onPressed = widget.onPressed;
    final desktop = context.isDesktop;
    // DK1-7: no button stretches across a desktop column.
    final expand = widget.expand && (!desktop || widget.fillOnDesktop);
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
    if (enabled && _hover && desktop) {
      switch (kind) {
        case MtBtnKind.filled:
          fill = c.accentHover;
          border = c.accentHover;
        case MtBtnKind.line:
          fill = c.sunkenFill;
          border = c.stateOff;
        case MtBtnKind.outline:
        case MtBtnKind.ghost:
          fill = c.accent.withValues(alpha: 0.08);
        case MtBtnKind.danger:
          fill = c.warnText.withValues(alpha: 0.08);
      }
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
    final button = MtFocusRing(
      radius: radius,
      child: Semantics(
        button: true,
        enabled: enabled,
        hint: widget.semanticsHint,
        child: Material(
          color: fill,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: border, width: 2),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            autofocus: widget.autofocus,
            onHover: (h) => setState(() => _hover = h),
            hoverColor: context.isDesktop ? Colors.transparent : null,
            focusColor: context.isDesktop ? Colors.transparent : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: large ? 52 : 44,
                minWidth: expand
                    ? double.infinity
                    : desktop && kind != MtBtnKind.ghost
                    ? MtLayout.buttonMin
                    : 0,
                maxWidth: desktop && !expand
                    ? MtLayout.buttonMax
                    : double.infinity,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: kind == MtBtnKind.ghost
                      ? 12
                      : desktop
                      ? 24
                      : 20,
                  vertical: 8,
                ),
                child: Center(widthFactor: expand ? null : 1, child: content),
              ),
            ),
          ),
        ),
      ),
    );
    // A parent that stretches its children (a Column with `stretch`) must
    // not stretch the button on a desktop: it keeps its own width, at the
    // start of the line.
    if (!desktop || expand) return button;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: button,
    );
  }
}
