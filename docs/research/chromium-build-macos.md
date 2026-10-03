# Research: Chromium Build on macOS

This document captures the intended Chromium bootstrap/build process for Gerome. It should be revised after the first actual local build.

## Official source of truth

Before executing Milestone 1, verify current instructions against Chromium's official docs:

- `https://chromium.googlesource.com/chromium/src/+/main/docs/mac_build_instructions.md`
- `https://chromium.googlesource.com/chromium/src/+/main/docs/get_the_code.md`
- `https://chromium.googlesource.com/chromium/src/+/main/docs/gn_build_configuration.md`

This file is a Gerome-oriented working plan, not a replacement for upstream docs.

## Expected prerequisites

- macOS.
- Xcode.
- Xcode command line tools.
- `git`.
- Python as required by Chromium tooling.
- Large disk budget.
- `depot_tools` on `PATH`.

## Directory layout

Recommended local layout:

```text
~/Dev/gerome
~/chromium/depot_tools
~/chromium/src
```

Environment variables used by Gerome scripts:

```bash
export GEROME_ROOT="$HOME/Dev/gerome"
export CHROMIUM_ROOT="$HOME/chromium/src"
export DEPOT_TOOLS="$HOME/chromium/depot_tools"
```

## Bootstrap commands: expected sequence

Do not run this until ready for the heavy checkout.

```bash
mkdir -p "$HOME/chromium"
cd "$HOME/chromium"
git clone https://chromium.googlesource.com/chromium/tools/depot_tools.git
export PATH="$HOME/chromium/depot_tools:$PATH"
fetch chromium
cd src
gclient sync
```

## Build commands: expected sequence

Initial candidate:

```bash
cd "$CHROMIUM_ROOT"
gn gen out/Gerome --args='is_debug=false symbol_level=1'
autoninja -C out/Gerome chrome
open out/Gerome/Chromium.app
```

If build iteration is too slow, research whether `is_component_build=true` is appropriate for our local development setup on macOS.

## Candidate GN args

Minimal initial args:

```text
is_debug=false
symbol_level=1
```

Potential development args to research/validate:

```text
is_component_build=true
is_official_build=false
```

Potential codec/branding args to avoid touching initially unless needed:

```text
proprietary_codecs=false
ffmpeg_branding="Chromium"
```

## Build target

Likely target:

```bash
autoninja -C out/Gerome chrome
```

Confirm once Chromium is checked out. The product is Chromium, but the historical target name is often `chrome`.

## Expected output

Likely app bundle:

```text
$CHROMIUM_ROOT/out/Gerome/Chromium.app
```

After branding work, the output may still be `Chromium.app` initially. Do not over-optimize this before vanilla build succeeds.

## First-build policy

1. Build vanilla Chromium first.
2. Launch it.
3. Record exact commands and system details.
4. Only then apply Gerome branding patch.
5. Rebuild and smoke test.

This isolates build environment issues from Gerome patch issues.

## Smoke test after vanilla build

- App launches.
- Can navigate to a website.
- New tab works.
- DevTools opens.
- `chrome://extensions` or Chromium equivalent loads.
- Quit/relaunch works.

## Smoke test after branding patch

- Same as vanilla smoke test.
- Gerome branding appears in at least one low-risk visible place.
- No extension page regression.
- No session/profile corruption.

## Notes to fill during real build

- macOS version:
- Xcode version:
- Chromium revision:
- Checkout duration:
- Build args used:
- Build duration:
- Output app path:
- Build failures and fixes:
