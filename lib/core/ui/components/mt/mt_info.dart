import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// Neutral note: border 1 `line`, radius 8, 13 dim text with a bold lead.
class MtInfo extends StatelessWidget {
  const MtInfo({required this.text, this.lead, super.key});

  final String? lead;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: c.inkRaised,
        borderRadius: context.mtShape.radiusLg,
        border: Border.all(color: c.line),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            if (lead != null)
              TextSpan(
                text: '$lead ',
                style: TextStyle(fontWeight: FontWeight.w700, color: c.text),
              ),
            TextSpan(text: text),
          ],
        ),
        style: TextStyle(
          fontSize: MtFontSize.sm,
          height: 1.45,
          color: c.textDim,
        ),
      ),
    );
  }
}
