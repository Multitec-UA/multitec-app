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

  void signInAs(String email) {
    final user = _MockUser();
    when(() => user.email).thenReturn(email);
    final cred = _MockCredential();
    when(() => cred.user).thenReturn(user);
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
}
