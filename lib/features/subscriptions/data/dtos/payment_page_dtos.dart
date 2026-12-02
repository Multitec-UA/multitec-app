// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/claude_accounts_dto.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/json_readers.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';

part 'payment_page_dtos.freezed.dart';
part 'payment_page_dtos.g.dart';

/// `{url}`: a payment or billing page the member opens.
@Freezed(toJson: false)
abstract class PageUrlDto with _$PageUrlDto {
  const factory PageUrlDto({@JsonKey(fromJson: readString) String? url}) =
      _PageUrlDto;

  const PageUrlDto._();

  factory PageUrlDto.fromJson(Map<String, dynamic> json) =>
      _$PageUrlDtoFromJson(json);

  Uri toDomain() {
    final url = this.url;
    if (url == null || url.isEmpty) {
      throw const FormatException('Missing url in response');
    }
    return Uri.parse(url);
  }
}

/// The answer to a write that is usually done at once. When the server
/// cannot do it itself it answers `{action: "redirect", url}`: the member
/// finishes in that Stripe page.
@Freezed(toJson: false)
abstract class RedirectDto with _$RedirectDto {
  const factory RedirectDto({
    @JsonKey(fromJson: readString) String? action,
    @JsonKey(fromJson: readString) String? url,
  }) = _RedirectDto;

  const RedirectDto._();

  factory RedirectDto.fromJson(Map<String, dynamic> json) =>
      _$RedirectDtoFromJson(json);

  /// Any answer body; one that is not an object means "done".
  factory RedirectDto.fromData(Object? data) {
    final json = readObject(data);
    return json == null ? const RedirectDto() : RedirectDto.fromJson(json);
  }

  /// The Stripe page of a redirect answer, else null.
  Uri? toDomain() {
    if (action != 'redirect') return null;
    final url = this.url;
    if (url == null) throw const FormatException('Redirect without url');
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https') {
      throw const FormatException('Redirect to a non-https page');
    }
    return uri;
  }
}

/// `POST /v1/claude/seats` answer: `{checkout_url}`.
@Freezed(toJson: false)
abstract class CheckoutDto with _$CheckoutDto {
  const factory CheckoutDto({
    @JsonKey(name: 'checkout_url', fromJson: readString) String? checkoutUrl,
  }) = _CheckoutDto;

  const CheckoutDto._();

  factory CheckoutDto.fromJson(Map<String, dynamic> json) =>
      _$CheckoutDtoFromJson(json);

  static const seatsHost = 'claude.multitecua.com';

  /// The https checkout page, on the [tier] the member chose.
  Uri toDomain(ClaudeTier tier) {
    final url = checkoutUrl;
    final uri = url == null ? null : Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https') {
      throw const FormatException('Missing checkout_url');
    }
    return withSeatsTier(uri, tier);
  }

  /// The claude-seats page preselects the tier from `?tier=` (M-19). The
  /// server already adds it; an older server did not, so the app makes
  /// sure the member lands on the tier they chose. Other pages (a Stripe
  /// address, say) are left as they are.
  static Uri withSeatsTier(Uri uri, ClaudeTier tier) {
    if (uri.host != seatsHost || uri.queryParameters.containsKey('tier')) {
      return uri;
    }
    return uri.replace(
      queryParameters: {...uri.queryParameters, 'tier': claudeTierKey(tier)},
    );
  }
}
