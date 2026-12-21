import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// Hexagon icon 40x44 on Gris 2 (dark: Gris 4); red only for the user's own
/// subscription; [logo] for the Claude mark (Rojo 1 with Rojo 5).
class MtHexIcon extends StatelessWidget {
  const MtHexIcon(
    this.icon, {
    this.red = false,
    this.logo = false,
    this.child,
    super.key,
  });

  final IconData? icon;
  final bool red;
  final bool logo;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = logo
        ? MtPalette.rojo1
        : red
        ? c.accent
        : dark
        ? MtPalette.gris4
        : MtPalette.gris2;
    final fg = logo
        ? MtPalette.rojo5
        : red
        ? c.onAccent
        : c.text;
    return Container(
      width: 40,
      height: 44,
      alignment: Alignment.center,
      decoration: ShapeDecoration(shape: const MtHexagon(), color: bg),
      child: child ?? Icon(icon, size: 20, color: fg),
    );
  }
}
