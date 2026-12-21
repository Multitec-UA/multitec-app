import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// Placeholder block that pulses while data loads. Static when the user asked
/// for reduced motion.
class MtSkeleton extends StatefulWidget {
  const MtSkeleton({this.width, this.height = 16, this.radius, super.key});

  final double? width;
  final double height;
  final double? radius;

  @override
  State<MtSkeleton> createState() => _MtSkeletonState();
}

class _MtSkeletonState extends State<MtSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _ctrl.stop();
    } else if (!_ctrl.isAnimating) {
      _ctrl.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final base = c.line;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) => Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: base.withValues(alpha: 0.55 + 0.45 * _ctrl.value),
          borderRadius: BorderRadius.circular(
            widget.radius ?? context.mtShape.r,
          ),
        ),
      ),
    );
  }
}
