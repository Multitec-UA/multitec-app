// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EventDto _$EventDtoFromJson(Map<String, dynamic> json) => _EventDto(
  id: json['id'] as String,
  title: json['title'] as String,
  startsAt: json['starts_at'] as String,
  endsAt: readDate(json['ends_at']),
  allDay: _readBool(json['all_day']),
  datePrecision: readString(json['date_precision']),
  tentative: json['tentative'] as bool? ?? false,
  category: readString(json['category']),
  location: json['location'] as String?,
  summary: json['summary'] as String?,
  imageUrl: readUri(json['image_url']),
  signupUrl: readUri(json['signup_url']),
  free: json['free'] as bool? ?? false,
  attending: json['attending'] as bool? ?? false,
  attendeesCount: _readCount(json['attendees_count']),
);
