import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_breakpoints.dart';
import 'package:multitec_app/core/ui/layout/mt_focus_ring.dart';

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
          headingLevel: 1,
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
