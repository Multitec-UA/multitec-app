import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/presentation/widgets/event_actions.dart';
import 'package:multitec_app/features/events/presentation/widgets/event_ui.dart';

/// A phone agenda card: the photo, the date, the details and one action.
class EventCard extends StatelessWidget {
  const EventCard({
    required this.event,
    required this.onOpen,
    required this.onToggle,
    required this.onExternal,
    this.busy = false,
    super.key,
  });

  final MtEvent event;
  final VoidCallback onOpen;
  final VoidCallback onToggle;
  final void Function(Uri) onExternal;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final l10n = context.l10n;
    final meta = [
      ?eventCardWhen(context, event),
      ?event.location,
      if (event.free) l10n.eventFree,
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          button: true,
          label: event.title,
          child: InkWell(
            onTap: onOpen,
            child: EventPhoto(event: event),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            SizedBox(
              width: 44,
              child: Column(
                children: [
                  Text(
                    MtFormat.monthShort(context, event.startsAt).toUpperCase(),
                    style: TextStyle(
                      fontSize: MtFontSize.sm,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: c.accent,
                    ),
                  ),
                  Text(
                    // A month-only date has no day to print.
                    event.monthOnly ? '?' : '${event.startsAt.day}',
                    style: TextStyle(
                      fontSize: MtFontSize.lg,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                      color: c.text,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                meta,
                style: TextStyle(
                  fontSize: MtFontSize.base,
                  height: 1.35,
                  color: c.textDim,
                ),
              ),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 168, minWidth: 120),
              child: EventRsvpButton(
                event: event,
                busy: busy,
                compact: true,
                onToggle: event.attending ? onOpen : onToggle,
                onExternal: onExternal,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
