"""The Flutter web build at `/`, with an SPA fallback and honest caching."""

from __future__ import annotations

import re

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


def cache_header(path: str) -> str:
    name = path.rsplit("/", 1)[-1] or "index.html"
    if name in NO_CACHE:
        return "no-cache"
    if HASHED.search(name):
        return "public, max-age=31536000, immutable"
    # Assets without a hash in the name (Flutter keeps fixed names): short
    # cache, then revalidate with the ETag.
    return "public, max-age=300, must-revalidate"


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
        response.headers["Cache-Control"] = cache_header(path)
        return response
