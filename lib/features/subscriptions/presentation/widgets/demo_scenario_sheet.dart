import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/di/service_locator.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';

/// Hidden demo switch (long-press on the avatar): changes who the demo data
/// pretends to be so every state of the screens can be shown.
Future<void> showDemoScenarioSheet(BuildContext context) {
  if (!locator.isRegistered<DemoScenarioStore>()) return Future.value();
  final store = locator<DemoScenarioStore>();
  final cubit = context.read<SubscriptionsCubit>();
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => _Sheet(store: store, cubit: cubit),
  );
}

class _Sheet extends StatelessWidget {
  const _Sheet({required this.store, required this.cubit});

  final DemoScenarioStore store;
  final SubscriptionsCubit cubit;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final l10n = context.l10n;
    return SafeArea(
      child: ValueListenableBuilder<DemoScenario>(
        valueListenable: store,
        builder: (context, current, _) => ListView(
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
                  await store.select(s);
                  await cubit.load();
                  if (context.mounted) Navigator.of(context).pop();
                },
              ),
          ],
        ),
      ),
    );
  }
}
