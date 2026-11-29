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

# ---- 2. Python runtime ----------------------------------------------------
FROM python:3.12-slim
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    STATIC_DIR=/srv/web \
    PORT=8080
RUN useradd --system --uid 10001 --no-create-home --shell /usr/sbin/nologin app
WORKDIR /srv
COPY server/requirements.txt /srv/requirements.txt
RUN pip install --no-cache-dir -r /srv/requirements.txt
COPY server/app /srv/app
COPY --from=web /app/build/web /srv/web
USER 10001
EXPOSE 8080
CMD ["sh", "-c", "exec uvicorn --factory app.main:factory --host 0.0.0.0 --port ${PORT} --no-server-header"]
