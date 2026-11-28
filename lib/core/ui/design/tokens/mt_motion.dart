import 'package:flutter/widgets.dart';

/// Motion (03-design-language 8): 160 ms, no bounce, no spring.
abstract final class MtMotion {
  static const Duration dur = Duration(milliseconds: 160);
  static const Duration imageZoom = Duration(milliseconds: 600);
  static const Curve ease = Cubic(0.2, 0.6, 0.3, 1);

  /// Zero when the user asked for reduced motion.
  static Duration of(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : dur;
}
