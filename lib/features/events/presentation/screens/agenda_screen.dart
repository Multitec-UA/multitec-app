import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/presentation/cubits/agenda_cubit.dart';
import 'package:multitec_app/features/events/presentation/widgets/event_actions.dart';
import 'package:multitec_app/features/events/presentation/widgets/event_ui.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/external_launcher.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/updated_at.dart';

/// Mockup 11: what is coming. Filters, event cards, one action each.
class AgendaScreen extends StatefulWidget {
  const AgendaScreen({
    required this.onOpenEvent,
    this.clock = DateTime.now,
    super.key,
  });

  final void Function(String eventId) onOpenEvent;
  final Clock clock;

  @override
  State<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends State<AgendaScreen> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<AgendaCubit>();
    if (cubit.state.status.isInitial) cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<AgendaCubit>();
    final filters = <(EventCategory?, String)>[
      (null, l10n.eventFilterAll),
      (EventCategory.gamejam, l10n.eventCatGamejam),
      (EventCategory.talk, l10n.eventFilterTalks),
      (EventCategory.workshop, l10n.eventFilterWorkshops),
      (EventCategory.rockets, l10n.eventFilterRockets),
      (EventCategory.social, l10n.eventCatSocial),
    ];
    return BlocBuilder<AgendaCubit, AgendaState>(
      builder: (context, state) {
        final now = widget.clock();
        final upcoming = upcomingEvents(state.visible, now);
        final past = pastEvents(state.visible, now);
        return RefreshIndicator(
          onRefresh: cubit.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              MtPageTitle(l10n.navAgenda),
              MtFilterBar<EventCategory?>(
                options: filters,
                selected: state.filter,
                onSelected: cubit.setFilter,
              ),
              const SizedBox(height: 16),
              if (state.isStale) ...[
                MtOfflineBanner(
                  age: now.difference(state.lastUpdated!),
                  onRetry: cubit.load,
                ),
                const SizedBox(height: 12),
              ],
              if (state.isLoading || state.status.isInitial)
                const Column(
                  children: [
                    MtSkeleton(height: 220, radius: 8),
                    SizedBox(height: 12),
                    MtSkeleton(height: 220, radius: 8),
                  ],
                )
              else if (state.isError)
                MtEmptyState(
                  title: l10n.errorCardTitle,
                  body: l10n.errorCardBody,
                  icon: Icons.cloud_off_rounded,
                  actionLabel: l10n.retry,
                  onAction: cubit.load,
                )
              else ...[
                if (upcoming.isEmpty)
                  MtEmptyState(
                    title: l10n.agendaEmptyTitle,
                    body: l10n.agendaEmptyBody,
                    icon: Icons.calendar_today_outlined,
                  ),
                for (final e in upcoming) ...[
                  EventCard(
                    event: e,
                    busy: state.busyId == e.id,
                    onOpen: () => widget.onOpenEvent(e.id),
                    onToggle: () => cubit.toggleAttending(e.id),
                    onExternal: (u) => openExternal(context, u),
                  ),
                  const SizedBox(height: 16),
                ],
                // Events that are over: muted, at the end, no action.
                if (past.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  MtSectionHeader(l10n.agendaPastTitle),
                  const SizedBox(height: 4),
                  for (final e in past)
                    MtActionTile(
                      title: e.title,
                      subtitle: MtFormat.date(context, e.startsAt),
                      icon: Icons.history,
                      onTap: () => widget.onOpenEvent(e.id),
                    ),
                ],
              ],
              UpdatedAt(lastUpdated: state.lastUpdated, now: now),
            ],
          ),
        );
      },
    );
  }
}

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
