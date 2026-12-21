import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/router/scaffold_with_nested_navigation.dart';
import 'package:multitec_app/core/ui/layout/mt_breakpoints.dart';
import 'package:multitec_app/core/ui/layout/mt_page_head.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';

/// Where a detail page sits in the app: the tab it belongs to (lit in the
/// rail, first step of the breadcrumb) and the pages between that tab and it.
class MtDetailPlace extends InheritedWidget {
  const MtDetailPlace({
    required this.tab,
    required super.child,
    this.between = const [],
    super.key,
  });

  final RailTab tab;

  /// (label, path) of the pages between the tab and this one, e.g. "Mi cuota"
  /// for "Renovar".
  final List<(String Function(BuildContext), String)> between;

  static MtDetailPlace? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MtDetailPlace>();

  /// The breadcrumb of the page titled [current]: the tab, the pages between
  /// and the page itself.
  List<MtCrumb> crumbs(BuildContext context, String current) {
    // A page that is the tab itself (Avisos) needs no breadcrumb.
    if (between.isEmpty &&
        railTabLabel(context, tab).toLowerCase() == current.toLowerCase()) {
      return const [];
    }
    return [
      MtCrumb(
        railTabLabel(context, tab),
        onTap: () => GoRouter.of(context).go(railTabPath(tab)),
      ),
      for (final (label, path) in between)
        MtCrumb(label(context), onTap: () => GoRouter.of(context).go(path)),
      MtCrumb(current),
    ];
  }

  /// Back: the page under this one, or the tab when the page was opened
  /// from an address.
  void back(BuildContext context) {
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
    } else {
      GoRouter.of(
        context,
      ).go(between.isEmpty ? railTabPath(tab) : between.last.$2);
    }
  }

  @override
  bool updateShouldNotify(MtDetailPlace old) => old.tab != tab;
}

/// A detail page (Mi cuota, Claude, Minecraft, Avisos, an event...). Phone and
/// tablet: the page alone, full screen, as always. Desktop: the rail stays on
/// the left with the page's tab lit (DK1-3), and the page lays itself out in
/// the area right of it like the tabs do.
class DesktopDetailFrame extends StatelessWidget {
  const DesktopDetailFrame({
    required this.tab,
    required this.child,
    this.between = const [],
    super.key,
  });

  final RailTab tab;
  final List<(String Function(BuildContext), String)> between;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final page = MtDetailPlace(tab: tab, between: between, child: child);
    if (!context.isDesktop) return page;
    return Material(
      child: SafeArea(
        child: Row(
          children: [
            Builder(
              builder: (context) {
                final board =
                    context
                        .watch<SubscriptionsCubit>()
                        .state
                        .profile
                        ?.role
                        .isBoard ??
                    false;
                return ShellRail(
                  current: ShellRail.indexOf(tab, board: board),
                  onTab: (i) => GoRouter.of(
                    context,
                  ).go(railTabPath(ShellRail.tabAt(i, board: board))),
                  onNotices: () {
                    if (tab != RailTab.notices) {
                      GoRouter.of(context).push(railTabPath(RailTab.notices));
                    }
                  },
                );
              },
            ),
            Expanded(child: page),
          ],
        ),
      ),
    );
  }
}

/// A page of the root navigator: the platform transition on a phone (the
/// same route as go_router's own `MaterialPage`); on a desktop a short fade,
/// so the rail, which is the same on both pages, does not slide.
class MtDetailPage<T> extends Page<T> {
  const MtDetailPage({
    required this.child,
    super.key,
    super.name,
    super.restorationId,
  });

  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) => _MtDetailRoute<T>(page: this);
}

class _MtDetailRoute<T> extends PageRoute<T>
    with MaterialRouteTransitionMixin<T> {
  _MtDetailRoute({required MtDetailPage<T> page}) : super(settings: page);

  MtDetailPage<T> get _page => settings as MtDetailPage<T>;

  @override
  Widget buildContent(BuildContext context) => _page.child;

  @override
  bool get maintainState => true;

  @override
  bool get fullscreenDialog => false;

  @override
  String get debugLabel => '${super.debugLabel}(${_page.name})';

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (context.isDesktop) {
      return FadeTransition(opacity: animation, child: child);
    }
    return super.buildTransitions(
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}
