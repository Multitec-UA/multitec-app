import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/announcements/domain/entities/announcement.dart';
import 'package:multitec_app/features/announcements/presentation/cubits/announcements_cubit.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/presentation/cubits/agenda_cubit.dart';
import 'package:multitec_app/features/events/presentation/widgets/event_ui.dart';

/// "Próximo evento" (link Agenda) and "Último aviso" (link Todos), each with
/// its own skeleton while loading and an inline empty row.
class PlanesNextUp extends StatefulWidget {
  const PlanesNextUp({
    required this.clock,
    this.onEvent,
    this.onAnnouncement,
    this.onAgenda,
    this.onNotices,
    this.first = false,
    super.key,
  });

  final Clock clock;
  final void Function(String eventId)? onEvent;
  final void Function(Announcement announcement)? onAnnouncement;
  final VoidCallback? onAgenda;
  final VoidCallback? onNotices;

  /// First section of a desktop column: no space above its first title.
  final bool first;

  @override
  State<PlanesNextUp> createState() => _PlanesNextUpState();
}

class _PlanesNextUpState extends State<PlanesNextUp> {
  @override
  void initState() {
    super.initState();
    // Shared with the Agenda tab: load only when nobody has yet.
    final agenda = context.read<AgendaCubit>();
    if (agenda.state.status.isInitial) agenda.load();
    final notices = context.read<AnnouncementsCubit>();
    if (notices.state.status.isInitial) notices.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Before the first answer: skeleton. A failure with nothing loaded, or
    // no upcoming event with a confirmed date: no section.
    final eventPending = context.select(
      (AgendaCubit c) => !c.state.hasData && !c.state.status.isFailure,
    );
    final e = context.select(
      (AgendaCubit c) => upcomingEvents(
        c.state.events.where((e) => !e.dateUnconfirmed),
        widget.clock(),
      ).firstOrNull,
    );
    // Before the first answer: skeleton. A failure or no notice for
    // members: the empty row.
    final noticePending = context.select(
      (AnnouncementsCubit c) =>
          c.state.items.isEmpty &&
          (c.state.status.isInitial || c.state.status.isLoading),
    );
    final a = context.select(
      (AnnouncementsCubit c) => c.state.latestForMembers,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (eventPending || e != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MtSectionTitle(
                l10n.homeNextEventTitle,
                top: widget.first ? 0 : 32,
                linkLabel: widget.onAgenda == null ? null : l10n.plAgenda,
                onLink: widget.onAgenda,
              ),
              if (e == null)
                const _EventSkeleton()
              else
                _EventCompact(
                  event: e,
                  onTap: () => widget.onEvent?.call(e.id),
                ),
            ],
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MtSectionTitle(
              l10n.homeLatestNoticeTitle,
              linkLabel: widget.onNotices == null ? null : l10n.plAll,
              onLink: widget.onNotices,
            ),
            MtBox(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: noticePending
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: MtSkeleton(height: 36),
                    )
                  : a == null
                  ? MtListRow(
                      title: l10n.plNoNotices,
                      subtitle: l10n.plNoNoticesSub,
                      trail: MtRowTrail.none,
                      last: true,
                    )
                  : MtListRow(
                      leading: const MtHexIcon(Icons.notifications),
                      title: a.title,
                      subtitle: l10n.homeNoticeMeta(
                        MtFormat.dayMonth(context, a.publishedAt),
                      ),
                      last: true,
                      onTap: () => widget.onAnnouncement?.call(a),
                    ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Compact event card: photo left (104 wide), when, title, place, link.
class _EventCompact extends StatelessWidget {
  const _EventCompact({required this.event, required this.onTap});

  final MtEvent event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final e = event;
    final when = eventCompactWhen(context, e);
    return MtFocusRing(
      radius: context.mtShape.radiusXl,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: context.mtShape.radiusXl,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: c.inkRaised,
              borderRadius: context.mtShape.radiusXl,
              border: Border.all(color: c.line),
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 104,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 112),
                      child: ExcludeSemantics(
                        child: Image(
                          image: e.imageUrl != null
                              ? NetworkImage(e.imageUrl.toString())
                                    as ImageProvider
                              : AssetImage(eventPhotoAsset(e.category)),
                          fit: BoxFit.cover,
                          // DK1-16: a grey box of the photo's size until it
                          // loads, never an empty slot.
                          frameBuilder: (_, child, frame, sync) =>
                              frame == null && !sync
                              ? ColoredBox(color: c.sunkenFill)
                              : child,
                          errorBuilder: (_, _, _) => Image.asset(
                            eventPhotoAsset(e.category),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(0, 12, 12, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            when.toUpperCase(),
                            style: TextStyle(
                              fontSize: MtFontSize.sm,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: c.accent,
                            ),
                          ),
                          Text(
                            e.title,
                            style: TextStyle(
                              fontSize: MtFontSize.base,
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                              color: c.text,
                            ),
                          ),
                          if (e.location != null)
                            Text(
                              e.location!,
                              style: TextStyle(
                                fontSize: MtFontSize.sm,
                                color: c.textDim,
                              ),
                            ),
                          const SizedBox(height: 2),
                          Text(
                            context.l10n.plSeeEvent,
                            style: TextStyle(
                              fontSize: MtFontSize.sm,
                              fontWeight: FontWeight.w700,
                              color: c.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EventSkeleton extends StatelessWidget {
  const _EventSkeleton();

  @override
  Widget build(BuildContext context) => const MtBox(
    padding: EdgeInsets.zero,
    child: Row(
      children: [
        SizedBox(width: 104, height: 112, child: MtSkeleton(height: 112)),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MtSkeleton(width: 90, height: 12),
              SizedBox(height: 8),
              MtSkeleton(width: 160, height: 12),
              SizedBox(height: 8),
              MtSkeleton(width: 120, height: 12),
            ],
          ),
        ),
      ],
    ),
  );
}
