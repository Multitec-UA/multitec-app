import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/utils/fold_accents.dart';

void main() {
  test('lower case without acute or grave accents nor diaeresis', () {
    expect(foldAccents('ÁRBOL Último'), 'arbol ultimo');
    expect(foldAccents('àèìòù áéíóú ü'), 'aeiou aeiou u');
    expect(foldAccents('Pingüino'), 'pinguino');
  });

  test('keeps ñ, as the Servicios search always did', () {
    expect(foldAccents('Año'), 'año');
  });
}
