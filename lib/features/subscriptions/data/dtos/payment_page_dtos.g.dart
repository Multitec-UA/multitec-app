// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_page_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PageUrlDto _$PageUrlDtoFromJson(Map<String, dynamic> json) =>
    _PageUrlDto(url: readString(json['url']));

_RedirectDto _$RedirectDtoFromJson(Map<String, dynamic> json) => _RedirectDto(
  action: readString(json['action']),
  url: readString(json['url']),
);

_CheckoutDto _$CheckoutDtoFromJson(Map<String, dynamic> json) =>
    _CheckoutDto(checkoutUrl: readString(json['checkout_url']));
