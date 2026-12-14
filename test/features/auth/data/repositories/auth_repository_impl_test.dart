import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:multitec_app/features/auth/data/dtos/auth_user_dto.dart';
import 'package:multitec_app/features/auth/data/repositories/auth_repository_impl.dart';

class _MockDataSource extends Mock implements AuthRemoteDataSource {}

class _MockFirebaseAuth extends Mock implements FirebaseAuth {}

class _MockCredential extends Mock implements UserCredential {}

class _MockUser extends Mock implements User {}

/// What the web's Google popup answers.
enum _Popup { clubAccount, otherDomain, noEmail, firebaseError, otherError }

void main() {
  late _MockDataSource source;
  late AuthRepositoryImpl repo;

  const user = AuthUserDto(id: 'u1', name: 'Ana', email: 'ana@multitecua.com');

  setUp(() {
    source = _MockDataSource();
    repo = AuthRepositoryImpl(source);
  });

  group('signInWithGoogle', () {
    test('on the web a popup that works opens no redirect', () async {
      when(() => source.signsInWithPopup).thenReturn(true);
      when(source.signInWithGooglePopup).thenAnswer((_) async {});

      final result = await repo.signInWithGoogle();

      expect(result.isSuccess(), isTrue);
      verify(source.signInWithGooglePopup).called(1);
      verifyNever(source.signInWithGoogleRedirect);
      verifyNever(source.signInWithGoogle);
    });

    test('on the web a popup that fails falls back to the redirect', () async {
      when(() => source.signsInWithPopup).thenReturn(true);
      when(
        source.signInWithGooglePopup,
      ).thenAnswer((_) async => throw StateError('popup blocked'));
      when(source.signInWithGoogleRedirect).thenAnswer((_) async {});

      final result = await repo.signInWithGoogle();

      expect(result.isSuccess(), isTrue);
      verifyInOrder([
        () => source.signInWithGooglePopup(),
        () => source.signInWithGoogleRedirect(),
      ]);
      verifyNever(source.signInWithGoogle);
    });

    test('a redirect that fails too is a failure', () async {
      when(() => source.signsInWithPopup).thenReturn(true);
      when(
        source.signInWithGooglePopup,
      ).thenAnswer((_) async => throw StateError('popup blocked'));
      when(
        source.signInWithGoogleRedirect,
      ).thenAnswer((_) async => throw TimeoutException('no network'));

      final result = await repo.signInWithGoogle();

      expect(result.tryGetError(), isA<TimeoutFailure>());
    });

    test('off the web it signs in with the provider only', () async {
      when(() => source.signsInWithPopup).thenReturn(false);
      when(source.signInWithGoogle).thenAnswer((_) async {});

      final result = await repo.signInWithGoogle();

      expect(result.isSuccess(), isTrue);
      verifyNever(source.signInWithGooglePopup);
      verifyNever(source.signInWithGoogleRedirect);
    });
  });

  // The real datasource on a mocked Firebase, with the web's popup path
  // chosen through `isWeb`, so the fallback runs on the VM.
  group('signInWithGoogle through Firebase', () {
    late _MockFirebaseAuth firebase;
    late List<String> calls;

    setUpAll(() => registerFallbackValue(GoogleAuthProvider()));

    UserCredential signedInAs(String email) {
      final user = _MockUser();
      when(() => user.email).thenReturn(email);
      final cred = _MockCredential();
      when(() => cred.user).thenReturn(user);
      return cred;
    }

    setUp(() {
      firebase = _MockFirebaseAuth();
      calls = [];
      when(firebase.signOut).thenAnswer((_) async => calls.add('signOut'));
    });

    void redirectAnswers({required bool fails}) {
      when(() => firebase.signInWithRedirect(any())).thenAnswer((_) async {
        calls.add('redirect');
        if (fails) throw FirebaseAuthException(code: 'redirect-failed');
      });
    }

    void popupAnswers(_Popup popup) {
      when(() => firebase.signInWithPopup(any())).thenAnswer((_) async {
        calls.add('popup');
        return switch (popup) {
          _Popup.clubAccount => signedInAs('ana@multitecua.com'),
          _Popup.otherDomain => signedInAs('ana@gmail.com'),
          _Popup.noEmail => signedInAs(''),
          _Popup.firebaseError => throw FirebaseAuthException(
            code: 'popup-blocked',
          ),
          _Popup.otherError => throw StateError('popup closed'),
        };
      });
    }

    AuthRepositoryImpl onWeb() => AuthRepositoryImpl(
      AuthRemoteDataSource(firebaseAuth: firebase, isWeb: true),
    );

    for (final redirectFails in [false, true]) {
      final redirect = redirectFails ? 'a failing' : 'a working';

      test('web, club account in the popup: no redirect ($redirect one '
          'unused)', () async {
        popupAnswers(_Popup.clubAccount);
        redirectAnswers(fails: redirectFails);

        final result = await onWeb().signInWithGoogle();

        expect(result.isSuccess(), isTrue);
        expect(calls, ['popup']);
        verifyNever(() => firebase.signInWithProvider(any()));
      });

      for (final popup in [_Popup.otherDomain, _Popup.noEmail]) {
        test('web, ${popup.name} in the popup: signs out, then $redirect '
            'redirect decides', () async {
          popupAnswers(popup);
          redirectAnswers(fails: redirectFails);

          final result = await onWeb().signInWithGoogle();

          expect(calls, ['popup', 'signOut', 'redirect']);
          expect(result.isError(), redirectFails);
        });
      }

      for (final popup in [_Popup.firebaseError, _Popup.otherError]) {
        test('web, ${popup.name} from the popup: $redirect redirect '
            'decides', () async {
          popupAnswers(popup);
          redirectAnswers(fails: redirectFails);

          final result = await onWeb().signInWithGoogle();

          expect(calls, ['popup', 'redirect']);
          expect(result.isError(), redirectFails);
          verifyNever(() => firebase.signInWithProvider(any()));
        });
      }
    }

    test('off the web an account of another domain is signed out and '
        'refused, with no popup or redirect', () async {
      when(
        () => firebase.signInWithProvider(any()),
      ).thenAnswer((_) async => signedInAs('ana@gmail.com'));

      final result = await AuthRepositoryImpl(
        AuthRemoteDataSource(firebaseAuth: firebase, isWeb: false),
      ).signInWithGoogle();

      expect(
        result.tryGetError(),
        isA<AppFailure>().having((f) => f.code, 'code', 'domain-not-allowed'),
      );
      expect(calls, ['signOut']);
      verifyNever(() => firebase.signInWithPopup(any()));
      verifyNever(() => firebase.signInWithRedirect(any()));
    });
  });

  group('idToken', () {
    test('hands back the provider token as a success', () async {
      when(
        () => source.getIdTokenOnce(forceRefresh: true),
      ).thenAnswer((_) async => 'tok-1');
      final result = await repo.idToken(forceRefresh: true);
      expect(result.tryGetSuccess(), 'tok-1');
    });

    test('signed out is a success with no token', () async {
      when(source.getIdTokenOnce).thenAnswer((_) async => null);
      final result = await repo.idToken();
      expect(result.isSuccess(), isTrue);
      expect(result.tryGetSuccess(), isNull);
    });

    test('a provider that cannot be reached is a failure', () async {
      when(source.getIdTokenOnce).thenThrow(TimeoutException('no network'));
      final result = await repo.idToken();
      expect(result.tryGetError(), isA<TimeoutFailure>());
    });
  });

  test('signed in when the provider has an account', () {
    when(source.currentUser).thenReturn(user);
    expect(repo.isSignedIn, isTrue);
    when(source.currentUser).thenReturn(null);
    expect(repo.isSignedIn, isFalse);
  });

  test('signedInChanges follows the account stream', () async {
    when(
      source.userChanges,
    ).thenAnswer((_) => Stream.fromIterable([user, null]));
    expect(await repo.signedInChanges().toList(), [true, false]);
  });
}
