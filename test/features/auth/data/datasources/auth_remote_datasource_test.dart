import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/core/exceptions/app_exception.dart';
import 'package:multitec_app/features/auth/data/datasources/auth_remote_datasource.dart';

class _MockAuth extends Mock implements FirebaseAuth {}

class _MockCredential extends Mock implements UserCredential {}

class _MockUser extends Mock implements User {}

void main() {
  late _MockAuth auth;
  late AuthRemoteDataSource source;

  setUpAll(() => registerFallbackValue(GoogleAuthProvider()));

  setUp(() {
    // The Firebase plugin is injected: no platform channel in this test.
    auth = _MockAuth();
    source = AuthRemoteDataSource(firebaseAuth: auth);
    when(() => auth.signOut()).thenAnswer((_) async {});
  });

  UserCredential credentialFor(String email) {
    final user = _MockUser();
    when(() => user.email).thenReturn(email);
    final cred = _MockCredential();
    when(() => cred.user).thenReturn(user);
    return cred;
  }

  void signInAs(String email) {
    final cred = credentialFor(email);
    when(() => auth.signInWithProvider(any())).thenAnswer((_) async => cred);
  }

  test('a club account stays signed in', () async {
    signInAs('Ana@MultitecUA.com');

    await source.signInWithGoogle();

    verifyNever(() => auth.signOut());
  });

  test('any other account is signed out and refused', () async {
    signInAs('ana@gmail.com');

    await expectLater(
      source.signInWithGoogle(),
      throwsA(isA<AuthDomainNotAllowedException>()),
    );
    verify(() => auth.signOut()).called(1);
  });

  test('signs in with a popup only on the web', () {
    expect(source.signsInWithPopup, isFalse);
    expect(
      AuthRemoteDataSource(firebaseAuth: auth, isWeb: true).signsInWithPopup,
      isTrue,
    );
  });

  group('popup', () {
    test('a club account stays signed in', () async {
      final cred = credentialFor('ana@multitecua.com');
      when(() => auth.signInWithPopup(any())).thenAnswer((_) async => cred);

      await source.signInWithGooglePopup();

      verifyNever(() => auth.signOut());
      verifyNever(() => auth.signInWithRedirect(any()));
    });

    test('any other account is signed out and the refusal is thrown', () async {
      final cred = credentialFor('ana@gmail.com');
      when(() => auth.signInWithPopup(any())).thenAnswer((_) async => cred);

      await expectLater(
        source.signInWithGooglePopup(),
        throwsA(isA<AuthDomainNotAllowedException>()),
      );
      verify(() => auth.signOut()).called(1);
      verifyNever(() => auth.signInWithRedirect(any()));
    });

    test('a popup that fails is thrown, not caught', () async {
      when(
        () => auth.signInWithPopup(any()),
      ).thenAnswer((_) async => throw StateError('popup blocked'));

      await expectLater(source.signInWithGooglePopup(), throwsStateError);
      verifyNever(() => auth.signInWithRedirect(any()));
    });
  });

  test('redirect hands the Google provider to Firebase', () async {
    when(() => auth.signInWithRedirect(any())).thenAnswer((_) async {});

    await source.signInWithGoogleRedirect();

    verify(
      () => auth.signInWithRedirect(any(that: isA<GoogleAuthProvider>())),
    ).called(1);
  });
}
