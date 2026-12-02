import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/utils/mt_format.dart';

void main() {
  test('grouped numbers: a dot in Spanish, a comma in English', () {
    expect(MtFormatNumbers.grouped(const Locale('es'), 1329), '1.329');
    expect(MtFormatNumbers.grouped(const Locale('en'), 1329), '1,329');
    expect(MtFormatNumbers.grouped(const Locale('es'), 1234567), '1.234.567');
    expect(MtFormatNumbers.grouped(const Locale('en'), 240), '240');
  });
}
