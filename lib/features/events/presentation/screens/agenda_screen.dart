import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/presentation/cubits/agenda_cubit.dart';
import 'package:multitec_app/features/events/presentation/widgets/agenda_desktop.dart';
import 'package:multitec_app/features/events/presentation/widgets/event_actions.dart';
import 'package:multitec_app/features/events/presentation/widgets/event_ui.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/external_launcher.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/updated_at.dart';

/// Mockup 11: what is coming. Filters, event cards, one action each.
class AgendaScreen extends StatefulWidget {
  const AgendaScreen({
    required this.onOpenEvent,
    this.clock = DateTime.now,
    this.selectedId,
    this.onSelect,
    this.onRedirect,
    super.key,
  });

  final void Function(String eventId) onOpenEvent;
  final Clock clock;

  /// Desktop: the event shown in the detail pane (`/agenda?e=<id>`); the
  /// first upcoming one when null.
  final String? selectedId;

  /// Desktop: a row was picked. Null keeps the choice inside the screen.
  final void Function(String eventId)? onSelect;

  /// Desktop: the screen corrects the address (the event in it is hidden by
  /// the filter). The router replaces the history entry instead of pushing
  /// one, so a correction never adds a Back step (R5-functional 1). Null
  /// falls back to [onSelect].
  final void Function(String eventId)? onRedirect;

  @override
  State<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends State<AgendaScreen> {
  String? _picked;

  /// The address named a new event since the last build (a deep link, a
  /// pick, Back or Forward). Then the address wins over the filter.
  bool _addressMoved = true;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<AgendaCubit>();
    if (cubit.state.status.isInitial) cubit.load();
  }

  @override
  void didUpdateWidget(AgendaScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The route keeps this state when only `?e=` changes, so a tap stored in
    // [_picked] used to beat the address after a browser Back: the address
    // moved and the pane did not (R5-functional 1). The address wins.
    if (oldWidget.selectedId != widget.selectedId) {
      _picked = null;
      _addressMoved = true;
    }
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
        if (context.isDesktop) {
          return _desktop(context, state, filters, upcoming, past, now);
        }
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
                  MtSectionTitle(l10n.agendaPastTitle, top: 16),
                  MtBox(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        for (var i = 0; i < past.length; i++)
                          MtListRow(
                            leading: const MtHexIcon(Icons.history),
                            title: past[i].title,
                            subtitle: MtFormat.date(context, past[i].startsAt),
                            last: i == past.length - 1,
                            onTap: () => widget.onOpenEvent(past[i].id),
                          ),
                      ],
                    ),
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

  /// Desktop (DESKTOP.md §7, mockup 03): the list in 5 columns, the detail of
  /// the selected event in 7, which stays in view while the list scrolls.
  /// No 148 px banner as wide as the window (DK1-8); the filter is the v2
  /// chip row in the head (DK1-13).
  Widget _desktop(
    BuildContext context,
    AgendaState state,
    List<(EventCategory?, String)> filters,
    List<MtEvent> upcoming,
    List<MtEvent> past,
    DateTime now,
  ) {
    final l10n = context.l10n;
    final cubit = context.read<AgendaCubit>();
    final chips = MtChips<EventCategory?>(
      options: filters,
      selected: state.filter,
      onSelected: cubit.setFilter,
    );
    // Below 1280 the head is too narrow for the lede and six chips side by
    // side: the chips go under it, so the lede stays on one line and the
    // title sits where it sits on every other tab (R4-desktop 3, 6).
    final roomy = context.isDesktopM;
    final head = MtPageHead(
      title: l10n.navAgenda,
      lede: l10n.agendaLede,
      actions: roomy ? chips : null,
      below: roomy ? null : chips,
    );
    // 5 / 7 from 1280; below it 5 columns are 282 px and titles broke in
    // the middle of words, so the list and the detail share 6 / 6.
    final spans = roomy ? const [5, 7] : const [6, 6];
    final all = [...upcoming, ...past];
    final want = _picked ?? widget.selectedId;
    final selected =
        all.where((e) => e.id == want).firstOrNull ??
        upcoming.firstOrNull ??
        past.firstOrNull;
    void pick(MtEvent e) {
      setState(() => _picked = e.id);
      widget.onSelect?.call(e.id);
    }

    // The event in the address is not in the list. Two cases:
    // - The address just moved to an event the filter hides (Back, Forward,
    //   a link): show every category, so the pane follows the address.
    //   Rewriting the address instead would undo the Back press.
    // - The filter just changed and hides it: the pane shows the first
    //   visible one, so the address must name that one too, or a copied
    //   link opens a different event (R4-functional 3). That correction
    //   replaces the history entry, so it adds no Back step.
    if (want != null && selected != null && selected.id != want) {
      final hidden = state.filter != null && state.byId(want) != null;
      final reset = _addressMoved && _picked == null && hidden;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (reset) {
          cubit.setFilter(null);
        } else {
          setState(() => _picked = selected.id);
          (widget.onRedirect ?? widget.onSelect)?.call(selected.id);
        }
      });
    }
    if (state.hasData) _addressMoved = false;

    Widget group(String title, List<MtEvent> events, {required bool isPast}) =>
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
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
                          color: context.mtColors.text,
                        ),
                      ),
                    ),
                  ),
                  Text(
                    '${events.length}',
                    style: TextStyle(
                      fontSize: MtFontSize.sm,
                      color: context.mtColors.textDim,
                    ),
                  ),
                ],
              ),
            ),
            MtBox(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < events.length; i++)
                    EventRow(
                      event: events[i],
                      past: isPast,
                      last: i == events.length - 1,
                      selected: events[i].id == selected?.id,
                      onTap: () => pick(events[i]),
                    ),
                ],
              ),
            ),
          ],
        );

    final Widget body;
    if (state.isLoading || state.status.isInitial) {
      body = MtGrid(
        spans: spans,
        children: const [
          MtSkeleton(height: 360, radius: 14),
          MtSkeleton(height: 480, radius: 14),
        ],
      );
    } else if (state.isError) {
      body = MtEmptyState(
        title: l10n.errorCardTitle,
        body: l10n.errorCardBody,
        icon: Icons.cloud_off_rounded,
        actionLabel: l10n.retry,
        onAction: cubit.load,
      );
    } else if (all.isEmpty) {
      body = MtEmptyState(
        title: l10n.agendaEmptyTitle,
        body: l10n.agendaEmptyBody,
        icon: Icons.calendar_today_outlined,
      );
    } else {
      body = MtGrid(
        spans: spans,
        sticky: const {1},
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (upcoming.isEmpty)
                MtBox(
                  child: Text(
                    l10n.agendaEmptyBody,
                    style: TextStyle(color: context.mtColors.textDim),
                  ),
                )
              else
                group(l10n.agendaUpcoming, upcoming, isPast: false),
              if (past.isNotEmpty) ...[
                const SizedBox(height: 32),
                group(l10n.agendaPast, past, isPast: true),
              ],
            ],
          ),
          if (selected == null)
            const SizedBox.shrink()
          else
            EventDetailPanel(
              event: selected,
              busy: state.busyId == selected.id,
              onToggle: () => cubit.toggleAttending(selected.id),
              onExternal: (u) => openExternal(context, u),
            ),
        ],
      );
    }
    return MtDesktopPage(
      head: head,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.isStale) ...[
            MtOfflineBanner(
              age: now.difference(state.lastUpdated!),
              onRetry: cubit.load,
            ),
            const SizedBox(height: 24),
          ],
          body,
        ],
      ),
      footer: UpdatedAt(lastUpdated: state.lastUpdated, now: now),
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
