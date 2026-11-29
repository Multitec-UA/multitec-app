import 'dart:js_interop';

@JS('window.location.hash')
external String get _hash;

/// The `#...` part of the address the app was opened with (`#/fee`), read
/// from the browser: `Uri.base` is the `<base href>` and has no fragment.
String locationHash() => _hash;
