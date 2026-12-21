import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/actions/external_launcher.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/features/events/presentation/cubits/agenda_cubit.dart';
import 'package:multitec_app/features/events/presentation/cubits/agenda_state.dart';
import 'package:multitec_app/features/events/presentation/widgets/agenda_desktop.dart';
import 'package:multitec_app/features/events/presentation/widgets/event_actions.dart';
import 'package:multitec_app/features/events/presentation/widgets/event_ui.dart';

/// One event: photo, when and where, RSVP, add to calendar.
class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({required this.eventId, super.key});

  final String eventId;

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  @override
  void initState() {
    super.initState();
    // A deep link can open this screen before the Agenda was ever shown.
    final cubit = context.read<AgendaCubit>();
    if (cubit.state.status.isInitial) cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mtColors;
    return BlocBuilder<AgendaCubit, AgendaState>(
      builder: (context, state) {
        final e = state.byId(widget.eventId);
        if (e == null) {
          return MtScreen(
            title: l10n.eventDetailTitle,
            children: [
              if (state.isLoading || state.status.isInitial)
                const MtSkeleton(height: 200, radius: 8)
              else
                MtEmptyState(title: l10n.eventNotFound),
            ],
          );
        }
        if (context.isDesktop) {
          // Desktop: the Agenda's detail card in the reading column. The
          // head says the event's name under its category, once; the photo
          // is 16:9, not the phone's 200 px banner (R4-desktop 4).
          return MtScreen(
            title: e.title,
            kicker: categoryLabel(context, e.category),
            children: [
              EventDetailPanel(
                event: e,
                heading: false,
                busy: state.busyId == e.id,
                onToggle: () =>
                    context.read<AgendaCubit>().toggleAttending(e.id),
                onExternal: (u) => openExternal(context, u),
              ),
            ],
          );
        }
        return MtScreen(
          title: l10n.eventDetailTitle,
          bottom: MtBottomButtons(
            buttons: [
              EventRsvpButton(
                event: e,
                busy: state.busyId == e.id,
                onToggle: () =>
                    context.read<AgendaCubit>().toggleAttending(e.id),
                onExternal: (u) => openExternal(context, u),
              ),
              // A date that may move does not go into a calendar.
              if (!e.dateUnconfirmed)
                TextButton.icon(
                  onPressed: () => openExternal(context, googleCalendarUrl(e)),
                  icon: const Icon(Icons.event_available_outlined),
                  label: Text(l10n.eventAddToCalendar),
                ),
            ],
          ),
          children: [
            EventPhoto(event: e, height: 200),
            MtPageTitle(e.title),
            _Fact(icon: Icons.schedule, text: eventWhen(context, e)),
            if (e.location != null)
              _Fact(icon: Icons.place_outlined, text: e.location!),
            // Only when the count is known: sign-up may happen elsewhere.
            if (e.attendeesCount != null)
              _Fact(
                icon: Icons.groups_outlined,
                text: l10n.eventAttendees(e.attendeesCount!),
              ),
            if (e.summary != null) ...[
              const SizedBox(height: 16),
              Text(
                e.summary!,
                style: TextStyle(
                  fontSize: MtFontSize.md,
                  height: 1.45,
                  color: c.text,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 22, color: c.textDim),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: MtFontSize.base, color: c.text),
            ),
          ),
        ],
      ),
    );
  }
}
