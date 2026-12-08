import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_user_dto.freezed.dart';

/// The signed-in account as the auth provider describes it. Only the data
/// layer sees it: the domain asks whether someone is signed in.
@freezed
abstract class AuthUserDto with _$AuthUserDto {
  const factory AuthUserDto({
    required String id,
    required String name,
    required String email,
    String? photoUrl,
  }) = _AuthUserDto;
}
