import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/mt_colors.dart';
import 'package:multitec_app/core/ui/design/tokens/mt_shape.dart';
import 'package:multitec_app/core/ui/design/tokens/mt_spacing.dart';

export 'mt_colors.dart';
export 'mt_hexagon.dart';
export 'mt_motion.dart';
export 'mt_shape.dart';
export 'mt_spacing.dart';
export 'mt_typography.dart';

extension MtTokensContext on BuildContext {
  MtColors get mtColors => Theme.of(this).extension<MtColors>()!;
  MtSpacing get mtSpacing => Theme.of(this).extension<MtSpacing>()!;
  MtShape get mtShape => Theme.of(this).extension<MtShape>()!;
}
