import 'package:flutter/material.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// On a wide window (a laptop browser) the app is one centred column on a
/// quieter backdrop, instead of phone screens stretched to 1280 px. Every
/// screen, bar, dialog and snack bar sits inside the column, because the
/// column also tells them the window is this wide.
class MtWideFrame extends StatelessWidget {
  const MtWideFrame({required this.child, super.key});

  /// Width of the column.
  static const double columnWidth = 600;

  /// Windows wider than this get the column.
  static const double breakpoint = 720;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    if (mq.size.width <= breakpoint) return child;
    final c = context.mtColors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ColoredBox(
      color: dark ? const Color(0xFF131515) : MtPalette.gris2,
      child: Center(
        child: Container(
          width: columnWidth + 2,
          decoration: BoxDecoration(
            color: c.ink,
            border: Border.symmetric(vertical: BorderSide(color: c.line)),
          ),
          child: MediaQuery(
            data: mq.copyWith(size: Size(columnWidth, mq.size.height)),
            child: ClipRect(child: child),
          ),
        ),
      ),
    );
  }
}
