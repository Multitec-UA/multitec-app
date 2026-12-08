import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/exceptions/failure_localization.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/features/{{name.snakeCase()}}/presentation/cubits/{{name.snakeCase()}}_cubit.dart';
import 'package:multitec_app/features/{{name.snakeCase()}}/presentation/cubits/{{name.snakeCase()}}_state.dart';

/// The route provides [{{name.pascalCase()}}Cubit] (`BlocProvider(create: (_) =>
/// locator<{{name.pascalCase()}}Cubit>()..load())`); this widget never reads
/// the service locator.
///
/// A failed first load shows the error in place; a failed refresh keeps the
/// last items on screen and says so in a snackbar.
class {{name.pascalCase()}}Screen extends StatelessWidget {
  const {{name.pascalCase()}}Screen({super.key});

  @override
  Widget build(BuildContext context) {
    // Before shipping, move the title to lib/core/l10n/arb (EN and ES).
    return BlocConsumer<{{name.pascalCase()}}Cubit, {{name.pascalCase()}}State>(
      listenWhen: (a, b) =>
          !a.status.isFailure && b.status.isFailure && b.items.isNotEmpty,
      listener: (context, state) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.failure.toLocalizedMessage(context))),
      ),
      builder: (context, state) => MtScreen(
        title: '{{name.sentenceCase()}}',
        onRefresh: context.read<{{name.pascalCase()}}Cubit>().load,
        children: [
          if (state.status.isLoading && state.items.isEmpty)
            const MtSkeleton(height: 48)
          else if (state.status.isFailure && state.items.isEmpty)
            MtEmptyState(title: state.failure.toLocalizedMessage(context))
          else
            for (final item in state.items) MtListRow(title: item.title),
        ],
      ),
    );
  }
}
