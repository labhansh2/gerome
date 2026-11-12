#!/usr/bin/env bash
# Build Chromium/Gerome on macOS after Chromium has already been bootstrapped.
# This script intentionally does not fetch Chromium.

set -euo pipefail
source "$(dirname "$0")/gerome-env.sh"

if [[ ! -d "$CHROMIUM_ROOT" ]]; then
  echo "Chromium source not found at: $CHROMIUM_ROOT" >&2
  echo "Set CHROMIUM_ROOT or run the Milestone 1 bootstrap manually first." >&2
  exit 1
fi

if ! command -v gn >/dev/null 2>&1; then
  echo "gn not found. Ensure depot_tools is installed and on PATH." >&2
  echo "Expected DEPOT_TOOLS: $DEPOT_TOOLS" >&2
  exit 1
fi

if ! command -v autoninja >/dev/null 2>&1; then
  echo "autoninja not found. Ensure depot_tools is installed and on PATH." >&2
  echo "Expected DEPOT_TOOLS: $DEPOT_TOOLS" >&2
  exit 1
fi

cd "$CHROMIUM_ROOT"

echo "Chromium root: $CHROMIUM_ROOT"
echo "Build dir: $GEROME_BUILD_DIR"

if [[ -n "${GN_ARGS:-}" ]]; then
  echo "GN args override: $GN_ARGS"
  gn gen "$GEROME_BUILD_DIR" --args="$GN_ARGS"
elif [[ -f "$GEROME_BUILD_DIR/args.gn" ]]; then
  echo "Preserving existing $GEROME_BUILD_DIR/args.gn"
  gn gen "$GEROME_BUILD_DIR"
else
  GN_ARGS='is_debug=false symbol_level=1'
  echo "Initial GN args: $GN_ARGS"
  gn gen "$GEROME_BUILD_DIR" --args="$GN_ARGS"
fi

autoninja -C "$GEROME_BUILD_DIR" chrome
