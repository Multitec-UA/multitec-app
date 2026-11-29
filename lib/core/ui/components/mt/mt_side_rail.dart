import 'package:flutter/material.dart';
import 'package:multitec_app/core/ui/components/mt/mt_nav_bar.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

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
              child: Semantics(
                button: true,
                selected: i == current,
                label: items[i].label,
                excludeSemantics: true,
                child: InkWell(
                  onTap: () => onTap(i),
                  borderRadius: context.mtShape.radius,
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: i == current ? c.inkRaised : null,
                      borderRadius: context.mtShape.radius,
                      border: i == current ? Border.all(color: c.line) : null,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          i == current ? items[i].activeIcon : items[i].icon,
                          size: 22,
                          color: i == current ? c.accent : c.textDim,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            items[i].label,
                            style: TextStyle(
                              fontSize: MtFontSize.base,
                              fontWeight: i == current
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: i == current ? c.text : c.textDim,
                            ),
                          ),
                        ),
                        if (items[i].badge)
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
