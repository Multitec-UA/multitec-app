import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/layout/mt_breakpoints.dart';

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
