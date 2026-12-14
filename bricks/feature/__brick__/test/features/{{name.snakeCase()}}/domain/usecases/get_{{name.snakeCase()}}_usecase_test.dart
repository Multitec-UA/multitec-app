import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/{{name.snakeCase()}}/domain/entities/{{name.snakeCase()}}.dart';
import 'package:multitec_app/features/{{name.snakeCase()}}/domain/repositories/{{name.snakeCase()}}_repository.dart';
import 'package:multitec_app/features/{{name.snakeCase()}}/domain/usecases/get_{{name.snakeCase()}}_usecase.dart';

class Mock{{name.pascalCase()}}Repository extends Mock
    implements {{name.pascalCase()}}Repository {}

void main() {
  late {{name.pascalCase()}}Repository repository;
  late Get{{name.pascalCase()}}UseCase useCase;

  setUp(() {
    repository = Mock{{name.pascalCase()}}Repository();
    useCase = Get{{name.pascalCase()}}UseCase(repository);
  });

  test('returns the repository list', () async {
    const list = [{{name.pascalCase()}}(id: 'a', title: 'A')];
    when(
      () => repository.get{{name.pascalCase()}}(),
    ).thenAnswer((_) async => const Success(list));

    final result = await useCase();

    expect(result.tryGetSuccess(), list);
    verify(() => repository.get{{name.pascalCase()}}()).called(1);
  });

  test('passes the repository failure through', () async {
    const failure = GenericFailure(code: 'boom');
    when(
      () => repository.get{{name.pascalCase()}}(),
    ).thenAnswer((_) async => const Error(failure));

    final result = await useCase();

    expect(result.tryGetError(), failure);
  });
}
