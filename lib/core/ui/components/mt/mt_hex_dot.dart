import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// A small filled (or outlined) hexagon, used as bullet and badge.
class MtHexDot extends StatelessWidget {
  const MtHexDot({
    required this.color,
    this.size = 12,
    this.outlined = false,
    this.child,
    super.key,
  });

  final Color color;
  final double size;
  final bool outlined;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: outlined ? null : color,
        shape: MtHexagon(
          side: outlined ? BorderSide(color: color, width: 2) : BorderSide.none,
        ),
      ),
      child: child,
    );
  }
}
