import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt_btn.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_sheet.dart';

/// A yes/no question in the app's dialog box (DESKTOP.md §8), the same on a
/// phone and on a computer. True only when the member confirms: cancel, Esc
/// and a tap on the scrim all answer false.
///
/// The confirm button is the `danger` one by default, because the questions
/// asked this way undo something (signing out).
Future<bool> showMtConfirmDialog({
  required BuildContext context,
  required String content,
  String? title,
  String? confirmText,
  String? cancelText,
  bool destructive = true,
}) async {
  final l10n = context.l10n;
  final confirmed = await _showMtDialog<bool>(
    context,
    title: title,
    content: content,
    // Phone order, primary first: shown right-aligned with the primary last.
    actions: (ctx) => [
      MtBtn(
        label: confirmText ?? l10n.confirm,
        kind: destructive ? MtBtnKind.danger : MtBtnKind.filled,
        onPressed: () => Navigator.of(ctx).pop(true),
      ),
      MtBtn(
        label: cancelText ?? l10n.cancel,
        kind: MtBtnKind.line,
        autofocus: true,
        onPressed: () => Navigator.of(ctx).pop(false),
      ),
    ],
  );
  return confirmed ?? false;
}

/// A text to read and one button that closes it.
Future<void> showMtInfoDialog({
  required BuildContext context,
  required String content,
  required String actionText,
  String? title,
}) => _showMtDialog<void>(
  context,
  title: title,
  content: content,
  actions: (ctx) => [
    MtBtn(
      label: actionText,
      autofocus: true,
      onPressed: () => Navigator.of(ctx).pop(),
    ),
  ],
);

Future<T?> _showMtDialog<T>(
  BuildContext context, {
  required String content,
  required List<Widget> Function(BuildContext context) actions,
  String? title,
}) => showDialog<T>(
  context: context,
  barrierColor: MtPalette.gris5.withValues(alpha: .62),
  builder: (ctx) => MtDialogFrame(
    child: _MtDialogContent(
      title: title,
      content: content,
      actions: actions(ctx),
    ),
  ),
);

/// Title 20 / 700 (optional), body 16 `textDim`, 24 above the actions.
class _MtDialogContent extends StatelessWidget {
  const _MtDialogContent({
    required this.content,
    required this.actions,
    this.title,
  });

  final String? title;
  final String content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final title = this.title;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null) ...[
          Semantics(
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
          const SizedBox(height: 16),
        ],
        DefaultTextStyle.merge(
          style: TextStyle(
            fontSize: MtFontSize.base,
            height: 1.5,
            color: c.textDim,
          ),
          child: Text(content),
        ),
        const SizedBox(height: 24),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 8,
          runSpacing: 8,
          children: actions.reversed.toList(),
        ),
      ],
    );
  }
}
