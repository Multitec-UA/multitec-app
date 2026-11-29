import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/core/di/service_locator.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/auth/data/datasources/iap_auth_datasource.dart';
import 'package:multitec_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:multitec_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:multitec_app/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:multitec_app/features/schedule/domain/repositories/schedule_repository.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockScheduleRepository extends Mock implements ScheduleRepository {}

void main() {
  group('SignOutUseCase', () {
    late AuthRepository authRepository;
    late ScheduleRepository scheduleRepository;
    late SignOutUseCase useCase;

    const tFailure = GenericFailure(
      code: 'test_error',
      debugMessage: 'Test error message',
    );

    setUp(() {
      authRepository = MockAuthRepository();
      scheduleRepository = MockScheduleRepository();
      useCase = SignOutUseCase(authRepository, scheduleRepository);
    });

    test('clears schedule cache and signs out successfully', () async {
      when(
        () => scheduleRepository.clearJoinedScheduleLocal(),
      ).thenAnswer((_) async => const Success(unit));
      when(
        () => authRepository.signOut(),
      ).thenAnswer((_) async => const Success(unit));

      final result = await useCase();

      expect(result.isSuccess(), true);
      verify(() => scheduleRepository.clearJoinedScheduleLocal()).called(1);
      verify(() => authRepository.signOut()).called(1);
    });

    test('clears cache even if it fails, then signs out', () async {
      when(
        () => scheduleRepository.clearJoinedScheduleLocal(),
      ).thenAnswer((_) async => const Error(tFailure));
      when(
        () => authRepository.signOut(),
      ).thenAnswer((_) async => const Success(unit));

      final result = await useCase();

      expect(result.isSuccess(), true);
      verify(() => scheduleRepository.clearJoinedScheduleLocal()).called(1);
      verify(() => authRepository.signOut()).called(1);
    });

    test('returns failure when sign out fails', () async {
      when(
        () => scheduleRepository.clearJoinedScheduleLocal(),
      ).thenAnswer((_) async => const Success(unit));
      when(
        () => authRepository.signOut(),
      ).thenAnswer((_) async => const Error(tFailure));

      final result = await useCase();

      expect(result.isError(), true);
      result.when(
        (success) => fail('Should not succeed'),
        (failure) => expect(failure, tFailure),
      );
    });
  });

  // R2-functional 1: on the IAP web build the schedule repository cannot be
  // built (no Firebase), and that used to stop "Cerrar sesión" cold.
  group('sign out on the IAP web build', () {
    late GetIt l;
    late List<Uri> opened;

    setUp(() {
      opened = [];
      l = GetIt.asNewInstance()
        ..registerLazySingleton<AuthRepository>(
          () => AuthRepositoryImpl(
            IapAuthDataSource(
              openSelf: (u) async {
                opened.add(u);
                return true;
              },
            ),
          ),
        )
        ..registerLazySingleton<ScheduleRepository>(
          () => throw StateError('FirebaseFirestore.instance: no app'),
        );
    });

    test(
      'never builds the schedule repository and opens IAP sign out',
      () async {
        final result = await buildSignOutUseCase(l, webIap: true)();
        expect(result.isSuccess(), isTrue);
        expect(opened, hasLength(1));
        expect(opened.single.path, Environment.iapSignOutPath);
      },
    );

    test('the other builds still clear the schedule cache', () {
      // Every other build (the default here) resolves the schedule cache.
      expect(() => buildSignOutUseCase(l), throwsStateError);
    });

    test(
      'a schedule cleanup that throws does not block the sign out',
      () async {
        final schedule = MockScheduleRepository();
        when(schedule.clearJoinedScheduleLocal).thenThrow(StateError('boom'));
        final auth = MockAuthRepository();
        when(auth.signOut).thenAnswer((_) async => const Success(unit));
        final result = await SignOutUseCase(auth, schedule)();
        expect(result.isSuccess(), isTrue);
        verify(auth.signOut).called(1);
      },
    );
  });
}
