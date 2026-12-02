// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/json_readers.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_profile.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_role.dart';

part 'me_dto.freezed.dart';
part 'me_dto.g.dart';

/// `GET /v1/me`
/// `{number, first_name, member_until, days_left, account_active, role,
/// locale, state?, email?}`. Visitors get `state: "visitor"`.
@Freezed(toJson: false)
abstract class MeDto with _$MeDto {
  const factory MeDto({
    @JsonKey(readValue: _readRole, fromJson: _parseRole)
    required MemberRole role,
    int? number,
    @JsonKey(name: 'first_name') String? firstName,
    @JsonKey(name: 'member_until', fromJson: readDate) DateTime? memberUntil,
    @JsonKey(name: 'account_active') @Default(true) bool accountActive,
    @JsonKey(name: 'email_domain', readValue: _readEmailDomain)
    String? emailDomain,
    String? name,

    /// The server's same-origin photo path, when the member has a photo.
    @JsonKey(name: 'photo', fromJson: _parsePhoto) String? photoUrl,
    @JsonKey(name: 'change_photo_url', fromJson: _parseHttps)
    String? changePhotoUrl,
  }) = _MeDto;

  const MeDto._();

  factory MeDto.fromJson(Map<String, dynamic> json) => _$MeDtoFromJson(json);

  /// [devicePhoto] is the phone's own Google photo (Firebase `photoURL`); the
  /// web uses the server's same-origin copy, which needs the IAP cookie.
  MemberProfile toDomain({String? apiOrigin, String? devicePhoto}) =>
      MemberProfile(
        firstName: firstName ?? '',
        role: role,
        emailDomain: emailDomain ?? '',
        memberNumber: number,
        fullName: name,
        photoUrl:
            devicePhoto ??
            (photoUrl == null
                ? null
                : apiOrigin == null
                ? photoUrl
                : '$apiOrigin$photoUrl'),
        changePhotoUrl:
            changePhotoUrl ?? 'https://myaccount.google.com/personal-info',
      );
}

/// `visitor` when `state` or `role` says so, else the role.
Object? _readRole(Map<dynamic, dynamic> json, String _) {
  final state = json['state'] as String?;
  final role = json['role'] as String?;
  return state == 'visitor' || role == 'visitor' ? 'visitor' : role;
}

MemberRole _parseRole(Object? raw) => switch (raw) {
  'visitor' => MemberRole.visitor,
  'junta' => MemberRole.junta,
  _ => MemberRole.socio,
};

/// `email_domain`, else the domain of `email`.
Object? _readEmailDomain(Map<dynamic, dynamic> json, String key) {
  final email = json['email'] as String?;
  return json[key] as String? ??
      (email != null && email.contains('@') ? email.split('@').last : null);
}

/// `photo: {url, has_photo}`: only a same-origin API path is accepted.
String? _parsePhoto(Object? raw) {
  if (raw is! Map || raw['has_photo'] != true) return null;
  final url = raw['url'];
  return url is String && url.startsWith('/api/v1/me/photo') ? url : null;
}

String? _parseHttps(Object? raw) =>
    raw is String && raw.startsWith('https://') ? raw : null;
