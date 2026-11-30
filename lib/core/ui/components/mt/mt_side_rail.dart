import 'package:flutter/material.dart';
import 'package:multitec_app/core/ui/components/mt/mt_nav_bar.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_focus_ring.dart';

/// Width from which the app uses the side rail instead of the bottom bar.
const double mtRailBreakpoint = 1024;

/// Desktop navigation (>= 1024 px): 248 wide, border right `line`, the brand,
/// items 48 tall (radius 5, icon 22; current = `inkRaised` fill, 1 px `line`
/// and the icon in `accent`) and the member block at the bottom.
class MtSideRail extends StatelessWidget {
  const MtSideRail({
    required this.items,
    required this.current,
    required this.onTap,
    this.member,
    super.key,
  });

  final List<MtNavItem> items;
  final int current;
  final ValueChanged<int> onTap;

  /// Avatar, name and member number.
  final Widget? member;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Container(
      width: 248,
      decoration: BoxDecoration(
        color: c.ink,
        border: Border(right: BorderSide(color: c.line)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 32),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 22,
                  decoration: ShapeDecoration(
                    shape: const MtHexagon(),
                    color: c.accent,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'MULTITEC',
                  style: TextStyle(
                    fontSize: MtFontSize.base,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.6,
                    color: c.text,
                  ),
                ),
              ],
            ),
          ),
          for (var i = 0; i < items.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: _RailItem(
                item: items[i],
                selected: i == current,
                onTap: () => onTap(i),
              ),
            ),
          const Spacer(),
          if (member != null)
            Container(
              padding: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: c.line)),
              ),
              child: member,
            ),
        ],
      ),
    );
  }
}

/// Hover fill of everything in the rail: light Gris 2 at 60 %, dark Gris 4
/// at 40 %. Not `mtHoverFill`: in light that is Gris 1, the rail's own
/// background, so it did not show (R6-design 2, R6-desktop 1).
Color mtRailHoverFill(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? MtPalette.gris4.withValues(alpha: 0.4)
    : MtPalette.gris2.withValues(alpha: 0.6);

/// One rail item: 48 tall; hover = light Gris 1 / dark Gris 4 at 40 %; the
/// 2 px focus ring for the keyboard (DESKTOP.md §9).
class _RailItem extends StatefulWidget {
  const _RailItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final MtNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_RailItem> createState() => _RailItemState();
}

class _RailItemState extends State<_RailItem> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final item = widget.item;
    final on = widget.selected;
    final hoverFill = mtRailHoverFill(context);
    return MtFocusRing(
      radius: context.mtShape.radius,
      child: Semantics(
        button: true,
        selected: on,
        label: item.label,
        excludeSemantics: true,
        child: InkWell(
          onTap: widget.onTap,
          onHover: (h) => setState(() => _hover = h),
          hoverColor: Colors.transparent,
          focusColor: Colors.transparent,
          borderRadius: context.mtShape.radius,
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: on
                  ? c.inkRaised
                  : _hover
                  ? hoverFill
                  : null,
              borderRadius: context.mtShape.radius,
              border: on ? Border.all(color: c.line) : null,
            ),
            child: Row(
              children: [
                Icon(
                  on ? item.activeIcon : item.icon,
                  size: 22,
                  color: on ? c.accent : c.textDim,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.label,
                    style: TextStyle(
                      fontSize: MtFontSize.base,
                      fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                      color: on || _hover ? c.text : c.textDim,
                    ),
                  ),
                ),
                if (item.badge)
                  Container(
                    width: 10,
                    height: 10,
                    decoration: ShapeDecoration(
                      shape: const MtHexagon(),
                      color: c.accent,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
