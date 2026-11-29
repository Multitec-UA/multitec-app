import 'package:flutter/material.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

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
    super.key,
  });

  final String title;
  final String? linkLabel;
  final VoidCallback? onLink;
  final double top;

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
          if (linkLabel != null)
            InkWell(
              onTap: onLink,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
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
class MtListRow extends StatelessWidget {
  const MtListRow({
    required this.title,
    this.subtitle,
    this.leading,
    this.status,
    this.trail = MtRowTrail.inApp,
    this.onTap,
    this.last = false,
    this.subtitleLive = false,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;

  /// A status word before the trailing icon.
  final Widget? status;
  final MtRowTrail trail;
  final VoidCallback? onTap;
  final bool last;

  /// A small hexagon before the subtitle ("En línea, 0 jugadores").
  final bool subtitleLive;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Semantics(
      button: onTap != null,
      link: trail == MtRowTrail.external,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            border: last ? null : Border(bottom: BorderSide(color: c.line)),
          ),
          child: Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 12)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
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
                            child: Text(
                              subtitle!,
                              style: TextStyle(
                                fontSize: MtFontSize.sm,
                                height: 1.35,
                                color: c.textDim,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              if (status != null) ...[const SizedBox(width: 8), status!],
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
    );
  }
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
              child: Semantics(
                button: true,
                selected: options[i].$1 == selected,
                label: options[i].$2,
                excludeSemantics: true,
                // The 38 px fill sits inside a 44 px tap area that reaches
                // over the container's padding (R2-8).
                child: InkWell(
                  onTap: () => onSelected(options[i].$1),
                  borderRadius: context.mtShape.radiusSm,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Container(
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: options[i].$1 == selected ? c.accent : null,
                        borderRadius: context.mtShape.radiusSm,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (options[i].$3 != null) ...[
                            Icon(
                              options[i].$3,
                              size: 16,
                              color: options[i].$1 == selected
                                  ? c.onAccent
                                  : c.textDim,
                            ),
                            const SizedBox(width: 6),
                          ],
                          Flexible(
                            child: Text(
                              options[i].$2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: MtFontSize.sm,
                                fontWeight: options[i].$1 == selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: options[i].$1 == selected
                                    ? c.onAccent
                                    : c.textDim,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Filter chips: blocky 36 px (44 tap), radius 5, border 1 `line`; selected =
/// text-colour fill. Never pills, no counts on the phone.
class MtChips<T> extends StatelessWidget {
  const MtChips({
    required this.options,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Wrap(
      spacing: 8,
      children: [
        for (final (value, label) in options)
          Semantics(
            button: true,
            selected: value == selected,
            label: label,
            excludeSemantics: true,
            child: InkWell(
              onTap: () => onSelected(value),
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
                      color: value == selected ? c.text : c.inkRaised,
                      borderRadius: context.mtShape.radius,
                      border: Border.all(
                        color: value == selected ? c.text : c.line,
                      ),
                    ),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: MtFontSize.sm,
                          fontWeight: value == selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: value == selected ? c.ink : c.text,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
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
