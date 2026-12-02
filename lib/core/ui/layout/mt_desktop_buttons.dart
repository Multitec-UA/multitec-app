import 'package:flutter/material.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_breakpoints.dart';

/// The action row of a form on desktop (DESKTOP.md §6): a hairline, 16
/// above, an optional note on the left, buttons on the right with the
/// primary last. Replaces the pinned bottom bar of the phone.
class MtActionRow extends StatelessWidget {
  const MtActionRow({required this.child, this.note, super.key});

  /// The buttons, in the order the phone shows them top to bottom.
  final Widget child;
  final Widget? note;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.only(top: 16),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (note != null) ...[
            Expanded(
              child: DefaultTextStyle.merge(
                style: TextStyle(fontSize: MtFontSize.sm, color: c.textDim),
                child: note!,
              ),
            ),
            const SizedBox(width: 24),
          ],
          // The buttons take the rest of the row and sit at its END. A Wrap
          // in a loose Flexible shrinks to its content and lands at the
          // start of its slot, a quarter into the row (R4-desktop 2).
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: MtDesktopButtonTheme(child: child),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lays out a vertical list of buttons (phone order: primary first) as a
/// right-aligned row with the primary last.
class MtDesktopButtons extends StatelessWidget {
  const MtDesktopButtons({required this.buttons, super.key});

  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.end,
      spacing: 8,
      runSpacing: 8,
      children: buttons.reversed.toList(),
    );
  }
}

/// Material buttons that a screen shares with its phone layout (the phone
/// keeps them as they are) get the desktop button metrics here: 44 tall,
/// at least 160 wide, 24 side padding, like `MtBtn` (DESKTOP.md §6).
class MtDesktopButtonTheme extends StatelessWidget {
  const MtDesktopButtonTheme({required this.child, super.key});

  final Widget child;

  static const ButtonStyle _metrics = ButtonStyle(
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    minimumSize: WidgetStatePropertyAll(Size(MtLayout.buttonMin, 44)),
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 24)),
  );

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Theme(
      data: t.copyWith(
        filledButtonTheme: FilledButtonThemeData(
          style: _metrics.merge(t.filledButtonTheme.style),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: _metrics.merge(t.outlinedButtonTheme.style),
        ),
        textButtonTheme: TextButtonThemeData(
          style: _metrics.merge(t.textButtonTheme.style),
        ),
      ),
      child: child,
    );
  }
}
