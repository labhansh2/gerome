#!/usr/bin/env bash
# Apply Gerome Chromium patches in lexical order.

set -euo pipefail
source "$(dirname "$0")/gerome-env.sh"

if [[ ! -d "$CHROMIUM_ROOT/.git" ]]; then
  echo "Chromium checkout not found at: $CHROMIUM_ROOT" >&2
  echo "Set CHROMIUM_ROOT or complete Milestone 1 bootstrap first." >&2
  exit 1
fi

PATCH_DIR="$GEROME_ROOT/patches/chromium"
if ! compgen -G "$PATCH_DIR/*.patch" > /dev/null; then
  echo "No patches found in $PATCH_DIR"
  exit 0
fi

cd "$CHROMIUM_ROOT"

for patch in "$PATCH_DIR"/*.patch; do
  name="$(basename "$patch")"
  if git apply --check "$patch" >/dev/null 2>&1; then
    echo "Applying $name"
    git apply "$patch"
  elif git apply --reverse --check "$patch" >/dev/null 2>&1; then
    echo "Already applied: $name"
  else
    echo "Cannot apply $name cleanly (and it is not already applied)." >&2
    exit 1
  fi
done

echo "All Gerome patches applied."
