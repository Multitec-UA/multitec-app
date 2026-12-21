import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/features/me/presentation/cubits/notification_prefs_cubit.dart';
import 'package:multitec_app/features/me/presentation/widgets/yo/member_card.dart';
import 'package:multitec_app/features/settings/presentation/cubits/locale_cubit.dart';
import 'package:multitec_app/features/settings/presentation/cubits/theme_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';

/// Desktop (DESKTOP.md §7, mockup 04): the member card in its own column,
/// sticky; the settings on the right as rows with the control at the
/// right and its own width (DK1-14). One scroll area the full width right
/// of the rail, so the wheel works anywhere (DK1-6). 1024 to 1279: one
/// reading column, the card on top.
class YoDesktop extends StatelessWidget {
  const YoDesktop({required this.rows, required this.onLeave, super.key});

  /// The account rows: icon, title, subtitle, trail and tap.
  final List<(IconData, String, String?, MtRowTrail, VoidCallback)> rows;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mtColors;
    final subs = context.watch<SubscriptionsCubit>().state;
    final prefs = context.watch<NotificationPrefsCubit>();
    final theme = context.watch<ThemeCubit>().state;
    final locale = context.watch<LocaleCubit>().state;
    final profile = subs.profile;
    final m = subs.membership;
    final isMember = profile?.role.isMember ?? false;
    final Widget card;
    if (profile != null && m != null) {
      card = MemberCard(profile: profile, membership: m);
    } else if (subs.isError) {
      card = MtEmptyState(
        title: l10n.errorCardTitle,
        body: l10n.errorCardBody,
        icon: Icons.cloud_off_rounded,
        actionLabel: l10n.retry,
        onAction: context.read<SubscriptionsCubit>().load,
      );
    } else {
      card = const MtSkeleton(height: 180, radius: 14);
    }
    Widget setting(String title, String sub, double width, Widget control) =>
        Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: MtFontSize.base,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                        color: c.text,
                      ),
                    ),
                    Text(
                      sub,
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
              SizedBox(width: width, child: control),
            ],
          ),
        );
    final settings = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MtSectionTitle(l10n.yoNotices, top: 0),
        MtBox(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              MtSettingRow(
                title: l10n.yoNotifyCharges,
                description: l10n.yoNotifyChargesSub,
                value: prefs.state.charges,
                onChanged: (v) => prefs.set(charges: v),
              ),
              MtSettingRow(
                title: l10n.yoNotifyEvents,
                description: l10n.yoNotifyEventsSub,
                value: prefs.state.events,
                onChanged: (v) => prefs.set(events: v),
              ),
              MtSettingRow(
                title: l10n.yoNotifyClaude,
                description: l10n.yoNotifyClaudeSub,
                value: prefs.state.claude,
                onChanged: (v) => prefs.set(claude: v),
                last: true,
              ),
            ],
          ),
        ),
        MtSectionTitle(l10n.yoAppearance),
        MtBox(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              setting(
                l10n.yoTheme,
                l10n.yoThemeSub,
                360,
                MtSegmented<ThemeMode>(
                  options: [
                    (ThemeMode.system, l10n.yoThemeSystem, Icons.palette),
                    (ThemeMode.light, l10n.yoThemeLight, Icons.light_mode),
                    (ThemeMode.dark, l10n.yoThemeDark, Icons.dark_mode),
                  ],
                  selected: theme,
                  onSelected: context.read<ThemeCubit>().setThemeMode,
                ),
              ),
              Divider(height: 1, color: c.line),
              setting(
                l10n.yoLanguage,
                l10n.yoLanguageSub,
                240,
                MtSegmented<String>(
                  options: const [
                    ('es', 'Español', null),
                    ('en', 'English', null),
                  ],
                  selected: locale?.languageCode ?? 'es',
                  onSelected: (v) =>
                      context.read<LocaleCubit>().setLocale(Locale(v)),
                ),
              ),
            ],
          ),
        ),
        MtSectionTitle(l10n.yoAccountSection),
        MtBox(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++)
                MtListRow(
                  leading: MtHexIcon(rows[i].$1),
                  title: rows[i].$2,
                  subtitle: rows[i].$3,
                  trail: rows[i].$4,
                  onTap: rows[i].$5,
                  last: i == rows.length - 1,
                ),
            ],
          ),
        ),
        if (isMember) ...[
          // A section title like every other block, as in mockup 04 and
          // as Mi cuota's "Cancelar cuota" (R6-desktop 2).
          MtSectionTitle(l10n.yoLeave),
          // 16 like every other card, and a bold line above the note, as
          // in mockup 04 (R5-desktop 5).
          MtBox(
            child: Row(
              children: [
                Expanded(
                  child: MtDangerText(
                    title: l10n.yoLeaveCardTitle,
                    note: l10n.yoLeaveNote2,
                  ),
                ),
                const SizedBox(width: 24),
                MtBtn(
                  label: l10n.yoLeave,
                  kind: MtBtnKind.danger,
                  onPressed: onLeave,
                ),
              ],
            ),
          ),
        ],
      ],
    );
    final head = MtPageHead(title: l10n.navMe, lede: l10n.yoLede);
    if (!context.isDesktopM) {
      return MtDesktopPage(
        width: MtPageWidth.reading,
        head: head,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [card, const SizedBox(height: 32), settings],
        ),
      );
    }
    return MtDesktopPage(
      head: head,
      body: MtGrid(
        spans: context.isDesktopWide ? const [4, 8] : const [5, 7],
        sticky: const {0},
        children: [card, settings],
      ),
    );
  }
}
