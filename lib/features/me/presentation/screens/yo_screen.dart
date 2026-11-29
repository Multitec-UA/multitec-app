import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/me/presentation/cubits/notification_prefs_cubit.dart';
import 'package:multitec_app/features/me/presentation/widgets/photo_sheet.dart';
import 'package:multitec_app/features/settings/presentation/cubits/locale_cubit.dart';
import 'package:multitec_app/features/settings/presentation/cubits/theme_cubit.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/application_outcome.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_profile.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_subscription.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';

class YoNavigation {
  const YoNavigation({
    required this.fee,
    required this.application,
    required this.notifications,
    required this.help,
    required this.leave,
    required this.signOut,
  });

  factory YoNavigation.none() {
    void nop() {}
    return YoNavigation(
      fee: nop,
      application: nop,
      notifications: nop,
      help: nop,
      leave: nop,
      signOut: nop,
    );
  }

  final VoidCallback fee;
  final VoidCallback application;
  final VoidCallback notifications;
  final VoidCallback help;
  final VoidCallback leave;
  final VoidCallback signOut;
}

/// Yo (v2 mockups 11 and 11b): member card with the Google photo and
/// "Cambiar foto", notices as setting rows with the new switches, appearance
/// and language, the account rows and "Salir de Multitec".
class YoScreen extends StatelessWidget {
  const YoScreen({required this.nav, this.clock = DateTime.now, super.key});

