import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/presentation/widgets/event_actions.dart';
import 'package:multitec_app/features/events/presentation/widgets/event_ui.dart';

/// One event in the desktop Agenda list (DESKTOP.md §7, mockup 03): a date
/// box 48, the title 16 / 700, "when · place" 13, the category tag right;
/// min height 72; the selected row has a 2 px `accent` ring.
class EventRow extends StatefulWidget {
  const EventRow({
    required this.event,
    required this.selected,
    required this.onTap,
    this.past = false,
    this.last = false,
    super.key,
  });

  final MtEvent event;
  final bool selected;
  final VoidCallback onTap;

  /// Over already: muted date.
  final bool past;
  final bool last;

  @override
  State<EventRow> createState() => _EventRowState();
}

class _EventRowState extends State<EventRow> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final e = widget.event;
    final when = eventCompactWhen(context, e);
    final meta = [when, ?e.location].join(' · ');
    final dateColor = widget.past ? c.textDim : c.accent;
    final radius = context.mtShape.radiusLg;
    return MtFocusRing(
      radius: radius,
      child: Semantics(
        button: true,
        selected: widget.selected,
        label: '${e.title}, $meta',
        excludeSemantics: true,
        child: InkWell(
          onTap: widget.onTap,
          onHover: (h) => setState(() => _hover = h),
          hoverColor: Colors.transparent,
          focusColor: Colors.transparent,
          borderRadius: radius,
          // Every row keeps the same 1 px bottom rule (the last one keeps
          // its transparent slot), and the selected ring is painted over the
          // row, outside layout: selecting a row moved its text 2 px and the
          // rows below 3 px (R5-desktop 4).
          child: Container(
            constraints: const BoxConstraints(minHeight: 72),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: _hover && !widget.selected ? mtHoverFill(context) : null,
              border: Border(
                bottom: BorderSide(
                  color: widget.last || widget.selected
                      ? Colors.transparent
                      : c.line,
                ),
              ),
            ),
            foregroundDecoration: widget.selected
                ? BoxDecoration(
                    borderRadius: radius,
                    border: Border.all(color: c.accent, width: 2),
                  )
                : null,
            child: Row(
              children: [
                SizedBox(
                  width: 48,
                  child: Column(
                    children: [
                      Text(
                        e.monthOnly ? '?' : '${e.startsAt.day}',
                        style: TextStyle(
                          fontSize: MtFontSize.md,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                          color: widget.past ? c.textDim : c.text,
                        ),
                      ),
                      Text(
                        MtFormat.monthShort(context, e.startsAt).toUpperCase(),
                        style: TextStyle(
                          fontSize: MtFontSize.sm,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                          color: dateColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: MtFontSize.base,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                          color: widget.past ? c.textDim : c.text,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        meta,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: MtFontSize.sm,
                          height: 1.35,
                          color: c.textDim,
                        ),
                      ),
                    ],
                  ),
                ),
                // Below 1280 the tag took a third of the row and pushed the
                // title into mid-word breaks; the detail pane names the
                // category anyway (R4-desktop 3).
                if (context.isDesktopM) ...[
                  const SizedBox(width: 12),
                  _Tag(categoryLabel(context, e.category)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: context.mtShape.radiusSm,
        border: Border.all(color: c.line),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: MtFontSize.sm,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.04,
          color: c.textDim,
        ),
      ),
    );
  }
}

/// The detail pane of the desktop Agenda: photo 16:9 (max 360 tall), kicker
/// category, title 26, the facts 2 x 2 between hairlines, the description
/// (max 640 wide) and the actions at their own width.
class EventDetailPanel extends StatelessWidget {
  const EventDetailPanel({
    required this.event,
    required this.onToggle,
    required this.onExternal,
    this.busy = false,
    this.heading = true,
    super.key,
  });

  final MtEvent event;
  final VoidCallback onToggle;
  final void Function(Uri url) onExternal;
  final bool busy;

  /// Kicker and title inside the card. Off on the event page, whose head
  /// already says them (R4-desktop 4).
  final bool heading;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final l10n = context.l10n;
    final e = event;
    final facts = <(String, String)>[
      (l10n.eventWhen, eventWhen(context, e)),
      if (e.location != null) (l10n.eventWhere, e.location!),
      if (e.free) (l10n.eventPrice, l10n.eventFree),
      if (e.attendeesCount != null)
        (l10n.eventAttending, l10n.eventAttendees(e.attendeesCount!)),
    ];
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.inkRaised,
        borderRadius: context.mtShape.radiusXl,
        border: Border.all(color: c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 360),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: ExcludeSemantics(child: _Photo(event: e)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (heading) ...[
                  Text(
                    categoryLabel(context, e.category).toUpperCase(),
                    style: TextStyle(
                      fontSize: MtFontSize.sm,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.82,
                      color: c.accent,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Semantics(
                    headingLevel: 2,
                    child: Text(
                      e.title.toUpperCase(),
                      style: TextStyle(
                        fontSize: MtFontSize.lg,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        letterSpacing: 0.52,
                        color: c.text,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                // With no heading above them, a top rule under the photo
                // separates nothing (R5-desktop 3): only the bottom one.
                Container(
                  padding: EdgeInsets.only(top: heading ? 16 : 0, bottom: 16),
                  decoration: BoxDecoration(
                    border: heading
                        ? Border.symmetric(
                            horizontal: BorderSide(color: c.line),
                          )
                        : Border(bottom: BorderSide(color: c.line)),
                  ),
                  child: Wrap(
                    runSpacing: 16,
                    children: [
                      for (final (k, v) in facts)
                        FractionallySizedBox(
                          widthFactor: 0.5,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  k.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: MtFontSize.sm,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.04,
                                    color: c.textDim,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  v,
                                  style: TextStyle(
                                    fontSize: MtFontSize.base,
                                    fontWeight: FontWeight.w700,
                                    color: c.text,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (e.summary != null) ...[
                  const SizedBox(height: 16),
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: MtLayout.paragraph,
                    ),
                    child: Text(
                      e.summary!,
                      style: TextStyle(
                        fontSize: MtFontSize.base,
                        height: 1.55,
                        color: c.text,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: MtLayout.buttonMax,
                      ),
                      child: EventRsvpButton(
                        event: e,
                        busy: busy,
                        onToggle: onToggle,
                        onExternal: onExternal,
                      ),
                    ),
                    // A date that may move does not go into a calendar.
                    if (!e.dateUnconfirmed)
                      MtBtn(
                        label: l10n.eventAddToCalendar,
                        kind: MtBtnKind.line,
                        icon: Icons.event_available_outlined,
                        trailingIcon: Icons.open_in_new,
                        onPressed: () => onExternal(googleCalendarUrl(e)),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The event photo, cover; a grey box of the same size while it loads
/// (DK1-16) and the category photo when it fails.
class _Photo extends StatelessWidget {
  const _Photo({required this.event});
  final MtEvent event;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final asset = eventPhotoAsset(event.category);
    return Image(
      image: event.imageUrl != null
          ? NetworkImage(event.imageUrl.toString()) as ImageProvider
          : AssetImage(asset),
      fit: BoxFit.cover,
      frameBuilder: (_, child, frame, sync) =>
          frame == null && !sync ? ColoredBox(color: c.sunkenFill) : child,
      errorBuilder: (_, _, _) => Image.asset(
        asset,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => ColoredBox(color: c.sunkenFill),
      ),
    );
  }
}
