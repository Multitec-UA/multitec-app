import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/features/services/domain/entities/service_status.dart';
import 'package:multitec_app/features/services/presentation/screens/minecraft_screen.dart';

/// The server: status, players, version and the two addresses to copy.
class MinecraftServerCard extends StatelessWidget {
  const MinecraftServerCard({required this.server, super.key});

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
              Text(value, style: mtMono(c.text, 14)),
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
