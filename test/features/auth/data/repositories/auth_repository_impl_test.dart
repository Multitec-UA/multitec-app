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
