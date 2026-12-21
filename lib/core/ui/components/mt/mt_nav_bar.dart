import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

class MtNavItem {
  const MtNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    this.badge = false,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool badge;
}

/// Bottom bar: labels always visible, a hexagon behind the active icon.
class MtNavBar extends StatelessWidget {
  const MtNavBar({
    required this.items,
    required this.current,
    required this.onTap,
    super.key,
  });

  final List<MtNavItem> items;
  final int current;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final isLight = Theme.of(context).brightness == Brightness.light;
    // Dark: Rojo 5 behind the active icon (Rojo 1 on it is 5.2:1).
    final hexColor = isLight ? MtPalette.gris2 : MtPalette.rojo5;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.ink,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == current,
                    label: items[i].label,
                    excludeSemantics: true,
                    child: InkWell(
                      onTap: () => onTap(i),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 48,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: ShapeDecoration(
                                  shape: const MtHexagon(),
                                  color: i == current ? hexColor : null,
                                ),
                                child: Icon(
                                  i == current
                                      ? items[i].activeIcon
                                      : items[i].icon,
                                  size: 24,
                                  color: i == current ? c.accent : c.textDim,
                                ),
                              ),
                              if (items[i].badge)
                                Positioned(
                                  right: 6,
                                  top: 0,
                                  child: Container(
                                    width: 13,
                                    height: 13,
                                    decoration: ShapeDecoration(
                                      shape: const MtHexagon(),
                                      color: c.accent,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          Text(
                            items[i].label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: MtFontSize.sm,
                              height: 1.2,
                              fontWeight: i == current
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: i == current ? c.accent : c.textDim,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
