#!/usr/bin/env bash
# Download and unpack the runtime artifact from a completed GitHub Actions run.

set -euo pipefail

if [[ $# -lt 1 || $# -gt 2 ]]; then
  echo "Usage: $0 <workflow-run-id> [destination-directory]" >&2
  exit 2
fi

RUN_ID="$1"
DESTINATION="${2:-$HOME/GeromeBuild/ci-builds/$RUN_ID}"

if ! command -v gh >/dev/null 2>&1; then
  echo "GitHub CLI (gh) is required to download the build artifact." >&2
  exit 1
fi
if ! gh auth status >/dev/null 2>&1; then
  echo "Authenticate GitHub CLI first (gh auth login)." >&2
  exit 1
fi

REPOSITORY="$(gh repo view --json nameWithOwner --jq .nameWithOwner)"
TEMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/gerome-build.XXXXXX")"
trap 'rm -rf "$TEMP_DIR"' EXIT

gh run download "$RUN_ID" \
  --repo "$REPOSITORY" \
  --name gerome-macos-runtime \
  --dir "$TEMP_DIR"

ARCHIVE="$(find "$TEMP_DIR" -type f -name 'gerome-macos-*.tar.gz' -print -quit)"
if [[ -z "$ARCHIVE" ]]; then
  echo "No Gerome runtime archive found in run $RUN_ID." >&2
  exit 1
fi

mkdir -p "$DESTINATION"
tar -xzf "$ARCHIVE" -C "$DESTINATION"
echo "Build extracted under: $DESTINATION"
find "$DESTINATION" -maxdepth 3 -name Gerome.app -type d -print
