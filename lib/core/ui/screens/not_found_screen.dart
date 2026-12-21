import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/router/app_router.dart';
import 'package:multitec_app/core/ui/components/mt/mt_empty_state.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// An address that leads nowhere. No bar: the page says what happened once,
/// and its one button goes home.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: context.mtColors.ink,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: MtEmptyState(
                title: l10n.notFoundTitle,
                body: l10n.notFoundBody,
                icon: Icons.explore_off_outlined,
                actionLabel: l10n.notFoundHome,
                onAction: () => context.goNamed(AppRoute.home.name),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
