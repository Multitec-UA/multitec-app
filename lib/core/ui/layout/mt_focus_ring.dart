import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// Visible keyboard focus (DK1-15, WCAG 2.4.7): a 2 px `accent` outline,
/// 2 px outside the element, with the element's radius plus 2. Shown only
/// when focus came from the keyboard, so a mouse click or a tap leaves no
/// ring behind.
class MtFocusRing extends StatefulWidget {
  const MtFocusRing({required this.child, this.radius, super.key});

  final Widget child;

  /// The element's own corner radius (default: the 5 px button radius).
  final BorderRadius? radius;

  @override
  State<MtFocusRing> createState() => _MtFocusRingState();
}

class _MtFocusRingState extends State<MtFocusRing> {
  bool _focused = false;
  bool _keyboard =
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onMode);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onMode);
    super.dispose();
  }

  void _onMode(FocusHighlightMode mode) {
    final k = mode == FocusHighlightMode.traditional;
    if (k != _keyboard && mounted) setState(() => _keyboard = k);
  }

  @override
  Widget build(BuildContext context) {
    final show = _focused && _keyboard;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (f) {
        if (f != _focused) setState(() => _focused = f);
      },
      child: CustomPaint(
        foregroundPainter: show
            ? _RingPainter(
                color: context.mtColors.accent,
                radius: widget.radius ?? context.mtShape.radius,
                direction: Directionality.of(context),
              )
            : null,
        child: widget.child,
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.color,
    required this.radius,
    required this.direction,
  });

  final Color color;
  final BorderRadius radius;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    // Offset 2, stroke 2: the stroke centre sits 3 px outside the box.
    final rect = (Offset.zero & size).inflate(3);
    final r = radius.resolve(direction);
    Radius grow(Radius x) => Radius.elliptical(x.x + 3, x.y + 3);
    final rrect = RRect.fromRectAndCorners(
      rect,
      topLeft: grow(r.topLeft),
      topRight: grow(r.topRight),
      bottomLeft: grow(r.bottomLeft),
      bottomRight: grow(r.bottomRight),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.color != color || old.radius != radius;
}
