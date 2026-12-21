import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// Text of a danger card on a desktop (mockups 04 and 06): a 16 / 700 line
/// that names the action, then the 13 px note under it (R5-desktop 5).
class MtDangerText extends StatelessWidget {
  const MtDangerText({required this.title, required this.note, super.key});

  final String title;
  final String note;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: MtFontSize.base,
            fontWeight: FontWeight.w700,
            height: 1.3,
            color: c.text,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          note,
          style: TextStyle(
            fontSize: MtFontSize.sm,
            height: 1.45,
            color: c.textDim,
          ),
        ),
      ],
    );
  }
}
