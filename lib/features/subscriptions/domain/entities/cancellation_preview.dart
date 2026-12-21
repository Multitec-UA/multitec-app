import 'package:freezed_annotation/freezed_annotation.dart';

part 'cancellation_preview.freezed.dart';

/// Things a member has because of the fee.
enum MembershipBenefit {
  memberAccess,
  workspaceAccount,
  driveFiles,
  events,
  claudeSeat,
}

/// What cancelling does, shown before the member confirms.
@freezed
abstract class CancellationPreview with _$CancellationPreview {
  const factory CancellationPreview({
    required DateTime accessUntil,

    /// Kept until [accessUntil].
    required List<MembershipBenefit> kept,

    /// Gone after [accessUntil].
    required List<MembershipBenefit> lost,

    /// Not touched by this cancellation (the Claude seat is a separate
    /// subscription).
    @Default(<MembershipBenefit>[]) List<MembershipBenefit> unaffected,
  }) = _CancellationPreview;
}
