// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cancel_info_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CancelInfoDto _$CancelInfoDtoFromJson(Map<String, dynamic> json) =>
    _CancelInfoDto(
      accessUntil: _parseAccessUntil(json['access_until']),
      kept: json['kept'] == null ? const <String>[] : _parseNames(json['kept']),
      lost: json['lost'] == null ? const <String>[] : _parseNames(json['lost']),
      unaffected: json['unaffected'] == null
          ? const <String>[]
          : _parseNames(json['unaffected']),
    );
