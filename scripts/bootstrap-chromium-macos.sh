#!/usr/bin/env bash
# Prepare Chromium source checkout on macOS.
# This is the heavy step. Do not run casually: it downloads a very large source tree.

set -euo pipefail
source "$(dirname "$0")/gerome-env.sh"

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "Gerome's Chromium build target is macOS; bootstrap must run on a Mac host." >&2
  exit 1
fi

if [[ "$(basename "$CHROMIUM_ROOT")" != "src" ]]; then
  echo "CHROMIUM_ROOT must end in /src because 'fetch chromium' creates a src checkout." >&2
  echo "Current CHROMIUM_ROOT: $CHROMIUM_ROOT" >&2
  exit 1
fi

if [[ "${GEROME_I_UNDERSTAND_THIS_IS_HEAVY:-}" != "1" ]]; then
  cat >&2 <<'EOF'
Refusing to bootstrap Chromium automatically.

This step is intentionally gated because Chromium checkout/build setup can consume
hundreds of GB and a lot of time.

When ready, rerun with:

  GEROME_I_UNDERSTAND_THIS_IS_HEAVY=1 scripts/bootstrap-chromium-macos.sh

Expected locations:
  DEPOT_TOOLS=$HOME/chromium/depot_tools unless overridden
  CHROMIUM_ROOT=$HOME/chromium/src unless overridden

EOF
  exit 1
fi

mkdir -p "$(dirname "$DEPOT_TOOLS")"

if [[ ! -d "$DEPOT_TOOLS" ]]; then
  git clone https://chromium.googlesource.com/chromium/tools/depot_tools.git "$DEPOT_TOOLS"
fi

export PATH="$DEPOT_TOOLS:$PATH"

if [[ -d "$CHROMIUM_ROOT/.git" ]]; then
  echo "Chromium checkout already exists at $CHROMIUM_ROOT"
  cd "$CHROMIUM_ROOT"
  gclient sync
else
  cd "$(dirname "$CHROMIUM_ROOT")"
  fetch chromium
  cd "$CHROMIUM_ROOT"
fi

echo "Chromium bootstrap/sync complete at $CHROMIUM_ROOT"
