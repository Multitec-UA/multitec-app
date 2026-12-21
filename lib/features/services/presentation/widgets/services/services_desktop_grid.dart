import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';

/// Desktop groups (DESKTOP.md §7, mockup 02): three columns from 1440
/// (Multitec | Google | Comunidad + Junta), two below (Multitec + Comunidad
/// | Google + Junta), 32 under "Tus suscripciones".
class ServicesDesktopGrid extends StatelessWidget {
  const ServicesDesktopGrid({
    required this.wide,
    required this.subscriptions,
    this.multitec,
    this.google,
    this.community,
    this.board,
    super.key,
  });

  final bool wide;
  final Widget subscriptions;
  final Widget? multitec;
  final Widget? google;
  final Widget? community;
  final Widget? board;

  @override
  Widget build(BuildContext context) {
    Widget col(List<Widget?> w) {
      final kids = [for (final x in w) ?x];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < kids.length; i++) ...[
            if (i > 0) const SizedBox(height: 24),
            kids[i],
          ],
        ],
      );
    }

    final cols = wide
        ? [
            col([multitec]),
            col([google]),
            col([community, board]),
          ]
        : [
            col([multitec, community]),
            col([google, board]),
          ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        subscriptions,
        const SizedBox(height: 32),
        MtGrid(spans: wide ? const [4, 4, 4] : const [6, 6], children: cols),
      ],
    );
  }
}
