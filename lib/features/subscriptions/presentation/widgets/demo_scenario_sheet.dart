import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/demo_scenario_repository.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';

/// Hidden demo switch (long-press on the avatar): changes who the demo data
/// pretends to be so every state of the screens can be shown. Does nothing
/// when no [DemoScenarioRepository] is provided (a build with the real API).
Future<void> showDemoScenarioSheet(BuildContext context) {
  final store = context.read<DemoScenarioRepository?>();
  if (store == null) return Future.value();
  final cubit = context.read<SubscriptionsCubit>();
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => _Sheet(store: store, cubit: cubit),
  );
}

class _Sheet extends StatefulWidget {
  const _Sheet({required this.store, required this.cubit});

  final DemoScenarioRepository store;
  final SubscriptionsCubit cubit;

  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> {
  late DemoScenario current = widget.store.scenario;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final l10n = context.l10n;
    return SafeArea(
      child: Builder(
        builder: (context) => ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            Text(
              l10n.demoSwitchTitle,
              style: TextStyle(
                fontSize: MtFontSize.md,
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.demoSwitchHint,
              style: TextStyle(fontSize: MtFontSize.sm, color: c.textDim),
            ),
            const SizedBox(height: 8),
            for (final s in DemoScenario.values)
              ListTile(
                minTileHeight: 48,
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  s == current ? Icons.hexagon_rounded : Icons.hexagon_outlined,
                  color: s == current ? c.accent : c.stateOff,
                ),
                title: Text(s.name),
                onTap: () async {
                  await widget.store.select(s);
                  if (mounted) setState(() => current = s);
                  await widget.cubit.load();
                  if (context.mounted) Navigator.of(context).pop();
                },
              ),
          ],
        ),
      ),
    );
  }
}
