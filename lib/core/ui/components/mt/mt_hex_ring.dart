import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// Hexagon progress ring: the fee is a validity period that empties.
///
/// [fraction] is the share still left (0 to 1). [dashed] draws a dashed track
/// with no progress, for pending and visitor states.
class MtFeeRing extends StatelessWidget {
  const MtFeeRing({
    required this.value,
    required this.unit,
    this.fraction = 0,
    this.dashed = false,
    this.size = 112,
    super.key,
  });

  final String value;
  final String unit;
  final double fraction;
  final bool dashed;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final width = size;
    final height = size * 0.9;
    return Semantics(
      label: '$value $unit',
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: _RingPainter(
            fraction: fraction.clamp(0, 1).toDouble(),
            dashed: dashed,
            track: dashed ? c.stateOff : c.line,
            progress: c.accent,
          ),
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: size * 0.2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      value,
                      style: TextStyle(
                        fontSize: size * 0.3,
                        height: 1.05,
                        fontWeight: FontWeight.w700,
                        color: c.text,
                        fontFeatures: MtTypography.tabularFigures,
                      ),
                    ),
                  ),
                  Text(
                    unit.toUpperCase(),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: TextStyle(
                      fontSize: math.max(11, size * 0.105),
                      height: 1.15,
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w500,
                      color: c.textDim,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Path _hexFromTopLeft(Rect r) {
  const pts = [
    Offset(0.25, 0.067),
    Offset(0.75, 0.067),
    Offset(1, 0.5),
    Offset(0.75, 0.933),
    Offset(0.25, 0.933),
    Offset(0, 0.5),
  ];
  final path = Path();
  for (var i = 0; i < pts.length; i++) {
    final p = Offset(
      r.left + pts[i].dx * r.width,
      r.top + pts[i].dy * r.height,
    );
    if (i == 0) {
      path.moveTo(p.dx, p.dy);
    } else {
      path.lineTo(p.dx, p.dy);
    }
  }
  return path..close();
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.fraction,
    required this.dashed,
    required this.track,
    required this.progress,
  });

  final double fraction;
  final bool dashed;
  final Color track;
  final Color progress;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 7.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final path = _hexFromTopLeft(rect);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeJoin = StrokeJoin.round
      ..color = track;
    if (dashed) {
      for (final m in path.computeMetrics()) {
        var d = 0.0;
        while (d < m.length) {
          canvas.drawPath(m.extractPath(d, math.min(d + 14, m.length)), base);
          d += 24;
        }
      }
      return;
    }
    canvas.drawPath(path, base);
    if (fraction <= 0) return;
    final bar = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.butt
      ..color = progress;
    for (final m in path.computeMetrics()) {
      canvas.drawPath(m.extractPath(0, m.length * fraction), bar);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fraction != fraction ||
      old.dashed != dashed ||
      old.track != track ||
      old.progress != progress;
}
