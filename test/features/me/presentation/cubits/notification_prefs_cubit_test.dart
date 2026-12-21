import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/features/me/presentation/cubits/notification_prefs_cubit.dart';
import 'package:multitec_app/features/me/presentation/cubits/notification_prefs_state.dart';
import 'package:multitec_app/features/settings/domain/entities/notification_prefs.dart';
import 'package:multitec_app/features/settings/domain/usecases/get_notification_prefs_usecase.dart';
import 'package:multitec_app/features/settings/domain/usecases/save_notification_prefs_usecase.dart';

class _Get extends Mock implements GetNotificationPrefsUseCase {}

class _Save extends Mock implements SaveNotificationPrefsUseCase {}

void main() {
  late _Get get;
  late _Save save;
  const failure = GenericFailure();
  const saved = NotificationPrefs(events: false, claude: true);

  setUpAll(() => registerFallbackValue(const NotificationPrefs()));
  setUp(() {
    get = _Get();
    save = _Save();
    when(() => save(any())).thenAnswer((_) async => const Success(unit));
  });

  NotificationPrefsCubit build() =>
      NotificationPrefsCubit(getPrefs: get, savePrefs: save);

  test('starts with charges and events on, Claude off', () {
    final s = build().state;
    expect(s.charges, isTrue);
    expect(s.events, isTrue);
    expect(s.claude, isFalse);
    expect(s.status, RequestStatus.initial);
  });

  blocTest<NotificationPrefsCubit, NotificationPrefsState>(
    'init shows the saved switches',
    build: build,
    setUp: () => when(get.call).thenAnswer((_) async => const Success(saved)),
    act: (c) => c.init(),
    expect: () => [
      const NotificationPrefsState(status: RequestStatus.success, prefs: saved),
    ],
  );

  blocTest<NotificationPrefsCubit, NotificationPrefsState>(
    'init keeps the defaults when they cannot be read',
    build: build,
    setUp: () => when(get.call).thenAnswer((_) async => const Error(failure)),
    act: (c) => c.init(),
    expect: () => [
      const NotificationPrefsState(
        status: RequestStatus.failure,
        failure: failure,
      ),
    ],
  );

  blocTest<NotificationPrefsCubit, NotificationPrefsState>(
    'set shows the switch at once and saves all three',
    build: build,
    act: (c) => c.set(claude: true),
    expect: () => [
      const NotificationPrefsState(prefs: NotificationPrefs(claude: true)),
    ],
    verify: (_) =>
        verify(() => save(const NotificationPrefs(claude: true))).called(1),
  );

  blocTest<NotificationPrefsCubit, NotificationPrefsState>(
    'a failed save puts the switch back and records the save failure',
    build: build,
    setUp: () =>
        when(() => save(any())).thenAnswer((_) async => const Error(failure)),
    act: (c) => c.set(charges: false),
    expect: () => [
      const NotificationPrefsState(prefs: NotificationPrefs(charges: false)),
      const NotificationPrefsState(saveFailure: failure),
    ],
  );

  blocTest<NotificationPrefsCubit, NotificationPrefsState>(
    'a failed save does not undo a newer change made meanwhile',
    build: build,
    setUp: () {
      var calls = 0;
      when(() => save(any())).thenAnswer((_) async {
        calls++;
        if (calls == 1) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
          return const Error(failure);
        }
        return const Success(unit);
      });
    },
    act: (c) async {
      final first = c.set(charges: false);
      await c.set(claude: true);
      await first;
    },
    verify: (c) {
      expect(
        c.state.prefs,
        const NotificationPrefs(charges: false, claude: true),
      );
      expect(c.state.saveFailure, failure);
    },
  );

  blocTest<NotificationPrefsCubit, NotificationPrefsState>(
    'a second failed save is recorded again',
    build: build,
    setUp: () =>
        when(() => save(any())).thenAnswer((_) async => const Error(failure)),
    act: (c) async {
      await c.set(charges: false);
      await c.set(charges: false);
    },
    expect: () => [
      const NotificationPrefsState(prefs: NotificationPrefs(charges: false)),
      const NotificationPrefsState(saveFailure: failure),
      const NotificationPrefsState(prefs: NotificationPrefs(charges: false)),
      const NotificationPrefsState(saveFailure: failure),
    ],
  );

  blocTest<NotificationPrefsCubit, NotificationPrefsState>(
    'a failed read does not count as a failed save',
    build: build,
    setUp: () => when(get.call).thenAnswer((_) async => const Error(failure)),
    act: (c) => c.init(),
    verify: (c) => expect(c.state.saveFailure, isNull),
  );
}
