import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';

String categoryLabel(BuildContext context, EventCategory c) {
  final l = context.l10n;
  return switch (c) {
    EventCategory.gamejam => l.eventCatGamejam,
    EventCategory.talk => l.eventCatTalk,
    EventCategory.rockets => l.eventCatRockets,
    EventCategory.social => l.eventCatSocial,
    EventCategory.workshop => l.eventCatWorkshop,
  };
}

/// Association photo used when the event has none of its own (from the public
/// multitecua.com site).
String eventPhotoAsset(EventCategory c) => switch (c) {
  EventCategory.workshop => 'assets/images/events/taller.webp',
  EventCategory.talk => 'assets/images/events/charla.webp',
  EventCategory.gamejam => 'assets/images/events/gamejam.webp',
  EventCategory.rockets => 'assets/images/events/cohetes.webp',
  EventCategory.social => 'assets/images/events/social.webp',
};

String _two(int n) => n.toString().padLeft(2, '0');

/// "18:30", the start time; empty for an all-day event.
String eventTime(MtEvent e) =>
    e.allDay ? '' : '${_two(e.startsAt.hour)}:${_two(e.startsAt.minute)}';

/// The time for a card ("18:30"), or for an all-day event that runs over
/// several days its dates ("6 oct – 10 nov"); null for a one-day all-day
/// event, whose date the card already shows.
String? eventCardWhen(BuildContext context, MtEvent e) {
  final l10n = context.l10n;
  // Provisional dates: the month alone, or the day without a time.
  if (e.monthOnly) return '${eventMonths(context, e)} · ${l10n.eventDateTbc}';
  if (e.tentative) {
    final range = e.isMultiDay
        ? l10n.eventDateRange(
            MtFormat.dayMonth(context, e.startsAt),
            MtFormat.dayMonth(context, e.endsAt!),
          )
        : null;
    return [?range, l10n.eventDateTbc].join(' · ');
  }
  if (!e.allDay) return eventTime(e);
  if (!e.isMultiDay) return null;
  return context.l10n.eventDateRange(
    MtFormat.dayMonth(context, e.startsAt),
    MtFormat.dayMonth(context, e.endsAt!),
  );
}

/// The kicker of the compact card in Planes: "JUE 26 NOV · 18:30", and
/// for an event over several days only its range ("26 nov – 3 dic"), never
/// the start day in front of it again (R2-4).
String eventCompactWhen(BuildContext context, MtEvent e) {
  final time = eventCardWhen(context, e);
  if (e.allDay && e.isMultiDay && time != null) return time;
  final day = MtFormat.dayMonth(context, e.startsAt);
  final weekday = MtFormat.weekdayShort(context, e.startsAt);
  return [
    '$weekday $day',
    if (time != null && time.isNotEmpty) time,
  ].join(' · ');
}

/// A month-only event's months: "ene 2027", or "ene 2027 – abr 2027" when
/// the server sends a later end month (R3-functional 2).
String eventMonths(BuildContext context, MtEvent e) {
  final first = MtFormat.monthYear(context, e.startsAt);
  final end = e.endsAt;
  if (end == null ||
      end.year * 12 + end.month <= e.startsAt.year * 12 + e.startsAt.month) {
    return first;
  }
  return context.l10n.eventDateRange(first, MtFormat.monthYear(context, end));
}

/// The full "when" of the detail screen: "6 oct 2026 · 18:30", "6 oct 2026",
/// or "26 nov 2026 – 3 dic 2026".
String eventWhen(BuildContext context, MtEvent e) {
  final tbc = context.l10n.eventDateTbc;
  if (e.monthOnly) return '${eventMonths(context, e)} · $tbc';
  final day = MtFormat.date(context, e.startsAt);
  if (e.tentative) {
    final when = e.isMultiDay
        ? context.l10n.eventDateRange(day, MtFormat.date(context, e.endsAt!))
        : day;
    return '$when · $tbc';
  }
  if (!e.allDay) return '$day · ${eventTime(e)}';
  if (!e.isMultiDay) return day;
  return context.l10n.eventDateRange(day, MtFormat.date(context, e.endsAt!));
}

/// The zone of every event time the API sends: Madrid wall clock, no offset.
const eventTimeZone = 'Europe/Madrid';

/// Google Calendar "add event" address for [e] (opens in the browser).
/// All-day events use dates only, with the end day exclusive. Timed events
/// send the Madrid wall clock with `ctz`, never a UTC instant computed in the
/// device's zone, which put the event an hour late outside Madrid
/// (R3-functional 1).
Uri googleCalendarUrl(MtEvent e) {
  String stamp(DateTime d) {
    // A time that came with an offset is a real instant: send it as UTC.
    final u = d.isUtc ? d : null;
    final w = u ?? d;
    final z = u == null ? '' : 'Z';
    return '${w.year}${_two(w.month)}${_two(w.day)}T${_two(w.hour)}${_two(w.minute)}00$z';
  }

  String day(DateTime d) => '${d.year}${_two(d.month)}${_two(d.day)}';

  final String dates;
  if (e.allDay) {
    final last = e.endsAt ?? e.startsAt;
    final after = DateTime(last.year, last.month, last.day + 1);
    dates = '${day(e.startsAt)}/${day(after)}';
  } else {
    final end = e.endsAt ?? e.startsAt.add(const Duration(hours: 2));
    dates = '${stamp(e.startsAt)}/${stamp(end)}';
  }
  return Uri.https('calendar.google.com', '/calendar/render', {
    'action': 'TEMPLATE',
    'text': e.title,
    'dates': dates,
    if (!e.allDay) 'ctz': eventTimeZone,
    if (e.summary != null) 'details': e.summary,
    if (e.location != null) 'location': e.location,
  });
}

/// Stand-in for the event photo: dark plate with a hexagon watermark. The tag
/// sits on its own plate so it reads on any picture; the title is over a
/// gradient.
class EventPhoto extends StatelessWidget {
  const EventPhoto({required this.event, this.height = 148, super.key});

  final MtEvent event;
  final double height;

  @override
  Widget build(BuildContext context) {
    final tag = categoryLabel(context, event.category);
    return ClipRRect(
      borderRadius: context.mtShape.radiusLg,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [MtPalette.gris4, MtPalette.gris5],
                ),
              ),
            ),
            Positioned(
              right: -24,
              top: -16,
              child: Container(
                width: 170,
                height: 154,
                decoration: ShapeDecoration(
                  shape: const MtHexagon(),
                  color: MtPalette.rojo.withValues(alpha: 0.55),
                ),
              ),
            ),
            Image(
              image: event.imageUrl != null
                  ? NetworkImage(event.imageUrl.toString()) as ImageProvider
                  : AssetImage(eventPhotoAsset(event.category)),
              fit: BoxFit.cover,
              // An event photo that cannot load shows the category photo.
              errorBuilder: (_, _, _) => event.imageUrl == null
                  ? const SizedBox.shrink()
                  : Image.asset(
                      eventPhotoAsset(event.category),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00000000), Color(0xCC1E2121)],
                ),
              ),
            ),
            Positioned(
              left: 12,
              top: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: MtPalette.gris5,
                  borderRadius: context.mtShape.radiusSm,
                ),
                child: Text(
                  tag.toUpperCase(),
                  style: const TextStyle(
                    fontSize: MtFontSize.sm,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.6,
                    color: MtPalette.gris1,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Text(
                event.title.toUpperCase(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: MtFontSize.base,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  height: 1.2,
                  color: MtPalette.blanco,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