  final YoNavigation nav;
  final Clock clock;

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
    final width = MediaQuery.sizeOf(context).width;
    final rows = <(IconData, String, String?, MtRowTrail, VoidCallback)>[
      (
        Icons.photo_camera,
        l10n.yoChangePhoto,
        l10n.yoChangePhotoSub,
        MtRowTrail.external,
        () => showPhotoSheet(context, profile),
      ),
      if (isMember)
        (
          Icons.receipt_long,
          l10n.yoPayments,
          l10n.yoPaymentsSub,
          MtRowTrail.inApp,
          nav.fee,
        ),
      if (m?.application != null)
        (
          Icons.description,
          l10n.yoApplicationTitle,
          switch (m!.application!) {
            ApplicationOutcome.pending => l10n.yoApplicationPending,
            ApplicationOutcome.approved =>
              m.startedAt == null
                  ? l10n.yoApplicationApproved
                  : l10n.yoApplicationApprovedOn(
                      MtFormat.date(context, m.startedAt!),
                    ),
            ApplicationOutcome.rejected => l10n.yoApplicationRejected,
            ApplicationOutcome.refunded => l10n.yoApplicationRefunded,
          },
          MtRowTrail.inApp,
          nav.application,
        ),
      (
        Icons.help,
        l10n.yoHelpTitle,
        l10n.yoHelpSub,
        MtRowTrail.inApp,
        nav.help,
      ),
      (
        Icons.logout,
        l10n.yoSignOut,
        l10n.yoSignOutSub,
        MtRowTrail.inApp,
        nav.signOut,
      ),
    ];
    return Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: width >= mtRailBreakpoint ? 680 : double.infinity,
        ),
        child: ListView(
          padding: width >= mtRailBreakpoint
              ? const EdgeInsets.fromLTRB(32, 24, 32, 48)
              : const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            if (profile != null && m != null)
              MemberCard(profile: profile, membership: m)
            // `/me` failed: say so where the card goes, instead of nothing.
            else if (subs.isError)
              MtEmptyState(
                title: l10n.errorCardTitle,
                body: l10n.errorCardBody,
                icon: Icons.cloud_off_rounded,
                actionLabel: l10n.retry,
                onAction: context.read<SubscriptionsCubit>().load,
              )
            else if (subs.isLoading || subs.status.isInitial)
              const MtSkeleton(height: 180, radius: 14),
            MtSectionTitle(l10n.yoNotices),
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
            MtSegmented<ThemeMode>(
              options: [
                (ThemeMode.system, l10n.yoThemeSystem, Icons.palette),
                (ThemeMode.light, l10n.yoThemeLight, Icons.light_mode),
                (ThemeMode.dark, l10n.yoThemeDark, Icons.dark_mode),
              ],
              selected: theme,
              onSelected: context.read<ThemeCubit>().setThemeMode,
            ),
            MtSectionTitle(l10n.yoLanguage),
            MtSegmented<String>(
              options: const [('es', 'Español', null), ('en', 'English', null)],
              selected: locale?.languageCode ?? 'es',
              onSelected: (v) =>
                  context.read<LocaleCubit>().setLocale(Locale(v)),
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
              const SizedBox(height: 24),
              MtBtn(
                label: l10n.yoLeave,
                kind: MtBtnKind.danger,
                onPressed: nav.leave,
                expand: true,
              ),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.yoLeaveNote2,
                  style: TextStyle(
                    fontSize: MtFontSize.sm,
                    height: 1.4,
                    color: c.textDim,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The member card (`MtMemberCard`): light Gris 5, dark Rojo 5 with a Rojo 1
/// edge; the Google photo (or the silhouette) with "Cambiar foto", then the
/// member number and date in Martian Mono and the QR on white.
class MemberCard extends StatelessWidget {
  const MemberCard({
    required this.profile,
    required this.membership,
    super.key,
  });

  final MemberProfile profile;
  final MembershipSubscription membership;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isMember = profile.role.isMember;
    final until = membership.paidUntil;
    final dark = Theme.of(context).brightness == Brightness.dark;
    const dim = MtPalette.gris;
    final mono = mtMono(MtPalette.gris1, MtFontSize.base);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark ? MtPalette.rojo5 : MtPalette.gris5,
        borderRadius: context.mtShape.radiusXl,
        border: Border.all(color: dark ? MtPalette.rojo1 : MtPalette.gris4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              MtAvatar(
                url: profile.photoUrl,
                size: MtAvatarSize.large,
                onBand: true,
                semanticLabel: l10n.avatarLabel(profile.displayName),
                onTap: () => showPhotoSheet(context, profile),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: () => showPhotoSheet(context, profile),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (isMember ? l10n.yoMemberKicker : l10n.yoCardVisitor)
                            .toUpperCase(),
                        style: const TextStyle(
                          fontSize: MtFontSize.sm,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.8,
                          color: MtPalette.rojo1,
                        ),
                      ),
                      // A visitor's /me has no name (R3-3): never a blank line.
                      Text(
                        profile.displayName.trim().isEmpty
                            ? l10n.yoCardNoName
                            : profile.displayName,
                        style: const TextStyle(
                          fontSize: MtFontSize.md,
                          fontWeight: FontWeight.w700,
                          color: MtPalette.gris1,
                        ),
                      ),
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 28),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.photo_camera,
                              size: 16,
                              color: MtPalette.rojo1,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              l10n.yoChangePhoto,
                              style: const TextStyle(
                                fontSize: MtFontSize.sm,
                                fontWeight: FontWeight.w700,
                                color: MtPalette.rojo1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(height: 1, color: dark ? MtPalette.rojo4 : MtPalette.gris4),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (profile.memberNumber != null)
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: '${l10n.yoNumberLabel} '),
                            TextSpan(
                              text: profile.memberNumber.toString().padLeft(
                                4,
                                '0',
                              ),
                              style: mono,
                            ),
                          ],
                        ),
                        style: const TextStyle(
                          fontSize: MtFontSize.sm,
                          color: dim,
                        ),
                      ),
                    if (until != null) ...[
                      const SizedBox(height: 8),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: '${l10n.yoCardValidUntil} '),
                            TextSpan(
                              text: MtFormat.date(context, until),
                              style: mono,
                            ),
                          ],
                        ),
                        style: const TextStyle(
                          fontSize: MtFontSize.sm,
                          color: dim,
                        ),
                      ),
                    ],
                    // Only a year that ran out is "Caducada"; a visitor
                    // never had one (R2-functional 4).
                    if (membership.state == MembershipState.expired) ...[
                      const SizedBox(height: 8),
                      Text(
                        l10n.feeStatusExpired.toUpperCase(),
                        style: const TextStyle(
                          fontSize: MtFontSize.sm,
                          fontWeight: FontWeight.w700,
                          color: MtPalette.rojo1,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (isMember)
                MtQrMark(
                  size: 84,
                  data:
                      'https://multitecua.com/socio/verificar?n=${profile.memberNumber ?? 0}',
                ),
            ],
          ),
        ],
      ),
    );
  }
}
