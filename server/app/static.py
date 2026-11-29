"""The Flutter web build at `/`, with an SPA fallback, honest caching and
gzip copies made at build time.

- Paths without a dot (`/fee/manage`, `/planes/cuota`) are app routes: they
  get index.html, and the Flutter router takes it from there.
- Missing files with an extension are a real 404.
- The Dockerfile writes `<file>.gz` next to every compressible file (js,
  wasm, json, ttf, otf, html, css, svg). When the browser accepts gzip the
  `.gz` copy is sent with `Content-Encoding: gzip`. Nothing is compressed per
  request, so the 5.7 MB CanvasKit costs no CPU at serve time.
"""

from __future__ import annotations

import re

from starlette.datastructures import Headers
from starlette.exceptions import HTTPException
from starlette.responses import Response
from starlette.staticfiles import StaticFiles
from starlette.types import Scope

# Files that name the current build: always revalidate.
NO_CACHE = {
    "index.html",
    "flutter_service_worker.js",
    "flutter_bootstrap.js",
    "version.json",
    "manifest.json",
    "main.dart.js",
    "flutter.js",
}
# A content hash in the file name, e.g. `main.3f9a1c2b.js`.
HASHED = re.compile(r"\.[0-9a-f]{8,}\.[a-z0-9]+$")
COMPRESSIBLE = re.compile(r"\.(js|mjs|wasm|json|ttf|otf|html|css|svg|txt|map)$", re.I)


def cache_header(path: str) -> str:
    name = path.rsplit("/", 1)[-1] or "index.html"
    if name in NO_CACHE:
        return "no-cache"
    if HASHED.search(name):
        return "public, max-age=31536000, immutable"
    # Assets without a hash in the name (Flutter keeps fixed names): short
    # cache, then revalidate with the ETag.
    return "public, max-age=300, must-revalidate"


def accepts_gzip(scope: Scope) -> bool:
    raw = Headers(scope=scope).get("accept-encoding", "")
    for part in raw.split(","):
        token, _, params = part.strip().partition(";")
        if token.strip().lower() in ("gzip", "*"):
            return params.replace(" ", "") not in ("q=0", "q=0.0", "q=0.00", "q=0.000")
    return False


class FlutterStatic(StaticFiles):
    def __init__(self, directory: str) -> None:
        super().__init__(directory=directory, html=True, check_dir=False)

    async def get_response(self, path: str, scope: Scope) -> Response:
        try:
            response = await super().get_response(path, scope)
        except HTTPException as exc:
            last = path.rsplit("/", 1)[-1]
            # Deep links like /planes/cuota load the app; missing files 404.
            if exc.status_code == 404 and "." not in last:
                response = await super().get_response("index.html", scope)
                path = "index.html"
            else:
                raise
        if response.status_code == 404 and "." not in path.rsplit("/", 1)[-1]:
            response = await super().get_response("index.html", scope)
            path = "index.html"
        if path in ("", "."):
            path = "index.html"
        elif path.endswith("/"):
            path += "index.html"
        if COMPRESSIBLE.search(path) and response.status_code in (200, 304):
            response = self._gzip_copy(path, scope, response)
        response.headers["Cache-Control"] = cache_header(path)
        return response

    def _gzip_copy(self, path: str, scope: Scope, plain: Response) -> Response:
        plain.headers["Vary"] = "Accept-Encoding"
        if not accepts_gzip(scope) or scope.get("method") not in ("GET", "HEAD"):
            return plain
        full, stat = self.lookup_path(path + ".gz")
        if stat is None:
            return plain
        media = plain.headers.get("content-type")
        gz = self.file_response(full, stat, scope)
        if media:
            gz.headers["Content-Type"] = media
        gz.headers["Content-Encoding"] = "gzip"
        gz.headers["Vary"] = "Accept-Encoding"
        return gz
