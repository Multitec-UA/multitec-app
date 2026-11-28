import 'package:flutter/material.dart';

/// Square pattern in the look of a QR code, drawn from [seed]. The member
/// card shows it until the API gives a real token.
class MtQrMark extends StatelessWidget {
  const MtQrMark({required this.seed, this.size = 112, super.key});

  final int seed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.06),
        color: Colors.white,
        child: CustomPaint(painter: _QrPainter(seed)),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.seed);

  final int seed;
  static const n = 25;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / n;
    final paint = Paint()..color = const Color(0xFF1E2121);
    bool finder(int x, int y) =>
        (x < 8 && y < 8) || (x >= n - 8 && y < 8) || (x < 8 && y >= n - 8);
    var h = seed * 2654435761 & 0xFFFFFFFF;
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (finder(x, y)) continue;
        h = (h * 1664525 + 1013904223) & 0xFFFFFFFF;
        if ((h >> 16) & 3 != 0) {
          canvas.drawRect(
            Rect.fromLTWH(x * cell, y * cell, cell + 0.3, cell + 0.3),
            paint,
          );
        }
      }
    }
    void eye(int ox, int oy) {
      canvas.drawRect(
        Rect.fromLTWH(ox * cell, oy * cell, 7 * cell, 7 * cell),
        paint,
      );
      canvas.drawRect(
        Rect.fromLTWH((ox + 1) * cell, (oy + 1) * cell, 5 * cell, 5 * cell),
        Paint()..color = Colors.white,
      );
      canvas.drawRect(
        Rect.fromLTWH((ox + 2) * cell, (oy + 2) * cell, 3 * cell, 3 * cell),
        paint,
      );
    }

    eye(0, 0);
    eye(n - 7, 0);
    eye(0, n - 7);
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.seed != seed;
}
