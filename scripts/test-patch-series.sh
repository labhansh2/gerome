#!/usr/bin/env bash
# Exercise ordered application, reapplication, and manifest validation.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
temp_dir="$(mktemp -d "${TMPDIR:-/tmp}/gerome-series-test.XXXXXX")"
trap 'rm -rf "$temp_dir"' EXIT
root="$temp_dir/gerome"
chromium="$temp_dir/chromium"
mkdir -p "$root/patches/gerome/core" "$root/patches/helium" "$chromium"
git -C "$chromium" init -q
printf 'base\n' > "$chromium/file.txt"
cat > "$root/patches/gerome/core/first.patch" <<'PATCH'
diff --git a/file.txt b/file.txt
--- a/file.txt
+++ b/file.txt
@@ -1 +1 @@
-base
+first
PATCH
cat > "$root/patches/helium/second.patch" <<'PATCH'
diff --git a/file.txt b/file.txt
--- a/file.txt
+++ b/file.txt
@@ -1 +1 @@
-first
+second
PATCH
printf '# ordered series\n\ngerome/core/first.patch\nhelium/second.patch\n' > "$root/patches/series"
GEROME_ROOT="$root" CHROMIUM_ROOT="$chromium" "$SCRIPT_DIR/apply-patches.sh"
[[ "$(cat "$chromium/file.txt")" == second ]]
# A fully applied dependent series cannot always reverse-check an earlier
# patch individually, so exercise idempotency on a single-patch fixture.
printf 'second\n' > "$chromium/file.txt"
printf 'helium/second.patch\n' > "$root/patches/series"
GEROME_ROOT="$root" CHROMIUM_ROOT="$chromium" "$SCRIPT_DIR/apply-patches.sh"
printf 'base\n' > "$chromium/file.txt"
printf 'gerome/core/first.patch\nhelium/missing.patch\n' > "$root/patches/series"
if GEROME_ROOT="$root" CHROMIUM_ROOT="$chromium" "$SCRIPT_DIR/apply-patches.sh"; then
  echo 'Expected missing patch to fail' >&2
  exit 1
fi
[[ "$(cat "$chromium/file.txt")" == base ]]
printf 'gerome/core/first.patch\ngerome/core/first.patch\n' > "$root/patches/series"
if GEROME_ROOT="$root" CHROMIUM_ROOT="$chromium" "$SCRIPT_DIR/apply-patches.sh"; then
  echo 'Expected duplicate patch to fail' >&2
  exit 1
fi
[[ "$(cat "$chromium/file.txt")" == base ]]
echo 'Patch series tests passed.'
