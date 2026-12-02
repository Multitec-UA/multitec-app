import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/features/services/domain/entities/service_status.dart';
import 'package:multitec_app/features/services/domain/usecases/allow_minecraft_ip_usecase.dart';
import 'package:multitec_app/features/services/domain/usecases/get_minecraft_status_usecase.dart';
import 'package:multitec_app/features/services/domain/usecases/remove_minecraft_ip_usecase.dart';
import 'package:multitec_app/features/services/presentation/cubits/minecraft_cubit.dart';
import 'package:multitec_app/features/services/presentation/cubits/minecraft_state.dart';

class _GetStatus extends Mock implements GetMinecraftStatusUseCase {}

class _Allow extends Mock implements AllowMinecraftIpUseCase {}

class _Remove extends Mock implements RemoveMinecraftIpUseCase {}

void main() {
  late _GetStatus getStatus;
  late _Allow allow;
  late _Remove remove;
  final now = DateTime(2026, 11, 28, 10);
  const failure = NetworkFailure();
  const server = ServiceStatus(
    online: true,
    playersOnline: 3,
    playersMax: 20,
    version: '26.3',
    currentIpAllowed: false,
  );
  const allowed = ServiceStatus(
    online: true,
    playersOnline: 3,
    playersMax: 20,
    version: '26.3',
  );
  final loaded = MinecraftState(
    status: RequestStatus.success,
    server: server,
    lastUpdated: now,
  );

  setUp(() {
    getStatus = _GetStatus();
    allow = _Allow();
    remove = _Remove();
  });

  MinecraftCubit build() => MinecraftCubit(
    getStatus: getStatus,
    allowIp: allow,
    removeIp: remove,
    clock: () => now,
  );

  test('starts on the first load', () {
    final s = build().state;
    expect(s.status, RequestStatus.initial);
    expect(s.isLoading, isTrue);
    expect(s.isError, isFalse);
    expect(s.busy, isFalse);
  });

  group('load', () {
    blocTest<MinecraftCubit, MinecraftState>(
      'shows the server and when it was read',
      build: build,
      setUp: () =>
          when(getStatus.call).thenAnswer((_) async => const Success(server)),
      act: (c) => c.load(),
      expect: () => [
        const MinecraftState(status: RequestStatus.loading),
        loaded,
      ],
    );

    blocTest<MinecraftCubit, MinecraftState>(
      'a failure with nothing on screen is an error',
      build: build,
      setUp: () =>
          when(getStatus.call).thenAnswer((_) async => const Error(failure)),
      act: (c) => c.load(),
      expect: () => [
        const MinecraftState(status: RequestStatus.loading),
        const MinecraftState(status: RequestStatus.failure, failure: failure),
      ],
      verify: (c) => expect(c.state.isError, isTrue),
    );
  });

  group('allow and remove', () {
    blocTest<MinecraftCubit, MinecraftState>(
      'allowing my IP shows the server as saved',
      build: build,
      seed: () => loaded,
      setUp: () => when(
        () => allow(label: any(named: 'label')),
      ).thenAnswer((_) async => const Success(allowed)),
      act: (c) => c.allowMyIp(),
      expect: () => [
        loaded.copyWith(busy: true),
        loaded.copyWith(server: allowed),
      ],
      verify: (_) => verify(() => allow()).called(1),
    );

    blocTest<MinecraftCubit, MinecraftState>(
      'removing goes through its use case with that id',
      build: build,
      seed: () => loaded,
      setUp: () => when(
        () => remove('ip1'),
      ).thenAnswer((_) async => const Success(allowed)),
      act: (c) => c.remove('ip1'),
      expect: () => [
        loaded.copyWith(busy: true),
        loaded.copyWith(server: allowed),
      ],
      verify: (_) => verify(() => remove('ip1')).called(1),
    );

    blocTest<MinecraftCubit, MinecraftState>(
      'a failed write keeps the server and reports the failure every time',
      build: build,
      seed: () => loaded,
      setUp: () => when(
        () => allow(label: any(named: 'label')),
      ).thenAnswer((_) async => const Error(failure)),
      act: (c) async {
        await c.allowMyIp();
        await c.allowMyIp();
      },
      // The second failure equals the first; the busy step in between makes
      // it reach the listeners again.
      expect: () => [
        loaded.copyWith(busy: true),
        loaded.copyWith(failure: failure),
        loaded.copyWith(busy: true),
        loaded.copyWith(failure: failure),
      ],
    );

    blocTest<MinecraftCubit, MinecraftState>(
      'one write at a time',
      build: build,
      seed: () => loaded,
      setUp: () {
        final pending = Completer<Result<ServiceStatus, Failure>>();
        when(
          () => allow(label: any(named: 'label')),
        ).thenAnswer((_) => pending.future);
      },
      act: (c) {
        unawaited(c.allowMyIp());
        unawaited(c.remove('ip1'));
      },
      expect: () => [loaded.copyWith(busy: true)],
      verify: (_) => verifyNever(() => remove(any())),
    );
  });
}
