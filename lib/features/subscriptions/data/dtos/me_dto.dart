import 'package:multitec_app/features/subscriptions/domain/entities/member_profile.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_role.dart';

/// `GET /v1/me`
/// `{number, first_name, member_until, days_left, account_active, role,
/// locale, state?, email?}`. Visitors get `state: "visitor"`.
class MeDto {
  const MeDto({
    required this.role,
    this.number,
    this.firstName,
    this.memberUntil,
    this.accountActive = true,
    this.emailDomain,
    this.name,
    this.photoUrl,
    this.changePhotoUrl,
  });

  factory MeDto.fromJson(Map<String, dynamic> json) {
    final stateRaw = json['state'] as String?;
    final roleRaw = json['role'] as String?;
    final role = stateRaw == 'visitor' || roleRaw == 'visitor'
        ? MemberRole.visitor
        : switch (roleRaw) {
            'junta' => MemberRole.junta,
            _ => MemberRole.socio,
          };
    final email = json['email'] as String?;
    return MeDto(
      role: role,
      number: (json['number'] as num?)?.toInt(),
      firstName: json['first_name'] as String?,
      memberUntil: _date(json['member_until']),
      accountActive: json['account_active'] as bool? ?? true,
      emailDomain:
          json['email_domain'] as String? ??
          (email != null && email.contains('@') ? email.split('@').last : null),
      name: json['name'] as String?,
      photoUrl: _photo(json['photo']),
      changePhotoUrl: _https(json['change_photo_url']),
    );
  }

  final MemberRole role;
  final int? number;
  final String? firstName;
  final DateTime? memberUntil;
  final bool accountActive;
  final String? emailDomain;
  final String? name;

  /// The server's same-origin photo path, when the member has a photo.
  final String? photoUrl;
  final String? changePhotoUrl;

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

/// `photo: {url, has_photo}`: only a same-origin API path is accepted.
String? _photo(Object? raw) {
  if (raw is! Map || raw['has_photo'] != true) return null;
  final url = raw['url'];
  return url is String && url.startsWith('/api/v1/me/photo') ? url : null;
}

String? _https(Object? raw) =>
    raw is String && raw.startsWith('https://') ? raw : null;

DateTime? _date(Object? raw) => raw is String ? DateTime.tryParse(raw) : null;
