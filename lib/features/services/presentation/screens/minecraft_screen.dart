import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/services/domain/entities/service_status.dart';
import 'package:multitec_app/features/services/presentation/cubits/minecraft_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/external_launcher.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/updated_at.dart';

/// Mockup 13: can I play. Status, addresses, my access, allowed IPs.
class MinecraftScreen extends StatelessWidget {
  const MinecraftScreen({this.clock = DateTime.now, super.key});

  final Clock clock;

  static const javaAddress = 'mc.multitecua.com:25565';
  static const bedrockAddress = 'mc.multitecua.com:19132';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mtColors;
    final cubit = context.read<MinecraftCubit>();
    // Without the allowlist API the addresses are managed on its own page.
    final canWrite = serverAllows(ServerFeature.minecraftAllow);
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
          final daysLeft = server.accessUntil?.difference(now).inDays ?? 0;
          kids = [
            _ServerCard(server: server),
            const SizedBox(height: 12),
            _AccessCard(server: server, days: daysLeft, now: now),
            const SizedBox(height: 16),
            MtSectionHeader(
              l10n.minecraftAllowed,
              trailing: Text(
                l10n.minecraftCount(server.myAllowedIps.length, server.maxIps),
                style: TextStyle(color: c.textDim),
              ),
            ),
            for (final ip in server.myAllowedIps) ...[
              _IpRow(
                ip: ip,
                onRemove: !canWrite || s.busy
                    ? null
                    : () => cubit.remove(ip.id),
                removable: canWrite,
              ),
              Divider(height: 1, color: c.line),
            ],
            if (canWrite && !server.currentIpAllowed) ...[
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
          bottom: server == null
              ? null
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: !canWrite
                      ? [
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: () =>
                                  openExternal(context, _minecraftPage),
                              icon: const Icon(
                                Icons.open_in_new_rounded,
                                size: 20,
                              ),
                              label: Text(l10n.minecraftManageOnWeb),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.minecraftManageOnWebHint,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: MtFontSize.base,
                              color: c.textDim,
                            ),
                          ),
                        ]
                      : [
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed:
                                  s.busy || server.currentIpAllowed || full
                                  ? null
                                  : cubit.allowMyIp,
                              child: Text(l10n.minecraftAllowMine),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            full
                                ? l10n.minecraftLimit
                                : l10n.minecraftAllowNote,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: MtFontSize.base,
                              color: c.textDim,
                            ),
                          ),
                        ],
                ),
          children: kids,
        );
      },
    );
  }
}

class _ServerCard extends StatelessWidget {
  const _ServerCard({required this.server});

  final ServiceStatus server;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.inkRaised,
        borderRadius: context.mtShape.radiusXl,
        border: Border.all(color: c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.minecraftKicker.toUpperCase(),
                  style: TextStyle(
                    fontSize: MtFontSize.sm,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                    color: c.accent,
                  ),
                ),
              ),
              MtStatusPill(
                label: server.online ? l10n.statusOnline : l10n.statusOffline,
                tone: server.online ? MtTone.neutral : MtTone.alarm,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${server.playersOnline}',
                style: TextStyle(
                  fontSize: MtFontSize.hero,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  color: c.text,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.minecraftPlayers,
                  style: TextStyle(fontSize: MtFontSize.base, color: c.textDim),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    l10n.minecraftVersion(server.version),
                    style: TextStyle(
                      fontSize: MtFontSize.md,
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                  Text(
                    l10n.minecraftEditions,
                    style: TextStyle(color: c.textDim),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: c.line),
          const _AddressRow(label: 'Java', value: MinecraftScreen.javaAddress),
          Divider(color: c.line),
          const _AddressRow(
            label: 'Bedrock',
            value: MinecraftScreen.bedrockAddress,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.minecraftSwitchNote,
            style: TextStyle(
              fontSize: MtFontSize.base,
              height: 1.4,
              color: c.textDim,
            ),
          ),
        ],
      ),
    );
  }
}

class _AddressRow extends StatelessWidget {
  const _AddressRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: c.textDim)),
              Text(
                value,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: MtFontSize.base,
                  fontWeight: FontWeight.w700,
                  color: c.text,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: l10n.minecraftCopy,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          icon: Icon(Icons.copy_rounded, color: c.accent),
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            await Clipboard.setData(ClipboardData(text: value));
            messenger.showSnackBar(
              SnackBar(content: Text(l10n.minecraftCopied)),
            );
          },
        ),
      ],
    );
  }
}

class _AccessCard extends StatelessWidget {
  const _AccessCard({
    required this.server,
    required this.days,
    required this.now,
  });

  final ServiceStatus server;
  final int days;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final l10n = context.l10n;
    final until = server.accessUntil;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.inkRaised,
        borderRadius: context.mtShape.radiusXl,
        border: Border.all(color: c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.minecraftAccess.toUpperCase(),
                  style: TextStyle(
                    fontSize: MtFontSize.sm,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                    color: c.accent,
                  ),
                ),
              ),
              MtStatusPill(
                label: server.myAllowedIps.isEmpty
                    ? l10n.minecraftNotAllowed
                    : l10n.minecraftAuthorised,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              MtFeeRing(
                value: '$days',
                unit: l10n.minecraftDaysUnit,
                fraction: (days / 365).clamp(0, 1).toDouble(),
                size: 144,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.minecraftAccessLasts(days),
                      style: TextStyle(
                        fontSize: MtFontSize.md,
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                    if (until != null)
                      Text(
                        l10n.minecraftExpires(MtFormat.date(context, until)),
                        style: TextStyle(
                          fontSize: MtFontSize.base,
                          height: 1.4,
                          color: c.textDim,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IpRow extends StatelessWidget {
  const _IpRow({
    required this.ip,
    required this.onRemove,
    this.removable = true,
  });

  final AllowedIp ip;
  final VoidCallback? onRemove;

  /// False when addresses are managed on minecraft.multitecua.com.
  final bool removable;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: ShapeDecoration(
              shape: const MtHexagon(),
              color: c.line,
            ),
            child: Icon(Icons.wifi, size: 22, color: c.text),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ip.label,
                  style: TextStyle(
                    fontSize: MtFontSize.md,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
                if (ip.maskedIp.isNotEmpty)
                  Text(
                    ip.maskedIp,
                    style: TextStyle(fontFamily: 'monospace', color: c.textDim),
                  ),
                // The server copy has no date for an address (year 1970).
                if (ip.addedAt.year > 2000)
                  Text(
                    l10n.minecraftAdded(MtFormat.dayMonth(context, ip.addedAt)),
                    style: TextStyle(fontSize: MtFontSize.sm, color: c.textDim),
                  ),
              ],
            ),
          ),
          if (removable)
            IconButton(
              tooltip: l10n.minecraftRemove,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: onRemove,
              icon: const Icon(Icons.close_rounded),
            ),
        ],
      ),
    );
  }
}

final Uri _minecraftPage = Uri.parse('https://minecraft.multitecua.com/');
