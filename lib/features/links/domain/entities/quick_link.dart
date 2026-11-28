import 'package:freezed_annotation/freezed_annotation.dart';

part 'quick_link.freezed.dart';

enum QuickLinkCategory { community, learning, tools, events, board }

@freezed
abstract class QuickLink with _$QuickLink {
  const factory QuickLink({
    required String id,
    required String title,
    required Uri url,
    required QuickLinkCategory category,
    String? description,
    @Default(false) bool favourite,
  }) = _QuickLink;
}
