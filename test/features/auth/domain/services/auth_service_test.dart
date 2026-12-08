import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/network/token_source.dart';
import 'package:multitec_app/features/auth/domain/enums/authentication_status.dart';
import 'package:multitec_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:multitec_app/features/auth/domain/repositories/device_data_repository.dart';
import 'package:multitec_app/features/auth/domain/services/auth_service.dart';

/// The auth provider as the domain sees it: driven by the test.
class _FakeAuthRepository implements AuthRepository {
  @override
  bool isSignedIn = false;
  final signedIn = StreamController<bool>.broadcast();
  final tokens = StreamController<String?>.broadcast();
  String? nextToken = 'tok-1';
  bool fail = false;

  @override
  Stream<bool> signedInChanges() => signedIn.stream;

  @override
  Stream<String?> idTokenChanges() => tokens.stream;

  @override
  Future<Result<String?, Failure>> idToken({bool forceRefresh = false}) async {
    if (fail) return const Error(NetworkFailure(code: 'network_error'));
    return Success(nextToken);
  }

  @override
  Future<Result<Unit, Failure>> signInWithGoogle() async => const Success(unit);

  @override
  Future<Result<Unit, Failure>> signOut() async => const Success(unit);
}

/// Counts the cleanups; answers with [result].
class _FakeDeviceData implements DeviceDataRepository {
  int cleanups = 0;
  Result<Unit, Failure> result = const Success(unit);

  @override
  Future<Result<Unit, Failure>> clear() async {
    cleanups++;
    return result;
  }
}

void main() {
  late _FakeAuthRepository repo;
  late AuthService auth;

  setUp(() {
    repo = _FakeAuthRepository();
    auth = AuthService(repo);
  });

  tearDown(() => auth.dispose());

  test('starts unknown, then follows the current user', () async {
    expect(auth.status, AuthenticationStatus.unknown);
    repo.isSignedIn = true;
    await auth.initialize();
    expect(auth.status, AuthenticationStatus.authenticated);
    expect(auth.isAuthenticated, isTrue);
  });

  test('reacts to the repository stream and emits each change once', () async {
    await auth.initialize();
    final seen = <AuthenticationStatus>[];
    final sub = auth.statusChanges.listen(seen.add);

    repo.signedIn
      ..add(true)
      ..add(true)
      ..add(false);
    await Future<void>.delayed(Duration.zero);

    expect(seen, [
      AuthenticationStatus.authenticated,
      AuthenticationStatus.unauthenticated,
    ]);
    expect(auth.status, AuthenticationStatus.unauthenticated);
    await sub.cancel();
  });

  test('keeps the last token and forgets it on sign out', () async {
    repo.isSignedIn = true;
    await auth.initialize();
    repo.tokens.add('tok-9');
    await Future<void>.delayed(Duration.zero);
    expect(auth.token, 'tok-9');

    repo.signedIn.add(false);
    await Future<void>.delayed(Duration.zero);
    expect(auth.token, isNull);
  });

  test('freshToken falls back to the last token when the call fails', () async {
    expect(await auth.freshToken(), 'tok-1');
    repo.fail = true;
    expect(await auth.freshToken(), 'tok-1');
    expect(await auth.freshToken(forceRefresh: true), isNull);
  });

  test(
    'freshToken keeps the last token when signed out returns null',
    () async {
      expect(await auth.freshToken(), 'tok-1');
      repo.nextToken = null;
      expect(await auth.freshToken(), isNull);
      repo.fail = true;
      // A null answer is not a token to fall back to: the last one stays.
      expect(await auth.freshToken(), 'tok-1');
    },
  );

  test('is the token source of the API client', () {
    expect(auth, isA<TokenSource>());
  });

  group('the end of the session', () {
    late _FakeDeviceData deviceData;
    late AuthService withCleanup;

    setUp(() {
      deviceData = _FakeDeviceData();
      withCleanup = AuthService(repo, deviceData: deviceData);
    });

    tearDown(() => withCleanup.dispose());

    test('clears the device data; a sign in does not', () async {
      await withCleanup.initialize();

      repo.signedIn.add(true);
      await pumpEventQueue();
      expect(deviceData.cleanups, 0);
      expect(withCleanup.status, AuthenticationStatus.authenticated);

      repo.signedIn.add(false);
      await pumpEventQueue();
      expect(deviceData.cleanups, 1);
      expect(withCleanup.status, AuthenticationStatus.unauthenticated);
    });

    test('a cleanup that fails leaves the member signed out', () async {
      deviceData.result = const Error(GenericFailure(code: 'disk'));
      repo.isSignedIn = true;
      await withCleanup.initialize();

      repo.signedIn.add(false);
      await pumpEventQueue();

      expect(deviceData.cleanups, 1);
      expect(withCleanup.status, AuthenticationStatus.unauthenticated);
    });

    test('works without device data (the IAP web build)', () async {
      repo.isSignedIn = true;
      await auth.initialize();

      repo.signedIn.add(false);
      await pumpEventQueue();

      expect(auth.status, AuthenticationStatus.unauthenticated);
    });
  });
}
