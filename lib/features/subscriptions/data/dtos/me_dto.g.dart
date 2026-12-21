// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MeDto _$MeDtoFromJson(Map<String, dynamic> json) => _MeDto(
  role: _parseRole(_readRole(json, 'role')),
  number: (json['number'] as num?)?.toInt(),
  firstName: json['first_name'] as String?,
  memberUntil: readDate(json['member_until']),
  accountActive: json['account_active'] as bool? ?? true,
  emailDomain: _readEmailDomain(json, 'email_domain') as String?,
  name: json['name'] as String?,
  photoUrl: _parsePhoto(json['photo']),
  changePhotoUrl: _parseHttps(json['change_photo_url']),
);
