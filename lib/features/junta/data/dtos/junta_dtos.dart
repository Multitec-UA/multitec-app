// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/core/network/json_readers.dart';
import 'package:multitec_app/features/junta/domain/entities/junta_summary.dart';
import 'package:multitec_app/features/junta/domain/entities/pending_approval.dart';

part 'junta_dtos.freezed.dart';
part 'junta_dtos.g.dart';

/// `GET /v1/junta/summary`: aggregates only. A count that is not a number
/// reads as 0.
@Freezed(toJson: false)
abstract class JuntaSummaryDto with _$JuntaSummaryDto {
  const factory JuntaSummaryDto({
    @JsonKey(name: 'members_count', fromJson: readIntOrZero)
    @Default(0)
    int membersCount,
    @JsonKey(name: 'pending_approvals', fromJson: readIntOrZero)
    @Default(0)
    int pendingApprovals,
    @JsonKey(name: 'renewals_due', fromJson: readIntOrZero)
    @Default(0)
    int renewalsDue,
    @JsonKey(name: 'seats_used', fromJson: readIntOrZero)
    @Default(0)
    int seatsUsed,
    @JsonKey(name: 'seats_total', fromJson: readIntOrZero)
    @Default(0)
    int seatsTotal,
  }) = _JuntaSummaryDto;

  const JuntaSummaryDto._();

  factory JuntaSummaryDto.fromJson(Map<String, dynamic> json) =>
      _$JuntaSummaryDtoFromJson(json);

  JuntaSummary toDomain() => JuntaSummary(
    membersCount: membersCount,
    pendingApprovals: pendingApprovals,
    renewalsDue: renewalsDue,
    seatsUsed: seatsUsed,
    seatsTotal: seatsTotal,
  );
}

/// One entry of `GET /v1/junta/approvals`.
@Freezed(toJson: false)
abstract class PendingApprovalDto with _$PendingApprovalDto {
  const factory PendingApprovalDto({
    @Default('') String id,
    @JsonKey(name: 'first_name') @Default('') String firstName,
    @JsonKey(name: 'paid_hours_ago', fromJson: readIntOrZero)
    @Default(0)
    int paidHoursAgo,
    @JsonKey(name: 'hours_left', fromJson: readIntOrZero)
    @Default(0)
    int hoursLeft,
  }) = _PendingApprovalDto;

  const PendingApprovalDto._();

  factory PendingApprovalDto.fromJson(Map<String, dynamic> json) =>
      _$PendingApprovalDtoFromJson(json);

  PendingApproval toDomain() => PendingApproval(
    id: id,
    firstName: firstName,
    paidHoursAgo: paidHoursAgo,
    hoursLeft: hoursLeft,
  );
}

/// One entry of `GET /v1/junta/services`.
@Freezed(toJson: false)
abstract class ServiceHealthDto with _$ServiceHealthDto {
  const factory ServiceHealthDto({
    @Default('') String name,
    @Default(false) bool ok,
  }) = _ServiceHealthDto;

  const ServiceHealthDto._();

  factory ServiceHealthDto.fromJson(Map<String, dynamic> json) =>
      _$ServiceHealthDtoFromJson(json);

  ServiceHealth toDomain() => ServiceHealth(name: name, ok: ok);
}
