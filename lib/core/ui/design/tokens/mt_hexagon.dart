import 'package:material_ui/material_ui.dart';

/// Hexagon of the Multitec logo, the only decorative shape.
///
/// Flat-top (points left and right) by default; [pointy] gives the pointy-top
/// variant that frames hero photos.
Path mtHexagonPath(Rect rect, {bool pointy = false}) {
  final points = pointy
      ? const [
          Offset(0.5, 0),
          Offset(0.933, 0.25),
          Offset(0.933, 0.75),
          Offset(0.5, 1),
          Offset(0.067, 0.75),
          Offset(0.067, 0.25),
        ]
      : const [
          Offset(0, 0.5),
          Offset(0.25, 0.067),
          Offset(0.75, 0.067),
          Offset(1, 0.5),
          Offset(0.75, 0.933),
          Offset(0.25, 0.933),
        ];
  final path = Path();
  for (var i = 0; i < points.length; i++) {
    final p = Offset(
      rect.left + points[i].dx * rect.width,
      rect.top + points[i].dy * rect.height,
    );
    if (i == 0) {
      path.moveTo(p.dx, p.dy);
    } else {
      path.lineTo(p.dx, p.dy);
    }
  }
  return path..close();
}

class MtHexagon extends ShapeBorder {
  const MtHexagon({this.pointy = false, this.side = BorderSide.none});

  final bool pointy;
  final BorderSide side;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      mtHexagonPath(rect.deflate(side.width), pointy: pointy);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      mtHexagonPath(rect, pointy: pointy);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    canvas.drawPath(
      mtHexagonPath(rect.deflate(side.width / 2), pointy: pointy),
      side.toPaint(),
    );
  }

  @override
  ShapeBorder scale(double t) => MtHexagon(pointy: pointy, side: side.scale(t));

  MtHexagon copyWith({bool? pointy, BorderSide? side}) =>
      MtHexagon(pointy: pointy ?? this.pointy, side: side ?? this.side);

  @override
  bool operator ==(Object other) =>
      other is MtHexagon && other.pointy == pointy && other.side == side;

  @override
  int get hashCode => Object.hash(pointy, side);
}

/// Clips any widget (a photo) to the hexagon.
class MtHexagonClipper extends CustomClipper<Path> {
  const MtHexagonClipper({this.pointy = false});

  final bool pointy;

  @override
  Path getClip(Size size) => mtHexagonPath(Offset.zero & size, pointy: pointy);

  @override
  bool shouldReclip(MtHexagonClipper oldClipper) => oldClipper.pointy != pointy;
}
