import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/router/app_router.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';

enum PlaceholderTab { agenda, services, me, board }

/// Stand-in for the tabs that come next. The earlier schedule and profile
/// screens stay one tap away so nothing is lost meanwhile.
class TabPlaceholderScreen extends StatelessWidget {
  const TabPlaceholderScreen({required this.tab, super.key});

  final PlaceholderTab tab;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (title, icon) = switch (tab) {
      PlaceholderTab.agenda => (l10n.navAgenda, Icons.calendar_today_outlined),
      PlaceholderTab.services => (l10n.navServices, Icons.grid_view_outlined),
      PlaceholderTab.me => (l10n.navMe, Icons.person_outline),
      PlaceholderTab.board => (l10n.navBoard, Icons.groups_outlined),
    };
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: MtPageTitle(title),
              ),
            ),
            Expanded(
              child: MtEmptyState(
                title: l10n.placeholderTitle,
                body: l10n.placeholderBody,
                icon: icon,
                actionLabel: switch (tab) {
                  PlaceholderTab.agenda => l10n.placeholderOldSchedule,
                  PlaceholderTab.me => l10n.placeholderOldProfile,
                  _ => null,
                },
                onAction: switch (tab) {
                  PlaceholderTab.agenda => () => context.push(
                    AppRoute.schedule.path,
                  ),
                  PlaceholderTab.me => () => context.push(
                    AppRoute.profile.path,
                  ),
                  _ => null,
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
