import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/services/domain/entities/service_status.dart';

/// One sentence in place of the access ring, when there is no access to count.
class MinecraftNoteCard extends StatelessWidget {
  const MinecraftNoteCard({
    required this.title,
    required this.body,
    this.pill,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String title;
  final String body;
  final String? pill;
  final String? actionLabel;
  final VoidCallback? onAction;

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
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
              if (pill != null) MtStatusPill(label: pill!),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: MtFontSize.md,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: TextStyle(
              fontSize: MtFontSize.base,
              height: 1.4,
              color: c.textDim,
            ),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: 16),
            MtBtn(label: actionLabel!, expand: true, onPressed: onAction),
          ],
        ],
      ),
    );
  }
}

/// My access: the days left on a ring and the date it ends.
class MinecraftAccessCard extends StatelessWidget {
  const MinecraftAccessCard({
    required this.server,
    required this.days,
    required this.now,
    super.key,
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
