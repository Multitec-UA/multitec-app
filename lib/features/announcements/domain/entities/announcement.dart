import 'package:freezed_annotation/freezed_annotation.dart';

part 'announcement.freezed.dart';

@freezed
abstract class Announcement with _$Announcement {
  const factory Announcement({
    required String id,
    required String title,
    required String summary,
    required DateTime publishedAt,
    Uri? url,

    /// Only for the board.
    @Default(false) bool boardOnly,
  }) = _Announcement;
}
