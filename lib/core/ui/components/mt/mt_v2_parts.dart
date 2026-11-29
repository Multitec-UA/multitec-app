import 'package:flutter/material.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_breakpoints.dart';
import 'package:multitec_app/core/ui/layout/mt_focus_ring.dart';

/// Row hover fill (DESKTOP.md §9): Gris 1 on a white card, Gris 4 at 40 %
/// on a dark one.
Color mtHoverFill(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? MtPalette.gris4.withValues(alpha: 0.4)
    : MtPalette.gris1;

/// Status as a word (13 / 700, uppercase, +0.06em) after a 10 px hexagon.
enum MtStatusKind {
  /// Filled `stateOff` hexagon: all is well.
  ok,

  /// Hollow hexagon, dim text: ending, paused.
  off,

  /// `warnText` hexagon and text: action needed.
  warn,
}

class MtStatusWord extends StatelessWidget {
  const MtStatusWord(this.label, {this.kind = MtStatusKind.ok, super.key});

  final String label;
  final MtStatusKind kind;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final color = switch (kind) {
      MtStatusKind.ok => c.text,
      MtStatusKind.off => c.textDim,
      MtStatusKind.warn => c.warnText,
    };
    final dot = switch (kind) {
      MtStatusKind.warn => c.warnText,
      _ => c.stateOff,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: ShapeDecoration(
            shape: MtHexagon(
              side: kind == MtStatusKind.off
                  ? BorderSide(color: dot, width: 2)
                  : BorderSide.none,
            ),
            color: kind == MtStatusKind.off ? null : dot,
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: MtFontSize.sm,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.78,
              height: 1.2,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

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
                  header: true,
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

/// Card: fill `inkRaised`, border 1 `line`, radius 14, padding 16, no shadow.
class MtBox extends StatelessWidget {
  const MtBox({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.dashed = false,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// The "Añadir otra cuenta" card: a 2 px border.
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Container(
      width: double.infinity,
      padding: padding,
      // Row hover fills (desktop) reach the card edge and stop at its
      // corners. No clip on a phone: it has no hover, and its cards stay
      // pixel for pixel as they were.
      clipBehavior: context.isDesktop ? Clip.antiAlias : Clip.none,
      decoration: BoxDecoration(
        color: c.inkRaised,
        borderRadius: context.mtShape.radiusXl,
        border: Border.all(color: c.line, width: dashed ? 2 : 1),
      ),
      child: child,
    );
  }
}

/// Hexagon icon 40x44 on Gris 2 (dark: Gris 4); red only for the user's own
/// subscription; [logo] for the Claude mark (Rojo 1 with Rojo 5).
class MtHexIcon extends StatelessWidget {
  const MtHexIcon(
    this.icon, {
    this.red = false,
    this.logo = false,
    this.child,
    super.key,
  });

  final IconData? icon;
  final bool red;
  final bool logo;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = logo
        ? MtPalette.rojo1
        : red
        ? c.accent
        : dark
        ? MtPalette.gris4
        : MtPalette.gris2;
    final fg = logo
        ? MtPalette.rojo5
        : red
        ? c.onAccent
        : c.text;
    return Container(
      width: 40,
      height: 44,
      alignment: Alignment.center,
      decoration: ShapeDecoration(shape: const MtHexagon(), color: bg),
      child: child ?? Icon(icon, size: 20, color: fg),
    );
  }
}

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

/// A titled group of rows: header 13 / 700 uppercase with a count on the
/// right, then an [MtBox] with padding 0 16 holding the rows.
class MtGroup extends StatelessWidget {
  const MtGroup({
    required this.title,
    required this.children,
    this.count,
    this.top = 24,
    super.key,
  });

  final String title;
  final int? count;
  final List<Widget> children;
  final double top;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: top, bottom: 8),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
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
              ),
              if (count != null)
                Text(
                  '$count',
                  style: TextStyle(fontSize: MtFontSize.sm, color: c.textDim),
                ),
            ],
          ),
        ),
        MtBox(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(children: children),
        ),
      ],
    );
  }
}

/// Payment failed and the like: border 2 `warnText` all round (never a left
/// edge only), radius 8, a lead word with an alert icon, body 13, one button.
class MtAlarm extends StatelessWidget {
  const MtAlarm({
    required this.lead,
    required this.body,
    this.action,
    super.key,
  });

  final String lead;
  final Widget body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: c.inkRaised,
        borderRadius: context.mtShape.radiusLg,
        border: Border.all(color: c.warnText, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_rounded, size: 20, color: c.warnText),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  lead,
                  style: TextStyle(
                    fontSize: MtFontSize.base,
                    fontWeight: FontWeight.w700,
                    color: c.warnText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          DefaultTextStyle.merge(
            style: TextStyle(fontSize: MtFontSize.sm, color: c.text),
            child: body,
          ),
          if (action != null) ...[const SizedBox(height: 12), action!],
        ],
      ),
    );
  }
}

/// Neutral note: border 1 `line`, radius 8, 13 dim text with a bold lead.
class MtInfo extends StatelessWidget {
  const MtInfo({required this.text, this.lead, super.key});

  final String? lead;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: c.inkRaised,
        borderRadius: context.mtShape.radiusLg,
        border: Border.all(color: c.line),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            if (lead != null)
              TextSpan(
                text: '$lead ',
                style: TextStyle(fontWeight: FontWeight.w700, color: c.text),
              ),
            TextSpan(text: text),
          ],
        ),
        style: TextStyle(
          fontSize: MtFontSize.sm,
          height: 1.45,
          color: c.textDim,
        ),
      ),
    );
  }
}

