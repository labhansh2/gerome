#!/usr/bin/env bash
# Stage the component-build runtime: Gerome.app plus its sibling dylibs.

set -euo pipefail
source "$(dirname "$0")/gerome-env.sh"

BUILD_ROOT="$CHROMIUM_ROOT/$GEROME_BUILD_DIR"
APP_PATH="$BUILD_ROOT/Gerome.app"
ARTIFACT_DIR="${1:-${RUNNER_TEMP:-$GEROME_ROOT}/gerome-artifacts}"
PACKAGE_NAME="gerome-macos-${GITHUB_SHA:-local}"
PACKAGE_DIR="$ARTIFACT_DIR/$PACKAGE_NAME"
ARCHIVE="$ARTIFACT_DIR/$PACKAGE_NAME.tar.gz"

if [[ ! -d "$APP_PATH" || ! -x "$APP_PATH/Contents/MacOS/Gerome" ]]; then
  echo "Gerome.app not found or missing executable at $APP_PATH" >&2
  exit 1
fi

mkdir -p "$ARTIFACT_DIR"
rm -rf "$PACKAGE_DIR" "$ARCHIVE"
mkdir -p "$PACKAGE_DIR"

ditto "$APP_PATH" "$PACKAGE_DIR/Gerome.app"
lib_count=0
for library in "$BUILD_ROOT"/*.dylib; do
  [[ -f "$library" ]] || continue
  cp -p "$library" "$PACKAGE_DIR/"
  lib_count=$((lib_count + 1))
done
if [[ "$lib_count" -eq 0 ]]; then
  echo "No component-build dylibs found in $BUILD_ROOT" >&2
  exit 1
fi

echo "Staged Gerome.app and $lib_count runtime dylibs."
"$PACKAGE_DIR/Gerome.app/Contents/MacOS/Gerome" --version

tar -czf "$ARCHIVE" -C "$ARTIFACT_DIR" "$PACKAGE_NAME"
echo "Runtime archive: $ARCHIVE"
ls -lh "$ARCHIVE"
