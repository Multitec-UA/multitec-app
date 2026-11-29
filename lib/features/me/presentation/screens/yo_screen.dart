import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/me/presentation/cubits/notification_prefs_cubit.dart';
import 'package:multitec_app/features/notifications/presentation/cubits/notifications_cubit.dart';
import 'package:multitec_app/features/settings/presentation/cubits/locale_cubit.dart';
import 'package:multitec_app/features/settings/presentation/cubits/theme_cubit.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/application_outcome.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_profile.dart';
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

/// Mockup 14: who am I in Multitec. Member card, my things, settings, leave.
class YoScreen extends StatelessWidget {
  const YoScreen({required this.nav, this.clock = DateTime.now, super.key});

  final YoNavigation nav;
  final Clock clock;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mtColors;
    final subs = context.watch<SubscriptionsCubit>().state;
    final unread = context.watch<NotificationsCubit>().state.unread;
    final prefs = context.watch<NotificationPrefsCubit>();
    final theme = context.watch<ThemeCubit>().state;
    final locale = context.watch<LocaleCubit>().state;
    final profile = subs.profile;
    final m = subs.membership;
    final isMember = profile?.role.isMember ?? false;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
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
        const SizedBox(height: 8),
        if (isMember)
          MtActionTile(
            icon: Icons.credit_card,
            title: l10n.yoFee,
            subtitle: m?.paidUntil == null
                ? null
                : l10n.yoFeeSub(MtFormat.date(context, m!.paidUntil!)),
            onTap: nav.fee,
          ),
        if (m?.application != null)
          MtActionTile(
            icon: Icons.groups_outlined,
            title: l10n.applicationTitle,
            subtitle: switch (m!.application!) {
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
            onTap: nav.application,
          ),
        MtActionTile(
          icon: Icons.notifications,
          title: l10n.yoNotices,
          subtitle: unread == 0
              ? l10n.yoNoticesNone
              : l10n.yoNoticesUnread(unread),
          onTap: nav.notifications,
        ),
        const SizedBox(height: 16),
        MtSectionHeader(l10n.yoSettings),
        _SettingRow(
          label: l10n.yoTheme,
          child: MtSegmented<ThemeMode>(
            options: [
              (ThemeMode.light, l10n.yoThemeLight),
              (ThemeMode.system, l10n.yoThemeSystem),
              (ThemeMode.dark, l10n.yoThemeDark),
            ],
            selected: theme,
            onSelected: context.read<ThemeCubit>().setThemeMode,
          ),
        ),
        Divider(height: 1, color: c.line),
        _SettingRow(
          label: l10n.languageTitle,
          child: MtSegmented<String>(
            options: const [('es', 'Español'), ('en', 'English')],
            selected: locale?.languageCode ?? 'es',
            onSelected: (v) => context.read<LocaleCubit>().setLocale(Locale(v)),
          ),
        ),
        Divider(height: 1, color: c.line),
        _ToggleRow(
          label: l10n.yoNotifyCharges,
          value: prefs.state.charges,
          onChanged: (v) => prefs.set(charges: v),
        ),
        Divider(height: 1, color: c.line),
        _ToggleRow(
          label: l10n.yoNotifyEvents,
          value: prefs.state.events,
          onChanged: (v) => prefs.set(events: v),
        ),
        Divider(height: 1, color: c.line),
        _ToggleRow(
          label: l10n.yoNotifyClaude,
          value: prefs.state.claude,
          onChanged: (v) => prefs.set(claude: v),
        ),
        const SizedBox(height: 16),
        MtActionTile(
          icon: Icons.info_outline,
          title: l10n.yoHelp,
          onTap: nav.help,
        ),
        MtActionTile(
          icon: Icons.logout,
          title: l10n.signOut,
          onTap: nav.signOut,
        ),
        if (isMember) ...[
          const SizedBox(height: 16),
          OutlinedButton(onPressed: nav.leave, child: Text(l10n.yoLeave)),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.yoLeaveNote,
              style: TextStyle(
                fontSize: MtFontSize.base,
                height: 1.4,
                color: c.textDim,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: MtFontSize.md,
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: MtFontSize.md,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
        ),
        MtToggle(value: value, onChanged: onChanged, label: label),
      ],
    );
  }
}

/// Dark member card with a decorative red hexagon and the QR mark.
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
    final ok = membership.state.grantsAccess;
    const dim = MtPalette.gris;
    final dark = Theme.of(context).brightness == Brightness.dark;
    // In dark mode the card is the page's colour: the 1 px line the other
    // cards have gives it an edge.
    return Container(
      foregroundDecoration: dark
          ? BoxDecoration(
              borderRadius: context.mtShape.radiusXl,
              border: Border.all(color: context.mtColors.line),
            )
          : null,
      child: ClipRRect(
        borderRadius: context.mtShape.radiusXl,
        child: Container(
          color: MtPalette.gris5,
          constraints: const BoxConstraints(minHeight: 232),
          padding: const EdgeInsets.all(20),
          child: Stack(
            children: [
              Positioned(
                right: -60,
                top: -40,
                child: Container(
                  width: 190,
                  height: 170,
                  decoration: ShapeDecoration(
                    shape: const MtHexagon(),
                    color: MtPalette.rojo.withValues(alpha: 0.85),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // The kicker and the name keep clear of the hexagon, even on
                  // a 360 px phone.
                  Padding(
                    padding: const EdgeInsets.only(right: _hexClearance),
                    child: Text(
                      (isMember ? l10n.yoCardMember : l10n.yoCardVisitor)
                          .toUpperCase(),
                      style: const TextStyle(
                        fontSize: MtFontSize.sm,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2.4,
                        color: MtPalette.rojo1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.only(right: _hexClearance),
                    child: Text(
                      profile.firstName.toUpperCase(),
                      style: const TextStyle(
                        fontSize: MtFontSize.xl,
                        fontWeight: FontWeight.w700,
                        color: MtPalette.gris1,
                      ),
                    ),
                  ),
                  if (profile.memberNumber != null)
                    Text(
                      l10n.yoCardNumber(
                        profile.memberNumber.toString().padLeft(4, '0'),
                      ),
                      style: const TextStyle(color: dim),
                    ),
                  const SizedBox(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (until != null) ...[
                              Text(
                                l10n.yoCardValidUntil,
                                style: const TextStyle(color: dim),
                              ),
                              Text(
                                MtFormat.date(context, until),
                                style: const TextStyle(
                                  fontSize: MtFontSize.md,
                                  fontWeight: FontWeight.w700,
                                  color: MtPalette.gris1,
                                ),
                              ),
                              const SizedBox(height: 12),
                              MtStatusPill(
                                label: ok
                                    ? l10n.yoCardPaid
                                    : l10n.feeStatusExpired,
                                tone: ok ? MtTone.neutral : MtTone.alarm,
                                textColor: ok
                                    ? MtPalette.gris1
                                    : MtPalette.rojo1,
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (isMember)
                        MtQrMark(
                          data:
                              'https://multitecua.com/socio/verificar?n=${profile.memberNumber ?? 0}',
                        ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Room the hexagon takes on the right of the card's top lines.
  static const double _hexClearance = 112;
}