/// Hover state and focus ring for one option of a chip row or a segmented
/// control (DESKTOP.md §9: hover = border `stateOff`; focus = 2 px ring).
class _Hoverable extends StatefulWidget {
  const _Hoverable({required this.radius, required this.builder});

  final BorderRadius radius;
  // ignore: avoid_positional_boolean_parameters
  final Widget Function(bool hovered, ValueChanged<bool> onHover) builder;

  @override
  State<_Hoverable> createState() => _HoverableState();
}

class _HoverableState extends State<_Hoverable> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) => MtFocusRing(
    radius: widget.radius,
    child: widget.builder(_hover && context.isDesktop, (h) {
      if (h != _hover) setState(() => _hover = h);
    }),
  );
}

/// Segmented control: container border 1 `line`, radius 5, padding 3, gap 3;
/// options 38 tall (44 with the container), selected fill `accent`.
class MtSegmented<T> extends StatelessWidget {
  const MtSegmented({
    required this.options,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<(T, String, IconData?)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      decoration: BoxDecoration(
        color: c.inkRaised,
        borderRadius: context.mtShape.radius,
        border: Border.all(color: c.line),
      ),
      child: Row(
        children: [
          for (var i = 0; i < options.length; i++) ...[
            if (i > 0) const SizedBox(width: 3),
            Expanded(
              child: _Hoverable(
                radius: context.mtShape.radiusSm,
                builder: (hovered, onHover) {
                  final on = options[i].$1 == selected;
                  final fg = on ? c.onAccent : c.textDim;
                  return Semantics(
                    button: true,
                    selected: on,
                    label: options[i].$2,
                    excludeSemantics: true,
                    // The 38 px fill sits inside a 44 px tap area that
                    // reaches over the container's padding (R2-8).
                    child: InkWell(
                      onTap: () => onSelected(options[i].$1),
                      onHover: onHover,
                      hoverColor: context.isDesktop ? Colors.transparent : null,
                      focusColor: context.isDesktop ? Colors.transparent : null,
                      borderRadius: context.mtShape.radiusSm,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Container(
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: on ? c.accent : null,
                            borderRadius: context.mtShape.radiusSm,
                            border: hovered && !on
                                ? Border.all(color: c.stateOff)
                                : null,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (options[i].$3 != null) ...[
                                Icon(options[i].$3, size: 16, color: fg),
                                const SizedBox(width: 6),
                              ],
                              Flexible(
                                child: Text(
                                  options[i].$2,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: MtFontSize.sm,
                                    fontWeight: on
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: fg,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Filter chips: blocky 36 px (44 tap), radius 5, border 1 `line`; selected =
/// text-colour fill. Never pills; [counts] only on a desktop (Servicios).
class MtChips<T> extends StatelessWidget {
  const MtChips({
    required this.options,
    required this.selected,
    required this.onSelected,
    this.counts,
    super.key,
  });

  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  /// A number after each label ("Google 5").
  final Map<T, int>? counts;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Wrap(
      spacing: 8,
      children: [
        for (final (value, label) in options)
          _Hoverable(
            radius: context.mtShape.radius,
            builder: (hovered, onHover) {
              final on = value == selected;
              final n = counts?[value];
              return Semantics(
                button: true,
                selected: on,
                label: n == null ? label : '$label $n',
                excludeSemantics: true,
                child: InkWell(
                  onTap: () => onSelected(value),
                  onHover: onHover,
                  hoverColor: context.isDesktop ? Colors.transparent : null,
                  focusColor: context.isDesktop ? Colors.transparent : null,
                  child: SizedBox(
                    height: 44,
                    child: Center(
                      widthFactor: 1,
                      // No `alignment` on this box: with one it grows to the
                      // full width the Wrap offers, and the four chips become
                      // four bars (R2-2). The label centres itself instead.
                      child: Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: on ? c.text : c.inkRaised,
                          borderRadius: context.mtShape.radius,
                          border: Border.all(
                            color: on
                                ? c.text
                                : hovered
                                ? c.stateOff
                                : c.line,
                          ),
                        ),
                        child: Center(
                          widthFactor: 1,
                          child: Text.rich(
                            TextSpan(
                              text: label,
                              children: [
                                if (n != null)
                                  TextSpan(
                                    text: '  $n',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: on ? c.ink : c.textDim,
                                    ),
                                  ),
                              ],
                            ),
                            style: TextStyle(
                              fontSize: MtFontSize.sm,
                              fontWeight: on
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: on ? c.ink : c.text,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

/// Amounts in Martian Mono (bundled bold), tabular figures.
TextStyle mtMono(Color color, double size, {FontWeight w = FontWeight.w700}) =>
    TextStyle(
      fontFamily: MtTypography.mono,
      fontSize: size,
      fontWeight: w,
      color: color,
      letterSpacing: -0.02 * size,
      fontFeatures: MtTypography.tabularFigures,
      height: 1.2,
    );

/// Text of a danger card on a desktop (mockups 04 and 06): a 16 / 700 line
/// that names the action, then the 13 px note under it (R5-desktop 5).
class MtDangerText extends StatelessWidget {
  const MtDangerText({required this.title, required this.note, super.key});

  final String title;
  final String note;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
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
        const SizedBox(height: 4),
        Text(
          note,
          style: TextStyle(
            fontSize: MtFontSize.sm,
            height: 1.45,
            color: c.textDim,
          ),
        ),
      ],
    );
  }
}
