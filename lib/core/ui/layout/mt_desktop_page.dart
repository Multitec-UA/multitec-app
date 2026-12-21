import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/layout/mt_breakpoints.dart';

/// How wide the column of a desktop page is.
enum MtPageWidth {
  /// 12 columns, 1128 max: the tabs.
  content,

  /// 8 columns, 744 max: detail screens and forms.
  reading,
}

/// The only way a desktop page lays itself out (DESKTOP.md §3): ONE scroll
/// area the full width right of the rail, and inside it a column centred in
/// that area, with the page head, 32, the body and the footer.
///
/// The constraint is inside the scroll view (DK1-6), the column is centred,
/// not pinned left (DK1-1), and the padding is the same on every page (DK1-2).
class MtDesktopPage extends StatefulWidget {
  const MtDesktopPage({
    required this.head,
    required this.body,
    this.width = MtPageWidth.content,
    this.footer,
    this.controller,
    super.key,
  });

  final Widget head;
  final Widget body;
  final MtPageWidth width;

  /// Usually "Actualizado hace N min"; 32 under the body.
  final Widget? footer;
  final ScrollController? controller;

  /// Side padding of the scroll area at [width].
  static double padFor(double width) =>
      width < MtLayout.desktopM ? MtLayout.padS : MtLayout.padM;

  @override
  State<MtDesktopPage> createState() => _MtDesktopPageState();
}

class _MtDesktopPageState extends State<MtDesktopPage> {
  ScrollController? _own;
  ScrollController get _controller =>
      widget.controller ?? (_own ??= ScrollController());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final pad = MtDesktopPage.padFor(w);
    final top = w < MtLayout.desktopM ? MtLayout.topS : MtLayout.topM;
    final max = widget.width == MtPageWidth.reading
        ? MtLayout.readingWidth
        : MtLayout.maxContent;
    return FocusTraversalGroup(
      child: SingleChildScrollView(
        controller: _controller,
        padding: EdgeInsets.fromLTRB(pad, top, pad, MtLayout.bottom),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: max),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                widget.head,
                const SizedBox(height: 32),
                widget.body,
                if (widget.footer != null) ...[
                  const SizedBox(height: 32),
                  widget.footer!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
