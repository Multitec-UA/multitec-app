import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/core/utils/safe_cubit.dart';
import 'package:multitec_app/features/{{name.snakeCase()}}/domain/usecases/get_{{name.snakeCase()}}_usecase.dart';
import 'package:multitec_app/features/{{name.snakeCase()}}/presentation/cubits/{{name.snakeCase()}}_state.dart';

/// Talks to use cases only. The last good list stays while a refresh runs
/// or fails.
class {{name.pascalCase()}}Cubit extends SafeCubit<{{name.pascalCase()}}State> {
  {{name.pascalCase()}}Cubit(this._get{{name.pascalCase()}})
    : super(const {{name.pascalCase()}}State());

  final Get{{name.pascalCase()}}UseCase _get{{name.pascalCase()}};

  Future<void> load() async {
    emit(state.copyWith(status: RequestStatus.loading, failure: null));
    final result = await _get{{name.pascalCase()}}();
    result.when(
      (items) =>
          emit(state.copyWith(status: RequestStatus.success, items: items)),
      (failure) => emit(
        state.copyWith(status: RequestStatus.failure, failure: failure),
      ),
    );
  }
}
