#!/usr/bin/env bash
# Shared environment defaults for Gerome Chromium work.
# Source this file from other scripts; do not execute directly.

set -euo pipefail

export GEROME_ROOT="${GEROME_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
export CHROMIUM_ROOT="${CHROMIUM_ROOT:-$HOME/chromium/src}"
export DEPOT_TOOLS="${DEPOT_TOOLS:-$HOME/chromium/depot_tools}"
export GEROME_BUILD_DIR="${GEROME_BUILD_DIR:-out/Gerome}"

if [[ -d "$DEPOT_TOOLS" ]]; then
  export PATH="$DEPOT_TOOLS:$PATH"
fi
