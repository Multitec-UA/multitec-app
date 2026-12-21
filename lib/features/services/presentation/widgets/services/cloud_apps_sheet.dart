import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/actions/external_launcher.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/features/services/presentation/cubits/services_state.dart';

/// The Cloud (Autodespliegue) apps: a bottom sheet on a phone, a centred
/// dialog on a desktop.
void showCloudApps(BuildContext context, ServicesState s) {
  final l10n = context.l10n;
  List<Widget> rows(BuildContext ctx) => [
    if (s.apps.isEmpty) Text(l10n.servicesCloudNone),
    for (var i = 0; i < s.apps.length; i++)
      MtListRow(
        leading: const MtHexIcon(Icons.cloud_outlined),
        title: s.apps[i].name,
        trail: MtRowTrail.external,
        last: i == s.apps.length - 1,
        onTap: () => openExternal(ctx, s.apps[i].url),
      ),
  ];
  // Phone: the bottom sheet as before; desktop: a centred dialog (DK1-11).
  showMtSheet<void>(
    context,
    width: 560,
    builder: (ctx) => context.isDesktop
        ? MtDialogBody(
            title: l10n.servicesCloudTitle,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rows(ctx),
            ),
          )
        : SafeArea(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                MtSectionTitle(l10n.servicesCloudTitle, top: 0),
                ...rows(ctx),
              ],
            ),
          ),
  );
}
