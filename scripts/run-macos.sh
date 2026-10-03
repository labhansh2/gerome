#!/usr/bin/env bash
# Run the locally built Chromium/Gerome macOS app.

set -euo pipefail
source "$(dirname "$0")/gerome-env.sh"

APP_PATH="${GEROME_APP_PATH:-$CHROMIUM_ROOT/$GEROME_BUILD_DIR/Chromium.app}"

if [[ ! -d "$APP_PATH" ]]; then
  echo "App bundle not found at: $APP_PATH" >&2
  echo "Build first, or set GEROME_APP_PATH." >&2
  exit 1
fi

open "$APP_PATH"
