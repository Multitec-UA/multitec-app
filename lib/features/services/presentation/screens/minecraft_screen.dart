import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/actions/external_launcher.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/components/updated_at.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/services/presentation/cubits/minecraft_cubit.dart';
import 'package:multitec_app/features/services/presentation/cubits/minecraft_state.dart';
import 'package:multitec_app/features/services/presentation/widgets/minecraft/minecraft_access_cards.dart';
import 'package:multitec_app/features/services/presentation/widgets/minecraft/minecraft_ip_row.dart';
import 'package:multitec_app/features/services/presentation/widgets/minecraft/minecraft_server_card.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';

/// Mockup 13: can I play. Status, addresses, my access, allowed IPs.
///
/// Reads the app-wide [SubscriptionsCubit] that `App` provides; it has no
/// fallback of its own (see docs/ARCHITECTURE.md, "App-wide cubits").
class MinecraftScreen extends StatelessWidget {
  const MinecraftScreen({this.clock = DateTime.now, this.onJoin, super.key});

  final Clock clock;

  /// "Únete a Multitec" for a visitor (R3-1).
  final VoidCallback? onJoin;

  static const javaAddress = 'mc.multitecua.com:25565';
  static const bedrockAddress = 'mc.multitecua.com:19132';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mtColors;
    final cubit = context.read<MinecraftCubit>();
    // Without the allowlist API the addresses are managed on its own page.
    final canWrite = context.serverAllows(ServerFeature.minecraftAllow);
    // A visitor has no access to manage (R3-1); unknown counts as a member.
    final role = _role(context);
    final visitor = role.member == false;
    return BlocBuilder<MinecraftCubit, MinecraftState>(
      builder: (context, s) {
        final now = clock();
        final server = s.server;
        final List<Widget> kids;
        if (server == null) {
          kids = [
            if (s.isError)
              MtEmptyState(
                title: l10n.errorCardTitle,
                body: l10n.errorCardBody,
                icon: Icons.cloud_off_rounded,
                actionLabel: l10n.retry,
                onAction: cubit.load,
              )
            else
              const MtSkeleton(height: 260, radius: 14),
          ];
        } else {
          final until = server.accessUntil;
          kids = [
            MinecraftServerCard(server: server),
            const SizedBox(height: 12),
            if (role.pending)
              const MtSkeleton(height: 160, radius: 14)
            else if (visitor)
              MinecraftNoteCard(
                title: l10n.mcVisitorTitle,
                body: l10n.mcVisitorBody,
                actionLabel: onJoin == null ? null : l10n.feeActJoin,
                onAction: onJoin,
              )
            else if (until == null)
              // No row in the access list: nothing is ending (R3-1).
              MinecraftNoteCard(
                title: l10n.mcNoAccessTitle,
                body: canWrite ? l10n.mcNoAccessBodyApp : l10n.mcNoAccessBody,
                pill: l10n.minecraftNotAllowed,
              )
            else
              MinecraftAccessCard(
                server: server,
                days: until.daysSince(now),
                now: now,
              ),
            if (!visitor &&
                !role.pending &&
                (until != null || server.myAllowedIps.isNotEmpty)) ...[
              // The section title of every page with the count on its
              // line, and the rows in a card (R4-desktop 10).
              MtSectionTitle(
                l10n.minecraftAllowed,
                top: context.isDesktop ? 20 : 24,
                count: l10n.minecraftCount(
                  server.myAllowedIps.length,
                  server.maxIps,
                ),
              ),
              if (server.myAllowedIps.isNotEmpty)
                MtBox(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      for (var i = 0; i < server.myAllowedIps.length; i++)
                        MinecraftIpRow(
                          ip: server.myAllowedIps[i],
                          onRemove: !canWrite || s.busy
                              ? null
                              : () => cubit.remove(server.myAllowedIps[i].id),
                          removable: canWrite,
                          last: i == server.myAllowedIps.length - 1,
                        ),
                    ],
                  ),
                ),
            ],
            if (!visitor && canWrite && !server.currentIpAllowed) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: c.inkRaised,
                  borderRadius: context.mtShape.radiusLg,
                  border: Border.all(color: c.line),
                ),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${l10n.minecraftIpMissing} ',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: c.accent,
                        ),
                      ),
                      TextSpan(text: l10n.minecraftIpMissingBody),
                    ],
                  ),
                  style: TextStyle(height: 1.45, color: c.text),
                ),
              ),
            ],
            UpdatedAt(lastUpdated: s.lastUpdated, now: now),
          ];
        }
        final full =
            server != null && server.myAllowedIps.length >= server.maxIps;
        return MtScreen(
          title: l10n.minecraftTitle,
          onRefresh: cubit.load,
          bottom: server == null || visitor || role.pending
              ? null
              // Phone: the same stack as before. Desktop: an action row,
              // the note left and the button right (R4-desktop 9).
              : !canWrite
              ? MtBottomButtons(
                  buttons: [
                    FilledButton.icon(
                      onPressed: () => openExternal(context, _minecraftPage),
                      icon: const Icon(Icons.open_in_new_rounded, size: 20),
                      label: Text(l10n.minecraftManageOnWeb),
                    ),
                  ],
                  note: Text(
                    l10n.minecraftManageOnWebHint,
                    textAlign: context.isDesktop ? null : TextAlign.center,
                    // Desktop: the action row's 13 px note style.
                    style: context.isDesktop
                        ? null
                        : TextStyle(
                            fontSize: MtFontSize.base,
                            color: c.textDim,
                          ),
                  ),
                )
              : MtBottomButtons(
                  buttons: [
                    FilledButton(
                      onPressed: s.busy || server.currentIpAllowed || full
                          ? null
                          : cubit.allowMyIp,
                      child: Text(l10n.minecraftAllowMine),
                    ),
                  ],
                  note: Text(
                    full ? l10n.minecraftLimit : l10n.minecraftAllowNote,
                    textAlign: context.isDesktop ? null : TextAlign.center,
                    // Desktop: the action row's 13 px note style.
                    style: context.isDesktop
                        ? null
                        : TextStyle(
                            fontSize: MtFontSize.base,
                            color: c.textDim,
                          ),
                  ),
                ),
          children: kids,
        );
      },
    );
  }
}

/// The caller's role as this screen needs it: `pending` while the profile is
/// still loading. A deep link to /minecraft may arrive before anything loaded
/// the profile, so it asks for it after the first frame.
({bool? member, bool pending}) _role(BuildContext context) {
  final subs = context.read<SubscriptionsCubit>();
  if (subs.state.status.isInitial) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (subs.state.status.isInitial) subs.load();
    });
  }
  final member = context.select<SubscriptionsCubit, bool?>(
    (c) => c.state.profile?.role.isMember,
  );
  final loading = context.select<SubscriptionsCubit, bool>(
    (c) => c.state.status.isInitial || c.state.status.isLoading,
  );
  return (member: member, pending: member == null && loading);
}

final Uri _minecraftPage = Uri.parse('https://minecraft.multitecua.com/');
