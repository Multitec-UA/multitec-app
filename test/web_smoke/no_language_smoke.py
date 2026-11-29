"""Smoke check: the web build starts whatever languages the browser reports.

R2-1 / M-13: Flutter's web engine throws `RangeError: Incorrect locale
information provided` on POSIX tags ("C", "en-US@posix") and the page stays
blank. `web/locale_guard.js` filters them out before Flutter starts. This
opens the built app with each case and fails if Flutter never attaches its
view or the page throws that error.

usage: python3 no_language_smoke.py http://127.0.0.1:8080/
Needs Playwright for Python with Chromium (CI installs it; locally the
mcr.microsoft.com/playwright/python image has it).
"""

import json
import sys

from playwright.sync_api import sync_playwright

CASES = {
    "posix": ["en-US@posix"],
    "C": ["C"],
    "C.UTF-8": ["C.UTF-8", "en"],
    "empty": [],
    "es-ES": ["es-ES", "es"],
}


def fake_languages(langs):
    first = json.dumps(langs[0] if langs else None)
    return (
        "Object.defineProperty(navigator, 'languages',"
        f" {{configurable: true, get: () => {json.dumps(langs)}}});"
        "Object.defineProperty(navigator, 'language',"
        f" {{configurable: true, get: () => {first}}});"
    )


def main(url):
    failed = []
    with sync_playwright() as p:
        browser = p.chromium.launch()
        for name, langs in CASES.items():
            ctx = browser.new_context()
            ctx.add_init_script(fake_languages(langs))
            page = ctx.new_page()
            errors = []
            page.on("pageerror", lambda e, errors=errors: errors.append(str(e)))
            page.goto(url)
            try:
                page.wait_for_selector("flutter-view", state="attached", timeout=30000)
                ok = True
            except Exception:
                ok = False
            locale_errors = [e for e in errors if "locale" in e.lower()]
            seen = page.evaluate("[navigator.languages, navigator.language]")
            status = "ok" if ok and not locale_errors else "BLANK"
            print(f"{name:8} {status:5} languages={seen} errors={locale_errors}")
            if status != "ok":
                failed.append(name)
            ctx.close()
        browser.close()
    if failed:
        print("FAILED:", ", ".join(failed))
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "http://127.0.0.1:8080/"))
