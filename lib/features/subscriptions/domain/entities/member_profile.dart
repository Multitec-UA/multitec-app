import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_role.dart';

part 'member_profile.freezed.dart';

/// The member as the app shows them. Only the first name and the e-mail
/// domain are kept: the app never needs the rest.
@freezed
abstract class MemberProfile with _$MemberProfile {
  const factory MemberProfile({
    required String firstName,
    required MemberRole role,
    required String emailDomain,
    int? memberNumber,
  }) = _MemberProfile;
}
