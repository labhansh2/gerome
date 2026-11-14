#!/usr/bin/env bash
set -euo pipefail

if [[ "$(uname -s)" != Darwin ]]; then
  echo 'This launcher requires macOS.' >&2
  exit 1
fi

if [[ -n "${GEROME_APP_PATH:-}" ]]; then
  app="$GEROME_APP_PATH"
else
  app="$(python3 - <<'PY'
import os
from pathlib import Path
root = Path.home() / 'GeromeBuild'
apps = [p for p in root.glob('**/Gerome.app')
        if p.is_dir() and (p / 'Contents/MacOS/Gerome').is_file()]
if apps:
    print(max(apps, key=lambda p: p.parent.stat().st_mtime))
PY
)"
fi
if [[ -z "$app" || ! -x "$app/Contents/MacOS/Gerome" ]]; then
  echo 'No usable local Gerome.app found. Set GEROME_APP_PATH to a build.' >&2
  exit 1
fi

profile="$(mktemp -d "$HOME/Library/Application Support/Gerome-fresh-test.XXXXXX")"
log="$profile/launch.log"
nohup "$app/Contents/MacOS/Gerome" --user-data-dir="$profile" --force-first-run \
  --enable-features=PreFirstRunDesktopRefresh >"$log" 2>&1 </dev/null &
pid=$!
sleep 2
if ! kill -0 "$pid" 2>/dev/null; then
  echo "Gerome exited during startup; inspect $log" >&2
  exit 1
fi
printf 'App: %s\nFresh profile: %s\nProcess: %s\nLog: %s\n' "$app" "$profile" "$pid" "$log"
