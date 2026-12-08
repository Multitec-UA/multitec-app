import 'package:freezed_annotation/freezed_annotation.dart' show immutable;
import 'package:multitec_app/features/subscriptions/domain/entities/member_role.dart';

/// The member as the app shows them: names, number, e-mail domain and the
/// Google profile photo (S-10). The app never needs the rest.
@immutable
class MemberProfile {
  const MemberProfile({
    required this.firstName,
    required this.role,
    required this.emailDomain,
    this.memberNumber,
    this.fullName,
    this.photoUrl,
    this.changePhotoUrl,
  });

  final String firstName;
  final MemberRole role;
  final String emailDomain;
  final int? memberNumber;

  /// Full name for the Yo card and the rail; falls back to [firstName].
  final String? fullName;

  /// The Google photo: same-origin `/api/v1/me/photo?v=...` on the web,
  /// Firebase `photoURL` on the phone, `asset:` in the demo. Null: draw the
  /// silhouette.
  final String? photoUrl;

  /// Google's own page where the photo is changed ("Cambiar foto").
  final String? changePhotoUrl;

  String get displayName =>
      (fullName?.trim().isNotEmpty ?? false) ? fullName!.trim() : firstName;

  MemberProfile copyWith({
    String? firstName,
    MemberRole? role,
    String? emailDomain,
    int? memberNumber,
    String? fullName,
    String? photoUrl,
    String? changePhotoUrl,
  }) => MemberProfile(
    firstName: firstName ?? this.firstName,
    role: role ?? this.role,
    emailDomain: emailDomain ?? this.emailDomain,
    memberNumber: memberNumber ?? this.memberNumber,
    fullName: fullName ?? this.fullName,
    photoUrl: photoUrl ?? this.photoUrl,
    changePhotoUrl: changePhotoUrl ?? this.changePhotoUrl,
  );

  @override
  bool operator ==(Object other) =>
      other is MemberProfile &&
      other.firstName == firstName &&
      other.role == role &&
      other.emailDomain == emailDomain &&
      other.memberNumber == memberNumber &&
      other.fullName == fullName &&
      other.photoUrl == photoUrl &&
      other.changePhotoUrl == changePhotoUrl;

  @override
  int get hashCode => Object.hash(
    firstName,
    role,
    emailDomain,
    memberNumber,
    fullName,
    photoUrl,
    changePhotoUrl,
  );

  @override
  String toString() => 'MemberProfile(role: $role, number: $memberNumber)';
}
