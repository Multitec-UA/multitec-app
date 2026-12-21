import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

class MtSearchField extends StatelessWidget {
  const MtSearchField({
    required this.hint,
    required this.onChanged,
    this.controller,
    super.key,
  });

  final String hint;
  final ValueChanged<String> onChanged;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: TextStyle(fontSize: MtFontSize.base, color: c.text),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: c.textDim),
        prefixIcon: Icon(Icons.search, color: c.textDim),
        constraints: const BoxConstraints(minHeight: 52),
        border: OutlineInputBorder(
          borderRadius: context.mtShape.radiusLg,
          borderSide: BorderSide(color: c.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: context.mtShape.radiusLg,
          borderSide: BorderSide(color: c.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: context.mtShape.radiusLg,
          borderSide: BorderSide(color: c.accent, width: 2),
        ),
      ),
    );
  }
}
