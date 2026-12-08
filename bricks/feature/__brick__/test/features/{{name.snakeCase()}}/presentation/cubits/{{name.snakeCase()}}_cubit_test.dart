import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/features/{{name.snakeCase()}}/domain/entities/{{name.snakeCase()}}.dart';
import 'package:multitec_app/features/{{name.snakeCase()}}/domain/usecases/get_{{name.snakeCase()}}_usecase.dart';
import 'package:multitec_app/features/{{name.snakeCase()}}/presentation/cubits/{{name.snakeCase()}}_cubit.dart';
import 'package:multitec_app/features/{{name.snakeCase()}}/presentation/cubits/{{name.snakeCase()}}_state.dart';

class MockGet{{name.pascalCase()}}UseCase extends Mock
    implements Get{{name.pascalCase()}}UseCase {}

void main() {
  late MockGet{{name.pascalCase()}}UseCase get{{name.pascalCase()}};

  const items = [{{name.pascalCase()}}(id: '1', title: 'One')];
  const failure = GenericFailure(code: 'boom');

  setUp(() => get{{name.pascalCase()}} = MockGet{{name.pascalCase()}}UseCase());

  test('starts initial and empty', () {
    final cubit = {{name.pascalCase()}}Cubit(get{{name.pascalCase()}});
    expect(cubit.state, const {{name.pascalCase()}}State());
    cubit.close();
  });

  blocTest<{{name.pascalCase()}}Cubit, {{name.pascalCase()}}State>(
    'load: loading, then success with the items',
    setUp: () => when(
      () => get{{name.pascalCase()}}(),
    ).thenAnswer((_) async => const Success(items)),
    build: () => {{name.pascalCase()}}Cubit(get{{name.pascalCase()}}),
    act: (cubit) => cubit.load(),
    expect: () => const [
      {{name.pascalCase()}}State(status: RequestStatus.loading),
      {{name.pascalCase()}}State(status: RequestStatus.success, items: items),
    ],
    verify: (_) => verify(() => get{{name.pascalCase()}}()).called(1),
  );

  blocTest<{{name.pascalCase()}}Cubit, {{name.pascalCase()}}State>(
    'load: loading, then failure, keeping the last good items',
    setUp: () => when(
      () => get{{name.pascalCase()}}(),
    ).thenAnswer((_) async => const Error(failure)),
    build: () => {{name.pascalCase()}}Cubit(get{{name.pascalCase()}}),
    seed: () => const {{name.pascalCase()}}State(
      status: RequestStatus.success,
      items: items,
    ),
    act: (cubit) => cubit.load(),
    expect: () => const [
      {{name.pascalCase()}}State(status: RequestStatus.loading, items: items),
      {{name.pascalCase()}}State(
        status: RequestStatus.failure,
        items: items,
        failure: failure,
      ),
    ],
  );
}
