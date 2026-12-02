import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/core/exceptions/error_reporter.dart';
import 'package:multitec_app/features/auth/data/datasources/firebase_auth_datasource.dart';
import 'package:multitec_app/features/auth/domain/enums/autentication_status.dart';
import 'package:multitec_app/features/auth/domain/services/auth_service.dart';
import 'package:multitec_app/features/user/data/dtos/user_dto.dart';

class _User extends Mock implements firebase_auth.User {}

class _Reporter extends Mock implements ErrorReporter {}

class _Session implements FirebaseAuthDataSource {
  final changes = StreamController<firebase_auth.User?>.broadcast(sync: true);

  @override
  Stream<firebase_auth.User?> authStateChanges() => changes.stream;
  @override
  Stream<String?> idTokenChanges() => const Stream.empty();
  @override
  UserDTO? getCurrentUser() => null;
  @override
  Future<String?> getIdTokenOnce({bool forceRefresh = false}) async => null;
  @override
  Future<void> signInWithGoogle() async {}
  @override
  Future<void> signOut() async {}
}

void main() {
  late _Session session;

  setUp(() => session = _Session());

  test('the end of the session runs the cleanup; a sign in does not', () async {
    var cleanups = 0;
    final auth = AuthService(session, onSignedOut: () async => cleanups++);
    await auth.initialize();

    session.changes.add(_User());
    expect(cleanups, 0);
    expect(auth.status, AuthenticationStatus.authenticated);

    session.changes.add(null);
    expect(cleanups, 1);
    expect(auth.status, AuthenticationStatus.unauthenticated);
  });

  test('a cleanup that fails leaves the member signed out, no error', () async {
    final auth = AuthService(
      session,
      onSignedOut: () async => throw StateError('store is gone'),
    );
    await auth.initialize();

    session.changes.add(null);
    await pumpEventQueue();

    expect(auth.status, AuthenticationStatus.unauthenticated);
  });

  test('a cleanup that throws at once is contained too', () async {
    final auth = AuthService(
      session,
      onSignedOut: () => throw StateError('not registered'),
    );
    await auth.initialize();

    session.changes.add(null);
    await pumpEventQueue();

    expect(auth.status, AuthenticationStatus.unauthenticated);
  });

  test('a cleanup that fails is reported', () async {
    final reporter = _Reporter();
    final failure = StateError('store is gone');
    final auth = AuthService(
      session,
      onSignedOut: () async => throw failure,
      reporter: reporter,
    );
    await auth.initialize();

    session.changes.add(null);
    await pumpEventQueue();

    verify(
      () => reporter.report(
        failure,
        stackTrace: any(named: 'stackTrace'),
        hint: 'AuthService: cleanup after the session ended',
      ),
    ).called(1);
  });

  test('a cleanup that works reports nothing', () async {
    final reporter = _Reporter();
    final auth = AuthService(
      session,
      onSignedOut: () async {},
      reporter: reporter,
    );
    await auth.initialize();

    session.changes.add(null);
    await pumpEventQueue();

    verifyZeroInteractions(reporter);
  });

  test('works without a cleanup', () async {
    final auth = AuthService(session);
    await auth.initialize();

    session.changes.add(null);

    expect(auth.status, AuthenticationStatus.unauthenticated);
  });
}
