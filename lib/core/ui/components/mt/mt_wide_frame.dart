import 'package:flutter/material.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// On a tablet-wide window (721 to 1023 px) the app is one centred column on a
/// quieter backdrop, instead of phone screens stretched to 1280 px. Every
/// screen, bar, dialog and snack bar sits inside the column, because the
/// column also tells them the window is this wide.
class MtWideFrame extends StatelessWidget {
  const MtWideFrame({required this.child, super.key});

  /// Width of the column.
  static const double columnWidth = 600;

  /// Windows wider than this get the column.
  static const double breakpoint = 720;

  /// From this width the app lays itself out for a desktop (DESIGN-V2: side
  /// rail from 1024 px), so the column is not used.
  static const double desktop = 1024;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    // From 1024 px the app has its desktop layout (side rail, columns).
    if (mq.size.width <= breakpoint || mq.size.width >= desktop) return child;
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
