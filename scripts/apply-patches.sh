#!/usr/bin/env bash
# Apply Chromium patches in the order recorded in patches/series.

set -euo pipefail
source "$(dirname "$0")/gerome-env.sh"

if [[ ! -d "$CHROMIUM_ROOT/.git" ]]; then
  echo "Chromium checkout not found at: $CHROMIUM_ROOT" >&2
  echo "Set CHROMIUM_ROOT or complete Milestone 1 bootstrap first." >&2
  exit 1
fi

PATCH_DIR="$GEROME_ROOT/patches"
SERIES="$PATCH_DIR/series"
if [[ ! -f "$SERIES" ]]; then
  echo "Patch series not found: $SERIES" >&2
  exit 1
fi

# Validate the complete manifest before making any changes to the checkout.
patches=()
patch_count=0
while IFS= read -r entry || [[ -n "$entry" ]]; do
  entry="${entry%$'\r'}"
  [[ -z "${entry//[[:space:]]/}" || "$entry" =~ ^[[:space:]]*# ]] && continue
  if [[ "$entry" = /* || "/$entry/" == *'/../'* || "/$entry/" == *'/./'* ||
        "$entry" != *.patch || ! -f "$PATCH_DIR/$entry" ]]; then
    echo "Invalid or missing patch in $SERIES: $entry" >&2
    exit 1
  fi
  for existing in "${patches[@]+"${patches[@]}"}"; do
    if [[ "$existing" == "$entry" ]]; then
      echo "Duplicate patch in $SERIES: $entry" >&2
      exit 1
    fi
  done
  patches+=("$entry")
  patch_count=$((patch_count + 1))
done < "$SERIES"
if [[ $patch_count -eq 0 ]]; then
  echo "No patches listed in $SERIES" >&2
  exit 1
fi

cd "$CHROMIUM_ROOT"

for name in "${patches[@]}"; do
  patch="$PATCH_DIR/$name"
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
