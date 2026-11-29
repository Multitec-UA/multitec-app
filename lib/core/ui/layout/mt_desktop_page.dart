import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_breakpoints.dart';
import 'package:multitec_app/core/ui/layout/mt_focus_ring.dart';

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

/// One step of a breadcrumb: a parent page (tappable) or the current one.
class MtCrumb {
  const MtCrumb(this.label, {this.onTap});
  final String label;
  final VoidCallback? onTap;
}

/// Head of every desktop page (DESKTOP.md §4): optional breadcrumb, kicker,
/// title 34 (26 below 1280), lede 16, actions on the right.
class MtPageHead extends StatelessWidget {
  const MtPageHead({
    required this.title,
    this.kicker,
    this.lede,
    this.actions,
    this.below,
    this.crumbs,
    this.onBack,
    super.key,
  });

  final String title;
  final String? kicker;
  final String? lede;

  /// Right of the title block, bottom-aligned (search, chips, buttons).
  final Widget? actions;

  /// Under the whole head, 16 below the lede (the Servicios chips).
  final Widget? below;

  /// Detail pages: "Planes / Mi cuota". The last one is the current page.
  final List<MtCrumb>? crumbs;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final big = context.isDesktopM;
    final block = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (crumbs != null && crumbs!.isNotEmpty) ...[
          _Breadcrumb(crumbs: crumbs!, onBack: onBack),
          const SizedBox(height: 8),
        ],
        if (kicker != null) ...[
          Text(
            kicker!.toUpperCase(),
            style: TextStyle(
              fontSize: MtFontSize.sm,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.82,
              color: c.accent,
            ),
          ),
          const SizedBox(height: 4),
        ],
        Semantics(
          header: true,
          child: Text(
            title.toUpperCase(),
            style: TextStyle(
              fontSize: big ? MtFontSize.xl : MtFontSize.lg,
              fontWeight: FontWeight.w700,
              height: 1.15,
              letterSpacing: (big ? MtFontSize.xl : MtFontSize.lg) * 0.02,
              color: c.text,
            ),
          ),
        ),
        if (lede != null) ...[
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: MtLayout.paragraph),
            child: Text(
              lede!,
              style: TextStyle(
                fontSize: MtFontSize.base,
                height: 1.45,
                color: c.textDim,
              ),
            ),
          ),
        ],
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: block),
              if (actions != null) ...[const SizedBox(width: 24), actions!],
            ],
          ),
        ),
        if (below != null) ...[const SizedBox(height: 16), below!],
      ],
    );
  }
}

class _Breadcrumb extends StatelessWidget {
  const _Breadcrumb({required this.crumbs, this.onBack});

  final List<MtCrumb> crumbs;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final dim = TextStyle(
      fontSize: MtFontSize.sm,
      fontWeight: FontWeight.w500,
      color: c.textDim,
    );
    return Semantics(
      container: true,
      label: context.l10n.commonBack,
      explicitChildNodes: true,
      child: SizedBox(
        height: 32,
        child: Row(
          children: [
            if (onBack != null)
              MtFocusRing(
                radius: context.mtShape.radiusSm,
                child: Tooltip(
                  message: context.l10n.commonBack,
                  child: InkWell(
                    onTap: onBack,
                    borderRadius: context.mtShape.radiusSm,
                    child: SizedBox(
                      width: 32,
                      height: 32,
                      child: Icon(Icons.arrow_back, size: 16, color: c.textDim),
                    ),
                  ),
                ),
              ),
            for (var i = 0; i < crumbs.length; i++) ...[
              if (i > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text('/', style: dim.copyWith(color: c.stateOff)),
                ),
              if (i == crumbs.length - 1)
                Flexible(
                  child: Text(
                    crumbs[i].label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: dim.copyWith(
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                )
              else
                MtFocusRing(
                  radius: context.mtShape.radiusSm,
                  child: InkWell(
                    onTap: crumbs[i].onTap,
                    borderRadius: context.mtShape.radiusSm,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 6,
                      ),
                      child: Text(crumbs[i].label, style: dim),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Width of [span] columns of a 12-column grid [total] wide, gutter 24.
double mtSpanWidth(double total, int span) {
  const g = MtLayout.gutter;
  final col = (total - (MtLayout.columns - 1) * g) / MtLayout.columns;
  return span * col + (span - 1) * g;
}

/// A row of the 12-column grid: each child gets its span, gutter 24 between.
/// Children start at the same top. [sticky] children stay in view while the
/// page scrolls past the row (Agenda detail, Yo member card).
class MtGrid extends StatelessWidget {
  const MtGrid({
    required this.spans,
    required this.children,
    this.sticky = const {},
    this.equalHeight = false,
    super.key,
  }) : assert(spans.length == children.length, 'one span per child');

  final List<int> spans;
  final List<Widget> children;

  /// Indexes of the children that stick to the top.
  final Set<int> sticky;

  /// Cards of one row share the row height (only for bounded content).
  final bool equalHeight;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final total = box.maxWidth;
        final kids = <Widget>[];
        for (var i = 0; i < children.length; i++) {
          if (i > 0) kids.add(const SizedBox(width: MtLayout.gutter));
          final w = mtSpanWidth(total, spans[i]);
          final cell = SizedBox(width: w, child: children[i]);
          kids.add(sticky.contains(i) ? MtSticky(child: cell) : cell);
        }
        final row = Row(
          crossAxisAlignment: equalHeight
              ? CrossAxisAlignment.stretch
              : CrossAxisAlignment.start,
          children: kids,
        );
        return equalHeight ? IntrinsicHeight(child: row) : row;
      },
    );
  }
}

/// Keeps its child [top] px under the top of the page while the page scrolls
/// past the row it sits in. Its parent must be the [Row] (it reads the row's
/// height); the child moves with a transform, so taps and the screen reader
/// follow it.
class MtSticky extends StatefulWidget {
  const MtSticky({required this.child, this.top = 40, super.key});

  final Widget child;
  final double top;

  @override
  State<MtSticky> createState() => _MtStickyState();
}

class _MtStickyState extends State<MtSticky> {
  ScrollPosition? _position;
  double _dy = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final p = Scrollable.maybeOf(context)?.position;
    if (p != _position) {
      _position?.removeListener(_update);
      _position = p?..addListener(_update);
    }
  }

  @override
  void dispose() {
    _position?.removeListener(_update);
    super.dispose();
  }

  void _update() {
    if (!mounted) return;
    final me = context.findRenderObject();
    final scrollable = Scrollable.maybeOf(context)?.context.findRenderObject();
    if (me is! RenderBox || scrollable is! RenderBox || !me.hasSize) return;
    final row = me.parent;
    if (row is! RenderBox || !row.hasSize) return;
    final y = me.localToGlobal(Offset.zero, ancestor: scrollable).dy;
    final room = math.max(0, row.size.height - me.size.height).toDouble();
    final dy = (widget.top - y).clamp(0.0, room);
    if ((dy - _dy).abs() > 0.5) setState(() => _dy = dy);
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
    return Transform.translate(offset: Offset(0, _dy), child: widget.child);
  }
}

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
          ] else
            const Spacer(),
          Flexible(flex: note == null ? 3 : 1, child: child),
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
