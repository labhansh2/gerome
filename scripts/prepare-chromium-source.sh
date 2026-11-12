#!/usr/bin/env bash
# Return the persistent Chromium checkout to Gerome's pinned pristine base.
# Deliberately do not run git clean: ignored out/ build caches must survive.

set -euo pipefail
source "$(dirname "$0")/gerome-env.sh"

if [[ ! -d "$CHROMIUM_ROOT/.git" ]]; then
  echo "Chromium checkout not found at: $CHROMIUM_ROOT" >&2
  exit 1
fi

actual_revision="$(git -C "$CHROMIUM_ROOT" rev-parse HEAD)"
if [[ "$actual_revision" != "$CHROMIUM_REVISION" ]]; then
  echo "Chromium checkout is at $actual_revision; expected pinned revision $CHROMIUM_REVISION." >&2
  echo "Update the pin deliberately before running CI against a different Chromium revision." >&2
  exit 1
fi

echo "Resetting tracked Chromium changes to $CHROMIUM_REVISION (ignored build output is preserved)."
git -C "$CHROMIUM_ROOT" reset --hard "$CHROMIUM_REVISION"

git -C "$CHROMIUM_ROOT" diff --quiet
echo "Chromium checkout is clean at the pinned revision."
