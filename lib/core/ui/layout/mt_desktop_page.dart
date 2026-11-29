import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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
    // The title block hangs from the TOP of the head, so the title sits at
    // the same y on every page whatever is beside or under it; only the
    // actions sit on the bottom line (R4-desktop 6: Avisos, with no lede,
    // was 31 px lower than its neighbours).
    final row = actions == null
        ? block
        : _HeadRow(gap: 24, children: [block, actions!]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Align(alignment: AlignmentDirectional.topStart, child: row),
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
    // Every target is 44 tall (the arrow 44 x 44): the app's own minimum,
    // for a finger on a touch laptop or an iPad in landscape (R4-desktop 13,
    // R4-design 4). The row is 44, with no gap under it, so the title moves
    // only 4 px against the 32 + 8 it had.
    // The 16 px arrow sits in the middle of its 44 px box, so the row moves
    // back by the box's side margin: the glyph lines up with the title and
    // the column edge, and the hit box overhangs into the page padding
    // (R5-desktop 2, mockup 06).
    final rtl = Directionality.of(context) == TextDirection.rtl;
    const inset = (44 - 16) / 2;
    return Semantics(
      container: true,
      label: context.l10n.commonBack,
      explicitChildNodes: true,
      child: Transform.translate(
        offset: Offset(onBack == null ? 0 : (rtl ? inset : -inset), 0),
        child: SizedBox(
          height: 44,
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
                        width: 44,
                        height: 44,
                        child: Icon(
                          Icons.arrow_back,
                          size: 16,
                          color: c.textDim,
                        ),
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
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: 44,
                          minWidth: 44,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Center(
                            widthFactor: 1,
                            child: Text(crumbs[i].label, style: dim),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ],
          ),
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
          // One traversal group per column: Tab finishes the left column
          // before the right one, instead of hopping by height between
          // them (R4-desktop 11).
          final cell = SizedBox(
            width: w,
            child: FocusTraversalGroup(child: children[i]),
          );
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

/// The head's row: the title block at the TOP left, the actions on the
/// BOTTOM line at the right, [gap] between. The block gets the width the
/// actions leave. A plain Row cannot align its two children differently,
/// and an IntrinsicHeight around one mis-measured the wrapping lede next to
/// the search field.
class _HeadRow extends MultiChildRenderObjectWidget {
  const _HeadRow({required this.gap, required super.children});

  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHeadRow(gap, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderHeadRow renderObject) {
    renderObject
      ..gap = gap
      ..textDirection = Directionality.of(context);
  }
}

class _HeadRowParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderHeadRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _HeadRowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _HeadRowParentData> {
  _RenderHeadRow(this._gap, this._textDirection);

  double _gap;
  double get gap => _gap;
  set gap(double v) {
    if (v == _gap) return;
    _gap = v;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  TextDirection get textDirection => _textDirection;
  set textDirection(TextDirection v) {
    if (v == _textDirection) return;
    _textDirection = v;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _HeadRowParentData) {
      child.parentData = _HeadRowParentData();
    }
  }

  RenderBox get _block => firstChild!;
  RenderBox get _actions => lastChild!;

  @override
  void performLayout() {
    final w = constraints.maxWidth;
    _actions.layout(BoxConstraints(maxWidth: w), parentUsesSize: true);
    final aw = _actions.size.width;
    final bw = math.max(0, w - aw - _gap).toDouble();
    _block.layout(BoxConstraints(maxWidth: bw), parentUsesSize: true);
    final h = math.max(_block.size.height, _actions.size.height);
    size = constraints.constrain(Size(w, h));
    final rtl = _textDirection == TextDirection.rtl;
    (_block.parentData! as _HeadRowParentData).offset = Offset(
      rtl ? size.width - _block.size.width : 0,
      0,
    );
    (_actions.parentData! as _HeadRowParentData).offset = Offset(
      rtl ? 0 : size.width - aw,
      size.height - _actions.size.height,
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) => math.max(
    _block.getMinIntrinsicHeight(width),
    _actions.getMinIntrinsicHeight(width),
  );

  @override
  double computeMaxIntrinsicHeight(double width) => math.max(
    _block.getMaxIntrinsicHeight(width),
    _actions.getMaxIntrinsicHeight(width),
  );

  @override
  double computeMinIntrinsicWidth(double height) =>
      _block.getMinIntrinsicWidth(height) +
      _gap +
      _actions.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _block.getMaxIntrinsicWidth(height) +
      _gap +
      _actions.getMaxIntrinsicWidth(height);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
