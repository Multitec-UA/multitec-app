import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _load(String lang) =>
    json.decode(File('lib/core/l10n/arb/app_$lang.arb').readAsStringSync())
        as Map<String, dynamic>;

/// Message keys only: `@key` metadata and `@@locale` are not messages.
Set<String> _keys(Map<String, dynamic> arb) =>
    arb.keys.where((k) => !k.startsWith('@')).toSet();

/// `{name}` placeholders used by a message. Names start in lower case; plural
/// bodies such as `{Hoy}` or `{1 día}` are text, not placeholders.
Set<String> _placeholders(String message) {
  final names = <String>{};
  for (final m in RegExp(r'\{([a-z]\w*)(?:,|\})').allMatches(message)) {
    names.add(m.group(1)!);
  }
  return names;
}

/// Copy written before the first-person-plural rule (2026-09-11); rewrite
/// these in Spanish and drop them from the list.
const _legacyFirstPersonPlural = {'privacyPolicyPrefix'};

void main() {
  final es = _load('es');
  final en = _load('en');

  test('es and en have exactly the same message keys', () {
    final onlyEs = _keys(es).difference(_keys(en));
    final onlyEn = _keys(en).difference(_keys(es));
    expect(onlyEs, isEmpty, reason: 'Keys only in app_es.arb: $onlyEs');
    expect(onlyEn, isEmpty, reason: 'Keys only in app_en.arb: $onlyEn');
  });

  test('both languages use the same placeholders in every message', () {
    for (final key in _keys(es).intersection(_keys(en))) {
      expect(
        _placeholders(es[key] as String),
        _placeholders(en[key] as String),
        reason: 'Placeholders differ for "$key"',
      );
    }
  });

  test('no message is empty', () {
    for (final arb in [es, en]) {
      for (final key in _keys(arb)) {
        expect((arb[key] as String).trim(), isNotEmpty, reason: key);
      }
    }
  });

  test('Spanish copy has no long dash and no first person plural', () {
    final banned = RegExp(
      r'—|\b(nosotros|nosotras|nuestro|nuestra|nuestros|nuestras|hemos|somos|estamos|podemos|queremos|tenemos|vamos)\b',
      caseSensitive: false,
    );
    for (final key in _keys(es).difference(_legacyFirstPersonPlural)) {
      final text = es[key] as String;
      expect(banned.hasMatch(text), isFalse, reason: '"$key": $text');
    }
  });

  test('English copy has no long dash', () {
    for (final key in _keys(en)) {
      expect((en[key] as String).contains('—'), isFalse, reason: key);
    }
  });
}
