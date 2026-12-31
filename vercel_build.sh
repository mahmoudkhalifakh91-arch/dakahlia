#!/usr/bin/env bash
# يُشغَّل على خوادم Vercel: ينزّل Flutter ثم يبني نسخة الويب
set -euo pipefail

FLUTTER_VERSION="3.50.0"
FLUTTER_DIR="/tmp/flutter-$FLUTTER_VERSION"

if [ ! -x "$FLUTTER_DIR/bin/flutter" ]; then
  git clone --depth 1 --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter.git "$FLUTTER_DIR"
fi
git config --global --add safe.directory "$FLUTTER_DIR"
export PATH="$FLUTTER_DIR/bin:$PATH"

flutter config --enable-web --no-analytics
flutter pub get
flutter build web --release
