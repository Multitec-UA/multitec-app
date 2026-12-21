import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// "Actualizado hace N min", always visible on data screens.
class UpdatedAt extends StatelessWidget {
  const UpdatedAt({required this.lastUpdated, required this.now, super.key});

  final DateTime? lastUpdated;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final at = lastUpdated;
    if (at == null) return const SizedBox.shrink();
    final minutes = now.difference(at).inMinutes;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Text(
          minutes <= 0 ? l10n.updatedNow : l10n.subUpdatedAgo(minutes),
          style: TextStyle(
            fontSize: MtFontSize.sm,
            color: context.mtColors.textDim,
          ),
        ),
      ),
    );
  }
}
