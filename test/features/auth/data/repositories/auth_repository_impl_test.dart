import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:multitec_app/features/auth/data/dtos/auth_user_dto.dart';
import 'package:multitec_app/features/auth/data/repositories/auth_repository_impl.dart';

class _MockDataSource extends Mock implements AuthRemoteDataSource {}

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
