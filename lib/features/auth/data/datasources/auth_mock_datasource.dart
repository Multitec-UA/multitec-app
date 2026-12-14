import 'dart:async';
import 'package:multitec_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:multitec_app/features/auth/data/dtos/auth_user_dto.dart';

/// The demo build: one member, always signed in.
class AuthMockDataSource implements AuthRemoteDataSource {
  AuthMockDataSource();

  static const _user = AuthUserDto(
    id: 'mock_user_123',
    name: 'Usuario Mock',
    email: 'mock@example.com',
    photoUrl: 'https://via.placeholder.com/150',
  );

  /// The demo signs in the same way on every platform.
  @override
  bool get signsInWithPopup => false;

  @override
  Future<void> signInWithGoogle() async {
    await Future<void>.delayed(const Duration(seconds: 2));
  }

  @override
  Future<void> signInWithGooglePopup() => signInWithGoogle();

  @override
  Future<void> signInWithGoogleRedirect() => signInWithGoogle();

  @override
  Future<void> signOut() async {
    await Future<void>.delayed(const Duration(seconds: 1));
  }

  @override
  AuthUserDto? currentUser() => _user;

  @override
  Stream<AuthUserDto?> userChanges() {
    // The mock user stays signed in: no event ever signs it out.
    return const Stream<AuthUserDto?>.empty();
  }

  @override
  Stream<String?> idTokenChanges() {
    // Emit a mock token once
    return Stream<String?>.value('mock-id-token');
  }

  @override
  Future<String?> getIdTokenOnce({bool forceRefresh = false}) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    return 'mock-id-token';
  }

  @override
  String? devicePhoto() => _user.photoUrl;
}
