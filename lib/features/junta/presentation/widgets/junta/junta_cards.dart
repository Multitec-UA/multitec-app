import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/actions/external_launcher.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/features/junta/presentation/cubits/junta_state.dart';
import 'package:multitec_app/features/links/presentation/widgets/link_texts.dart';

/// The house services and whether each one answers.
class JuntaHealthCard extends StatelessWidget {
  const JuntaHealthCard({required this.state, super.key});

  final JuntaState state;

  @override
  Widget build(BuildContext context) {
    final s = state;
    final c = context.mtColors;
    final l10n = context.l10n;
    return MtBox(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          for (var i = 0; i < s.health.length; i++)
            Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                border: i == s.health.length - 1
                    ? null
                    : Border(bottom: BorderSide(color: c.line)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      s.health[i].name,
                      style: TextStyle(
                        fontSize: MtFontSize.base,
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  MtStatusWord(
                    s.health[i].ok ? l10n.statusOk : l10n.statusFailed,
                    kind: s.health[i].ok ? MtStatusKind.ok : MtStatusKind.warn,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The board's links, with the app's own names.
class JuntaLinksCard extends StatelessWidget {
  const JuntaLinksCard({required this.state, super.key});

  final JuntaState state;

  @override
  Widget build(BuildContext context) {
    final s = state;
    return MtBox(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          for (var i = 0; i < s.links.length; i++)
            MtListRow(
              leading: MtHexIcon(linkIcon(s.links[i])),
              // The app's names, as in Servicios and the phone Junta: one
              // link never has two names (R4-design 2).
              title: linkTexts(context, s.links[i]).$1,
              subtitle: linkTexts(context, s.links[i]).$2,
              trail: MtRowTrail.external,
              oneLine: context.isDesktop,
              last: i == s.links.length - 1,
              onTap: () => openExternal(context, s.links[i].url),
            ),
        ],
      ),
    );
  }
}
