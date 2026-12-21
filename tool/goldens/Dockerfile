# The Linux toolchain that golden baselines are generated with. CI runs the
# test suite on Linux, and Flutter draws text slightly differently on each
# platform, so a baseline made on macOS fails there. tool/goldens/update.sh
# builds this image with the Flutter version from .fvmrc.
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
      curl xz-utils git ca-certificates unzip zip libglu1-mesa \
    && rm -rf /var/lib/apt/lists/*

ARG FLUTTER_VERSION
RUN test -n "$FLUTTER_VERSION" \
 && curl -fsSL -o /tmp/flutter.tar.xz \
      "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" \
 && tar -xJf /tmp/flutter.tar.xz -C /opt \
 && rm /tmp/flutter.tar.xz

ENV PATH=/opt/flutter/bin:/opt/flutter/bin/cache/dart-sdk/bin:$PATH
ENV PUB_CACHE=/pub-cache
RUN git config --global --add safe.directory '*' \
 && flutter config --no-analytics >/dev/null 2>&1 || true \
 && flutter --version
