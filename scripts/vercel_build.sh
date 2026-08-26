#!/usr/bin/env bash
# Install Flutter on the build machine (Vercel has no Flutter SDK), then build web.
set -euo pipefail

FLUTTER_DIR="${FLUTTER_DIR:-$HOME/flutter}"
CHANNEL="${FLUTTER_CHANNEL:-stable}"

if ! command -v flutter >/dev/null 2>&1; then
  git clone https://github.com/flutter/flutter.git \
    --depth 1 \
    --branch "$CHANNEL" \
    "$FLUTTER_DIR"
  export PATH="$FLUTTER_DIR/bin:$PATH"
fi

flutter config --no-analytics --enable-web
flutter pub get
# Bundle CanvasKit locally so CSP (script-src 'self') does not block gstatic CDN.
flutter build web --release --no-web-resources-cdn
