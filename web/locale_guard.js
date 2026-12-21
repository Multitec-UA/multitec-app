// Runs before Flutter starts (R2-1, M-13). Flutter's web engine builds an
// `Intl.Locale` from every entry of `navigator.languages`, and that throws on
// POSIX tags such as "C", "C.UTF-8" or "en-US@posix" (a browser started with
// LANG=C or no LANG). The throw stops the engine before the app runs, so the
// page stays blank. Keep only the tags the browser itself can parse; with
// none left, Spanish (the app's own language anyway).
(function () {
  'use strict';
  function valid(tag) {
    if (typeof tag !== 'string' || tag === '') return false;
    try {
      new Intl.Locale(tag);
      return true;
    } catch (e) {
      return false;
    }
  }
  var nav = window.navigator;
  var given = nav.languages && nav.languages.length
    ? Array.prototype.slice.call(nav.languages)
    : [nav.language];
  var kept = given.filter(valid);
  if (kept.length === given.length && valid(nav.language)) return;
  if (!kept.length) kept = ['es'];
  var frozen = Object.freeze(kept.slice());
  try {
    Object.defineProperty(nav, 'languages', {
      configurable: true,
      get: function () { return frozen; },
    });
    Object.defineProperty(nav, 'language', {
      configurable: true,
      get: function () { return frozen[0]; },
    });
  } catch (e) {
    // Nothing more can be done here; the app tries to start anyway.
  }
})();
