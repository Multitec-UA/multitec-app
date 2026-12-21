import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_breakpoints.dart';

/// Card: fill `inkRaised`, border 1 `line`, radius 14, padding 16, no shadow.
class MtBox extends StatelessWidget {
  const MtBox({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Container(
      width: double.infinity,
      padding: padding,
      // Row hover fills (desktop) reach the card edge and stop at its
      // corners. No clip on a phone: it has no hover, and its cards stay
      // pixel for pixel as they were.
      clipBehavior: context.isDesktop ? Clip.antiAlias : Clip.none,
      decoration: BoxDecoration(
        color: c.inkRaised,
        borderRadius: context.mtShape.radiusXl,
        border: Border.all(color: c.line),
      ),
      child: child,
    );
  }
}
