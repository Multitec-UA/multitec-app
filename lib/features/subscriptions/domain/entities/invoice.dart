import 'package:freezed_annotation/freezed_annotation.dart';

part 'invoice.freezed.dart';

@freezed
abstract class Invoice with _$Invoice {
  const factory Invoice({
    required String id,
    required DateTime issuedAt,
    required int amountCents,
    required String currency,
    @Default(true) bool paid,
    Uri? pdfUrl,
  }) = _Invoice;
}
