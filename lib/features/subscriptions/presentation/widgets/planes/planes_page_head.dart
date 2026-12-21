import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

class PlanesPageHead extends StatelessWidget {
  const PlanesPageHead({required this.title, required this.lede, super.key});

  final String title;
  final String lede;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            headingLevel: 1,
            child: Text(
              title.toUpperCase(),
              style: TextStyle(
                fontSize: MtFontSize.lg,
                fontWeight: FontWeight.w700,
                height: 1.15,
                letterSpacing: 0.5,
                color: c.text,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            lede,
            style: TextStyle(fontSize: MtFontSize.sm, color: c.textDim),
          ),
        ],
      ),
    );
  }
}
