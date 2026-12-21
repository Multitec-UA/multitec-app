/// [s] in lower case without acute or grave accents nor diaeresis, so a
/// search ignores them ("ultimo" finds "Último"). The ñ stays.
String foldAccents(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('[áà]'), 'a')
    .replaceAll(RegExp('[éè]'), 'e')
    .replaceAll(RegExp('[íì]'), 'i')
    .replaceAll(RegExp('[óò]'), 'o')
    .replaceAll(RegExp('[úùü]'), 'u');
