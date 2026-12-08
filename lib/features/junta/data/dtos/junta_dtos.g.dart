// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'junta_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_JuntaSummaryDto _$JuntaSummaryDtoFromJson(Map<String, dynamic> json) =>
    _JuntaSummaryDto(
      membersCount: json['members_count'] == null
          ? 0
          : readIntOrZero(json['members_count']),
      pendingApprovals: json['pending_approvals'] == null
          ? 0
          : readIntOrZero(json['pending_approvals']),
      renewalsDue: json['renewals_due'] == null
          ? 0
          : readIntOrZero(json['renewals_due']),
      seatsUsed: json['seats_used'] == null
          ? 0
          : readIntOrZero(json['seats_used']),
      seatsTotal: json['seats_total'] == null
          ? 0
          : readIntOrZero(json['seats_total']),
    );

_PendingApprovalDto _$PendingApprovalDtoFromJson(Map<String, dynamic> json) =>
    _PendingApprovalDto(
      id: json['id'] as String? ?? '',
      firstName: json['first_name'] as String? ?? '',
      paidHoursAgo: json['paid_hours_ago'] == null
          ? 0
          : readIntOrZero(json['paid_hours_ago']),
      hoursLeft: json['hours_left'] == null
          ? 0
          : readIntOrZero(json['hours_left']),
    );

_ServiceHealthDto _$ServiceHealthDtoFromJson(Map<String, dynamic> json) =>
    _ServiceHealthDto(
      name: json['name'] as String? ?? '',
      ok: json['ok'] as bool? ?? false,
    );
