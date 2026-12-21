import 'package:flutter/widgets.dart';

/// Motion (03-design-language 8): 160 ms, no bounce, no spring.
abstract final class MtMotion {
  static const Duration dur = Duration(milliseconds: 160);
  static const Duration imageZoom = Duration(milliseconds: 600);
  static const Curve ease = Cubic(0.2, 0.6, 0.3, 1);

  /// Whether the user asked for less motion: "Remove animations" on Android
  /// (disableAnimations) or "Reduce motion" on iOS (reduceMotion).
  static bool reducedOf(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ||
      MediaQuery.reduceMotionOf(context);

  /// Zero when the user asked for reduced motion.
  static Duration of(BuildContext context) =>
      reducedOf(context) ? Duration.zero : dur;
}
