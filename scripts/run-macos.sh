#!/usr/bin/env bash
# Run the locally built Chromium/Gerome macOS app.

set -euo pipefail
source "$(dirname "$0")/gerome-env.sh"

if [[ -n "${GEROME_APP_PATH:-}" ]]; then
  APP_PATH="$GEROME_APP_PATH"
elif [[ -d "$CHROMIUM_ROOT/$GEROME_BUILD_DIR/Gerome.app" ]]; then
  APP_PATH="$CHROMIUM_ROOT/$GEROME_BUILD_DIR/Gerome.app"
else
  APP_PATH="$CHROMIUM_ROOT/$GEROME_BUILD_DIR/Chromium.app"
fi

if [[ ! -d "$APP_PATH" ]]; then
  echo "App bundle not found at: $APP_PATH" >&2
  echo "Build first, or set GEROME_APP_PATH." >&2
  exit 1
fi

open "$APP_PATH"
