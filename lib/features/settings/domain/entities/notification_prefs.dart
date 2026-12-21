import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_prefs.freezed.dart';

/// The three notification switches of Yo. Phase B sends them to
/// `PUT /v1/me/prefs`; for now they stay on the device.
@freezed
abstract class NotificationPrefs with _$NotificationPrefs {
  const factory NotificationPrefs({
    @Default(true) bool charges,
    @Default(true) bool events,
    @Default(false) bool claude,
  }) = _NotificationPrefs;
}
