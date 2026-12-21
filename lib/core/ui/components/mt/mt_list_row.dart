import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/components/mt/mt_hover_fill.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_breakpoints.dart';
import 'package:multitec_app/core/ui/layout/mt_focus_ring.dart';

/// Where a row leads: a screen of the app or a page outside it.
enum MtRowTrail { none, inApp, external }

/// List row: min height 60, hexagon icon, title 16 / 700, sub 13 dim; an arrow
/// for a screen in the app, open-in-new for a page outside it. No divider
/// after the last row of a group ([last]).
///
/// Hover (desktop): the row fills edge to edge of its card (the fill reaches
/// over the card's 16 px padding, the card clips it). Keyboard focus: the
/// 2 px ring (DESKTOP.md §9, DK1-15).
class MtListRow extends StatefulWidget {
  const MtListRow({
    required this.title,
    this.subtitle,
    this.leading,
    this.status,
    this.trail = MtRowTrail.inApp,
    this.onTap,
    this.last = false,
    this.subtitleLive = false,
    this.oneLine = false,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;

  /// Desktop grids (DK1-12): title and subtitle on one line each, the full
  /// subtitle in a tooltip.
  final bool oneLine;

  /// A status word before the trailing icon.
  final Widget? status;
  final MtRowTrail trail;
  final VoidCallback? onTap;
  final bool last;

  /// A small hexagon before the subtitle ("En línea, 0 jugadores").
  final bool subtitleLive;

  @override
  State<MtListRow> createState() => _MtListRowState();
}

class _MtListRowState extends State<MtListRow> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final title = widget.title;
    final subtitle = widget.subtitle;
    final leading = widget.leading;
    final status = widget.status;
    final trail = widget.trail;
    final onTap = widget.onTap;
    final last = widget.last;
    final subtitleLive = widget.subtitleLive;
    return MtFocusRing(
      radius: context.mtShape.radiusLg,
      child: Semantics(
        button: onTap != null,
        link: trail == MtRowTrail.external,
        child: InkWell(
          onTap: onTap,
          // Hover is a desktop state (DESKTOP.md §9): a narrow window keeps
          // the phone look even under a mouse.
          onHover: onTap == null || !context.isDesktop
              ? null
              : (h) => setState(() => _hover = h),
          hoverColor: context.isDesktop ? Colors.transparent : null,
          focusColor: context.isDesktop ? Colors.transparent : null,
          child: CustomPaint(
            painter: _hover ? _BleedFill(mtHoverFill(context)) : null,
            child: Container(
              constraints: const BoxConstraints(minHeight: 60),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                border: last ? null : Border(bottom: BorderSide(color: c.line)),
              ),
              child: Row(
                children: [
                  if (leading != null) ...[leading, const SizedBox(width: 12)],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: widget.oneLine ? 1 : null,
                          overflow: widget.oneLine
                              ? TextOverflow.ellipsis
                              : null,
                          style: TextStyle(
                            fontSize: MtFontSize.base,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                            color: c.text,
                          ),
                        ),
                        if (subtitle != null)
                          Row(
                            children: [
                              if (subtitleLive) ...[
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: ShapeDecoration(
                                    shape: const MtHexagon(),
                                    color: c.textDim,
                                  ),
                                ),
                                const SizedBox(width: 6),
                              ],
                              Expanded(
                                child: _maybeTip(
                                  widget.oneLine,
                                  subtitle,
                                  Text(
                                    subtitle,
                                    maxLines: widget.oneLine ? 1 : null,
                                    overflow: widget.oneLine
                                        ? TextOverflow.ellipsis
                                        : null,
                                    style: TextStyle(
                                      fontSize: MtFontSize.sm,
                                      height: 1.35,
                                      color: c.textDim,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  if (status != null) ...[const SizedBox(width: 8), status],
                  if (trail != MtRowTrail.none) ...[
                    const SizedBox(width: 8),
                    Icon(
                      trail == MtRowTrail.external
                          ? Icons.open_in_new
                          : Icons.arrow_forward,
                      size: 20,
                      color: c.textDim,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _maybeTip(bool on, String text, Widget child) =>
    on ? Tooltip(message: text, child: child) : child;

/// The hover fill of a row, 16 px wider on each side than the row (the
/// padding of the card it sits in).
class _BleedFill extends CustomPainter {
  _BleedFill(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTRB(-16, 0, size.width + 16, size.height),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_BleedFill old) => old.color != color;
}
