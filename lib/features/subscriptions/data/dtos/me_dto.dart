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
    );
  }

  final MemberRole role;
  final int? number;
  final String? firstName;
  final DateTime? memberUntil;
  final bool accountActive;
  final String? emailDomain;

  MemberProfile toDomain() => MemberProfile(
    firstName: firstName ?? '',
    role: role,
    emailDomain: emailDomain ?? '',
    memberNumber: number,
  );
}

DateTime? _date(Object? raw) => raw is String ? DateTime.tryParse(raw) : null;
