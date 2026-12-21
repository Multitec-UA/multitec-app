import 'package:freezed_annotation/freezed_annotation.dart';

part 'cloud_app.freezed.dart';

enum CloudAppStatus { running, deploying, stopped, failed }

/// An app a member deployed with Autodespliegue.
@freezed
abstract class CloudApp with _$CloudApp {
  const factory CloudApp({
    required String name,
    required Uri url,
    required CloudAppStatus status,
    @Default(0) double quotaUsed,
  }) = _CloudApp;
}
