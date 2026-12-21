import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// Dark band shown above stale data. [age] is how old the shown data is.
class MtOfflineBanner extends StatelessWidget {
  const MtOfflineBanner({this.age, this.onRetry, super.key});

  final Duration? age;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final l10n = context.l10n;
    final text = age == null
        ? l10n.offlineBannerNoAge
        : age!.inMinutes < 1
        ? l10n.offlineBannerFresh
        : l10n.offlineBanner(age!.inMinutes);
    return Semantics(
      liveRegion: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.only(left: 16),
        decoration: BoxDecoration(
          color: c.darkBand,
          borderRadius: context.mtShape.radiusLg,
          border: Border.all(color: MtPalette.gris4),
        ),
        child: Row(
          children: [
            const Icon(Icons.wifi_off_rounded, size: 20, color: MtPalette.gris),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: MtFontSize.sm,
                  height: 1.3,
                  color: MtPalette.gris1,
                ),
              ),
            ),
            if (onRetry != null)
              TextButton(
                onPressed: onRetry,
                style: TextButton.styleFrom(
                  foregroundColor: c.darkBandAccent,
                  minimumSize: const Size(44, 44),
                ),
                child: Text(l10n.retry),
              ),
          ],
        ),
      ),
    );
  }
}
