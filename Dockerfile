# app.multitecua.com: one container with the Flutter web build at `/` and the
# member API at `/api/v1` (server/). Cloud Build runs a plain `docker build .`.

# ---- 1. Flutter web, production mode behind IAP ---------------------------
FROM ghcr.io/cirruslabs/flutter:stable AS web
WORKDIR /app
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get
COPY . .
# MT_WEB_IAP: same-origin /api, no Firebase, sign out through IAP.
# --no-web-resources-cdn: CanvasKit is served by this container, not gstatic.
RUN flutter build web --release \
      -t lib/main_web.dart \
      --dart-define=MT_WEB_IAP=true \
      --no-web-resources-cdn
# gzip copies next to every compressible file over 1 KB (server/app/static.py
# sends them with Content-Encoding: gzip): 11 MB first load becomes about 4 MB.
RUN find build/web -type f -size +1k \
      \( -name '*.js' -o -name '*.mjs' -o -name '*.wasm' -o -name '*.json' \
         -o -name '*.ttf' -o -name '*.otf' -o -name '*.html' -o -name '*.css' \
         -o -name '*.svg' -o -name '*.txt' -o -name '*.map' \) \
      -exec gzip -9 -k -n {} +

# ---- 2. Python runtime ----------------------------------------------------
FROM python:3.12-slim
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    STATIC_DIR=/srv/web \
    PORT=8080
# Debian security fixes newer than the base tag (e.g. OpenSSL 3.5.10 for
# CVE-2026-124709 and friends, 2026-12-08): the upstream image lags behind
# trixie-security, so upgrade what it already holds. Nothing new installed.
RUN apt-get update \
 && apt-get upgrade -y --no-install-recommends \
 && rm -rf /var/lib/apt/lists/*
RUN useradd --system --uid 10001 --no-create-home --shell /usr/sbin/nologin app
WORKDIR /srv
# Debian security fixes the base tag does not carry yet (vulnfix 6bfd0,
# 2026-12-08: OpenSSL 3.5.9 -> 3.5.10, QUIC and AES-GCM-SIV CVEs). Upgrades
# only the packages already installed; drop it when python:3.12-slim ships them.
RUN apt-get update \
 && apt-get install -y --no-install-recommends --only-upgrade \
      libssl3t64 openssl openssl-provider-legacy \
 && rm -rf /var/lib/apt/lists/*
COPY server/requirements.txt /srv/requirements.txt
# pip is not needed after this step: it leaves the image (smaller, and one
# tool less inside a container on the internet).
RUN pip install --no-cache-dir --root-user-action=ignore -r /srv/requirements.txt \
 && python -m pip uninstall -y -q --root-user-action=ignore pip
COPY server/app /srv/app
# Bytecode made at build time: the app runs as a user that cannot write
# /srv/app, so without this every cold start compiled it again in memory.
RUN python -m compileall -q /srv/app
COPY --from=web /app/build/web /srv/web
USER 10001
EXPOSE 8080
# --no-access-log: Cloud Run writes its own request log; uvicorn's copy only
# repeated it, with the query string (audit R2 security note 3), on the
# request's CPU time.
CMD ["sh", "-c", "exec uvicorn --factory app.main:factory --host 0.0.0.0 --port ${PORT} --no-server-header --no-access-log"]
