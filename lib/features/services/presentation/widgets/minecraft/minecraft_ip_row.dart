import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/services/domain/entities/service_status.dart';

/// One allowed address of mine, with its remove button.
class MinecraftIpRow extends StatelessWidget {
  const MinecraftIpRow({
    required this.ip,
    required this.onRemove,
    this.removable = true,
    this.last = true,
    super.key,
  });

  final AllowedIp ip;
  final VoidCallback? onRemove;

  /// False when addresses are managed on minecraft.multitecua.com.
  final bool removable;

  /// No hairline under the last row of the card.
  final bool last;

  @override
  Widget build(BuildContext context) {
    return _row(context);
  }

  /// A row of a list card: hexagon 40, title 16 / 700, the masked
  /// address and the date 13, a hairline between rows.
  Widget _row(BuildContext context) {
    final c = context.mtColors;
    final l10n = context.l10n;
    final sub = [
      if (ip.maskedIp.isNotEmpty) ip.maskedIp,
      if (ip.addedAt.year > 2000)
        l10n.minecraftAdded(MtFormat.dayMonth(context, ip.addedAt)),
    ].join(' · ');
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: c.line)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: ShapeDecoration(
              shape: const MtHexagon(),
              color: c.line,
            ),
            child: Icon(Icons.wifi, size: 18, color: c.text),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ip.label,
                  style: TextStyle(
                    fontSize: MtFontSize.base,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
                if (sub.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    sub,
                    style: TextStyle(fontSize: MtFontSize.sm, color: c.textDim),
                  ),
                ],
              ],
            ),
          ),
          if (removable)
            IconButton(
              tooltip: l10n.minecraftRemove,
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              onPressed: onRemove,
              icon: const Icon(Icons.close_rounded, size: 20),
            ),
        ],
      ),
    );
  }
}
