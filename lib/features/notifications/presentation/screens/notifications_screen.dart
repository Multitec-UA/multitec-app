import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/notifications/domain/entities/app_notification.dart';
import 'package:multitec_app/features/notifications/presentation/cubits/notifications_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/updated_at.dart';

/// Mockup 17: the inbox. One title (the app bar), filters, rows.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({this.clock = DateTime.now, super.key});

  final Clock clock;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<NotificationsCubit>();
    if (cubit.state.status.isInitial) cubit.load();
  }

  /// Calendar days, not 24 h spans: an event notice carries the event's
  /// own start, which is usually in the coming days (R2-3).
  String _when(BuildContext context, DateTime at, DateTime now) {
    final l10n = context.l10n;
    final days = now.daysSince(at);
    if (days == 0) return l10n.whenToday;
    if (days == -1) return l10n.whenTomorrow;
    if (days < 0) {
      return '${MtFormat.weekdayShort(context, at)} '
          '${MtFormat.dayMonth(context, at)}';
    }
    if (days < 7) return l10n.whenDaysAgo(days);
    return MtFormat.dayMonth(context, at);
  }

  IconData _icon(NotificationKind k) => switch (k) {
    NotificationKind.charge => Icons.star_rounded,
    NotificationKind.event => Icons.event,
    NotificationKind.board => Icons.dashboard_outlined,
    NotificationKind.payment => Icons.credit_card,
    NotificationKind.application => Icons.groups_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mtColors;
    final cubit = context.read<NotificationsCubit>();
    return BlocBuilder<NotificationsCubit, NotificationsState>(
      builder: (context, s) {
        final now = widget.clock();
        final desktop = context.isDesktop;
        final filters = [
          (NotificationFilter.all, l10n.noticesAll),
          (NotificationFilter.charges, l10n.noticesCharges),
          (NotificationFilter.events, l10n.noticesEvents),
          (NotificationFilter.board, l10n.navBoard),
        ];
        return MtScreen(
          title: l10n.homeNotifications,
          // A rail page like Planes or Yo: a lede under the title too.
          lede: l10n.noticesLede,
          onRefresh: cubit.load,
          // Desktop: in the page head, at the right edge of the column, as
          // a line button (DK1-17).
          actions: [
            if (desktop)
              MtBtn(
                label: l10n.noticesMarkRead,
                kind: MtBtnKind.line,
                icon: Icons.done_all,
                onPressed: s.unread == 0 ? null : cubit.markAllRead,
              )
            else
              TextButton(
                onPressed: s.unread == 0 ? null : cubit.markAllRead,
                child: Text(l10n.noticesMarkRead),
              ),
          ],
          children: [
            if (desktop)
              // The v2 chips, as in Servicios and Agenda (DK1-13).
              MtChips<NotificationFilter>(
                selected: s.filter,
                onSelected: cubit.setFilter,
                options: filters,
              )
            else ...[
              const SizedBox(height: 8),
              MtFilterBar<NotificationFilter>(
                selected: s.filter,
                onSelected: cubit.setFilter,
                options: filters,
              ),
            ],
            SizedBox(height: desktop ? 16 : 8),
            if (s.status.isInitial ||
                (s.status.isLoading && s.lastUpdated == null))
              const MtSkeleton(height: 200, radius: 8)
            // A failed load is not an empty inbox.
            else if (s.status.isFailure && s.lastUpdated == null)
              MtEmptyState(
                title: l10n.errorCardTitle,
                body: l10n.errorCardBody,
                icon: Icons.cloud_off_rounded,
                actionLabel: l10n.retry,
                onAction: cubit.load,
              )
            else ...[
              if (s.status.isFailure)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: MtOfflineBanner(
                    age: now.difference(s.lastUpdated!),
                    onRetry: cubit.load,
                  ),
                ),
              if (s.visible.isEmpty)
                MtEmptyState(
                  title: l10n.noticesEmpty,
                  icon: Icons.notifications_none,
                )
              else if (desktop)
                // Desktop: the rows in a card at the type of every other
                // desktop list, not 20 px titles on the page (R4-desktop 10).
                MtBox(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      for (var i = 0; i < s.visible.length; i++)
                        _DesktopRow(
                          icon: _icon(s.visible[i].kind),
                          notification: s.visible[i],
                          when: _when(context, s.visible[i].at, now),
                          last: i == s.visible.length - 1,
                        ),
                    ],
                  ),
                )
              else
                for (final n in s.visible) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MtHexDot(
                          color: n.unread ? c.accent : c.line,
                          size: 48,
                          child: Icon(
                            _icon(n.kind),
                            size: 22,
                            color: n.unread ? c.onAccent : c.text,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                n.title,
                                style: TextStyle(
                                  fontSize: MtFontSize.md,
                                  height: 1.3,
                                  fontWeight: n.unread
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: c.text,
                                ),
                              ),
                              Text(
                                n.detail,
                                style: TextStyle(
                                  fontSize: MtFontSize.base,
                                  height: 1.35,
                                  color: c.textDim,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _when(context, n.at, now),
                          style: TextStyle(
                            fontSize: MtFontSize.sm,
                            color: c.textDim,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: c.line),
                ],
            ],
            // 32 under the list on a desktop, as on every page (§5).
            if (desktop) const SizedBox(height: 16),
            UpdatedAt(lastUpdated: s.lastUpdated, now: now),
          ],
        );
      },
    );
  }
}

class _DesktopRow extends StatelessWidget {
  const _DesktopRow({
    required this.icon,
    required this.notification,
    required this.when,
    required this.last,
  });

  final IconData icon;
  final AppNotification notification;
  final String when;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final n = notification;
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: c.line)),
      ),
      child: Row(
        children: [
          MtHexDot(
            color: n.unread ? c.accent : c.line,
            size: 40,
            child: Icon(icon, size: 18, color: n.unread ? c.onAccent : c.text),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  n.title,
                  style: TextStyle(
                    fontSize: MtFontSize.base,
                    height: 1.3,
                    fontWeight: n.unread ? FontWeight.w700 : FontWeight.w500,
                    color: c.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  n.detail,
                  style: TextStyle(
                    fontSize: MtFontSize.sm,
                    height: 1.35,
                    color: c.textDim,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Text(
            when,
            style: TextStyle(fontSize: MtFontSize.sm, color: c.textDim),
          ),
        ],
      ),
    );
  }
}
