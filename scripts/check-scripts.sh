#!/usr/bin/env bash
# Fast local/CI validation. This does not download or build Chromium.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

for script in "$SCRIPT_DIR"/*.sh; do
  bash -n "$script"
  if [[ ! -x "$script" ]]; then
    echo "Expected executable script: $script" >&2
    exit 1
  fi
done

echo "Shell scripts pass syntax and executable-bit checks. No Chromium build was run."
