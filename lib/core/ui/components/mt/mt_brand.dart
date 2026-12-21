import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// The association's icon, from the brand assets. Its ratio is 400 x 352.
class MtBrandIcon extends StatelessWidget {
  const MtBrandIcon({this.height = 22, super.key});

  static const asset = 'assets/pngs/multitec_icon.png';

  final double height;

  @override
  Widget build(BuildContext context) => Image.asset(
    asset,
    height: height,
    width: height * 400 / 352,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
  );
}

/// The brand of the top bar and the side rail: the icon and the name. The
/// name is text, so it follows the theme and stays sharp at any density.
class MtBrand extends StatelessWidget {
  const MtBrand({this.gap = 12, this.letterSpacing = 3, super.key});

  final double gap;
  final double letterSpacing;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const MtBrandIcon(),
      SizedBox(width: gap),
      Text(
        'MULTITEC',
        style: TextStyle(
          fontSize: MtFontSize.base,
          fontWeight: FontWeight.w700,
          letterSpacing: letterSpacing,
          color: context.mtColors.text,
        ),
      ),
    ],
  );
}
