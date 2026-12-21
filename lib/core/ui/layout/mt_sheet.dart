import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt_btn.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_breakpoints.dart';

/// A bottom sheet on a phone, a centred dialog on a computer (DESKTOP.md §8,
/// DK1-11). [sheet] lets a caller keep its exact phone sheet (shape, colours)
/// while the desktop gets the dialog. The dialog is centred on the content
/// area right of the rail, like the page column.
Future<T?> showMtSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  double width = 480,
  Future<T?> Function()? sheet,
}) {
  if (!context.isDesktop) {
    return sheet?.call() ??
        showModalBottomSheet<T>(
          context: context,
          showDragHandle: true,
          builder: builder,
        );
  }
  return showDialog<T>(
    context: context,
    barrierColor: MtPalette.gris5.withValues(alpha: .62),
    builder: (ctx) => MtDialogFrame(width: width, child: builder(ctx)),
  );
}

/// The desktop dialog box: radius 14, border 1 `line`, fill `inkRaised`,
/// padding 24, max [width], centred right of the rail.
class MtDialogFrame extends StatelessWidget {
  const MtDialogFrame({required this.child, this.width = 480, super.key});

  final Widget child;
  final double width;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final desktop = context.isDesktop;
    return Dialog(
      backgroundColor: c.inkRaised,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: context.mtShape.radiusXl,
        side: BorderSide(color: c.line),
      ),
      insetPadding: desktop
          ? const EdgeInsets.fromLTRB(MtLayout.railWidth + 32, 32, 32, 32)
          : const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: width,
          maxHeight: MediaQuery.sizeOf(context).height - 96,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: child,
        ),
      ),
    );
  }
}

/// Title 20 / 700, a close X (44) top right, then [body].
class MtDialogBody extends StatelessWidget {
  const MtDialogBody({
    required this.title,
    required this.body,
    this.leading,
    this.actions = const [],
    this.closeButton = true,
    super.key,
  });

  final String title;
  final Widget? leading;
  final Widget body;

  /// Phone order (primary first); shown right-aligned with the primary last.
  final List<Widget> actions;
  final bool closeButton;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 12)],
            Expanded(
              child: Semantics(
                headingLevel: 1,
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: MtFontSize.md,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                    color: c.text,
                  ),
                ),
              ),
            ),
            if (closeButton)
              IconButton(
                tooltip: context.l10n.phClose,
                constraints: const BoxConstraints.tightFor(
                  width: 44,
                  height: 44,
                ),
                icon: Icon(Icons.close, size: 20, color: c.textDim),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
          ],
        ),
        const SizedBox(height: 16),
        DefaultTextStyle.merge(
          style: TextStyle(
            fontSize: MtFontSize.base,
            height: 1.5,
            color: c.textDim,
          ),
          child: body,
        ),
        if (actions.isNotEmpty) ...[
          const SizedBox(height: 24),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: actions.reversed.toList(),
          ),
        ],
      ],
    );
  }
}

/// A yes/no confirmation. Phone: the caller's own dialog stays. Desktop:
/// max 480, actions right-aligned, MtBtn (cancel `line`, confirm `filled` or
/// `danger`), focus on the first action.
Future<bool?> showMtConfirm(
  BuildContext context, {
  required String title,
  required String body,
  required String confirm,
  required String cancel,
  bool destructive = false,
}) {
  return showDialog<bool>(
    context: context,
    barrierColor: MtPalette.gris5.withValues(alpha: .62),
    builder: (ctx) => MtDialogFrame(
      child: MtDialogBody(
        title: title,
        closeButton: false,
        body: Text(body),
        actions: [
          MtBtn(
            label: confirm,
            kind: destructive ? MtBtnKind.danger : MtBtnKind.filled,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
          MtBtn(
            label: cancel,
            kind: MtBtnKind.line,
            autofocus: true,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
        ],
      ),
    ),
  );
}
