import 'package:flutter/material.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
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

/// Google Calendar "add event" address for [e] (opens in the browser).
Uri googleCalendarUrl(MtEvent e) {
  String stamp(DateTime d) {
    final u = d.toUtc();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${u.year}${two(u.month)}${two(u.day)}T${two(u.hour)}${two(u.minute)}00Z';
  }

  final end = e.endsAt ?? e.startsAt.add(const Duration(hours: 2));
  return Uri.https('calendar.google.com', '/calendar/render', {
    'action': 'TEMPLATE',
    'text': e.title,
    'dates': '${stamp(e.startsAt)}/${stamp(end)}',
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
            if (event.imageUrl != null)
              Image.network(
                event.imageUrl.toString(),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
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
