import 'dart:async';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/guard.dart';
import 'package:multitec_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:multitec_app/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._authRemoteDataSource);

  final AuthRemoteDataSource _authRemoteDataSource;

  @override
  Future<Result<Unit, Failure>> signInWithGoogle() {
    return guardAsync<Unit>(() async {
      await _authRemoteDataSource.signInWithGoogle();
      return unit;
    }, hint: 'AuthRepository.signInWithGoogle');
  }

  @override
  Future<Result<Unit, Failure>> signOut() {
    return guardAsync<Unit>(() async {
      await _authRemoteDataSource.signOut();
      return unit;
    }, hint: 'AuthRepository.signOut');
  }

  @override
  bool get isSignedIn => _authRemoteDataSource.currentUser() != null;

  @override
  Stream<bool> signedInChanges() =>
      _authRemoteDataSource.userChanges().map((user) => user != null);

  @override
  Stream<String?> idTokenChanges() => _authRemoteDataSource.idTokenChanges();

  @override
  Future<Result<String?, Failure>> idToken({bool forceRefresh = false}) {
    return guardAsync<String?>(
      () => _authRemoteDataSource.getIdTokenOnce(forceRefresh: forceRefresh),
      hint: 'AuthRepository.idToken',
    );
  }
}
