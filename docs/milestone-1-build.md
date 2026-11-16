# Milestone 1: Build Chromium with Gerome Branding

Milestone 1 is the first real technical milestone. The goal is not to redesign the UI yet. The goal is to prove that we can build Chromium locally on macOS and carry a tiny Gerome patch set.

## Goal

Build a local macOS Chromium app that launches as Gerome, while keeping behavior as close to upstream Chromium as possible.

Success means:

- Chromium source is checked out locally.
- A local build completes.
- The app launches on macOS.
- Minimal Gerome branding is visible.
- Basic browsing works.
- Extension infrastructure remains intact.
- The patch can be reapplied after a clean checkout/sync.

## Non-goals

Do not do these in Milestone 1:

- Do not hide the horizontal tab strip.
- Do not replace the toolbar.
- Do not add vertical tabs yet.
- Do not modify keyboard shortcuts yet.
- Do not remove Google/Chromium services broadly.
- Do not redesign settings.
- Do not touch the extension system except to smoke test that it still exists.

Milestone 1 should be boring. Boring is good here.

## Expected machine requirements

Chromium builds are large and slow. Before starting, assume we need:

- macOS.
- Xcode installed.
- Command Line Tools installed.
- Hundreds of GB of available disk space.
- Good CPU and RAM for practical build times.
- Stable network for the initial source checkout.

The first checkout and build can take a long time. This is normal.

## Proposed local directory layout

Recommended:

```text
~/Dev/gerome                  # Gerome repo
~/chromium/depot_tools        # Chromium tooling
~/chromium/src                # Chromium checkout
```

We should keep Chromium source outside the Gerome repo because Chromium is enormous.

Future scripts should support environment overrides:

```bash
export GEROME_ROOT="$HOME/Dev/gerome"
export CHROMIUM_ROOT="$HOME/chromium/src"
export DEPOT_TOOLS="$HOME/chromium/depot_tools"
```

## Bootstrap outline

This is the expected high-level flow. Exact commands should be verified against current Chromium docs before execution.

### 1. Install prerequisites

- Install Xcode from the App Store or Apple Developer portal.
- Launch Xcode once and accept license prompts.
- Install command line tools if needed:

```bash
xcode-select --install
```

### 2. Get depot_tools

Expected flow:

```bash
mkdir -p "$HOME/chromium"
cd "$HOME/chromium"
git clone https://chromium.googlesource.com/chromium/tools/depot_tools.git
export PATH="$HOME/chromium/depot_tools:$PATH"
```

This `PATH` export should eventually go in shell config or a build script.

### 3. Fetch Chromium

Expected flow:

```bash
mkdir -p "$HOME/chromium"
cd "$HOME/chromium"
fetch chromium
```

This should create something like:

```text
~/chromium/src
```

Then:

```bash
cd "$HOME/chromium/src"
gclient sync
```

### 4. Generate build files

Use `gn gen` to create an output directory. Initial candidate:

```bash
gn gen out/Gerome --args='is_debug=false symbol_level=1'
```

Notes:

- `is_debug=false` should reduce output size and improve runtime performance.
- `symbol_level=1` reduces symbol size compared to full debug symbols.
- We may adjust args depending on build failures, iteration speed, and hardware.

### 5. Build Chromium app

Expected command:

```bash
autoninja -C out/Gerome chrome
```

The target name may still be `chrome` even for Chromium builds. We will verify during bootstrap.

### 6. Run the app

Expected output path may look like:

```text
out/Gerome/Chromium.app
```

Run with:

```bash
open out/Gerome/Chromium.app
```

After branding patches, this may become `Gerome.app` or still be a Chromium app with visible Gerome strings depending on how deep the initial branding patch goes.

## Initial GN args candidates

Start conservative:

```text
is_debug=false
symbol_level=1
```

Potential later args to research:

```text
is_component_build=true
is_official_build=false
proprietary_codecs=false
ffmpeg_branding="Chromium"
```

Do not cargo-cult GN args. Every arg should be documented once chosen.

## First Gerome patch: branding only

Patch name:

```text
patches/gerome/core/0001-branding-namework.patch
```

Possible branding targets:

- Product name: Gerome.
- macOS app bundle display name.
- About/version visible strings.
- Dock/app name.
- Placeholder app icon if easy.

Important: branding should not break build signing, bundle generation, profile paths, or extension support.

## Branding research checklist

Find the Chromium files responsible for:

- Product names and channel names.
- `Chromium.app` bundle naming on macOS.
- `.app/Contents/Info.plist` values.
- App icons and resource packaging.
- About dialog/product strings.
- User data directory naming.

Potential search terms once Chromium source exists:

```bash
rg "Chromium" chrome app build config
rg "PRODUCT_NAME|product_name|CFBundleName|CFBundleDisplayName" .
rg "Info.plist" chrome build
rg "app.icns|chromium.icns|chrome.icns" .
```

## Patch application flow

Once the first patch exists:

```bash
cd "$CHROMIUM_ROOT"
git apply "$GEROME_ROOT/patches/gerome/core/0001-branding-namework.patch"
```

To apply the complete ordered series instead:

```bash
"$GEROME_ROOT/scripts/apply-patches.sh"
```

## Scripts and automation

Initial scripts are present:

```text
scripts/bootstrap-chromium-macos.sh
scripts/apply-patches.sh
scripts/build-macos.sh
scripts/run-macos.sh
scripts/gerome-env.sh
scripts/check-scripts.sh
```

The bootstrap script is intentionally gated by `GEROME_I_UNDERSTAND_THIS_IS_HEAVY=1`. Shell syntax has been checked, but Chromium bootstrap/build commands remain unverified until we execute them on a Mac host.

GitHub Actions policy:

- Push/PR: lightweight shell checks only; no Chromium checkout or build.
- Mac build: manual dispatch on `main` only, on a pre-configured self-hosted Mac runner, with an explicit cost confirmation.
- The workflow does not provision or release AWS hosts.

See [`docs/ci.md`](ci.md).

## Smoke test checklist

After first successful build and branding patch:

### Basic app behavior

- App launches.
- App shows expected name/branding somewhere.
- New tab opens.
- Close tab works.
- Multiple tabs work.
- Navigation to a normal website works.
- Back/forward/reload work.
- Address bar search/navigation works.

### Chromium features to preserve

- DevTools opens.
- Downloads work.
- History page opens.
- Settings page opens.
- Extensions page opens.
- Loading an unpacked extension works, if tested.

### macOS behavior

- App appears in Dock.
- App menu works.
- `Cmd+Q` quits.
- `Cmd+T` opens tab.
- `Cmd+W` closes tab/window as expected.
- Window controls work.

## Risks

### Build failure due to local environment

Mitigation:

- Keep detailed notes on Xcode version, macOS version, and failing command.
- Do not apply Gerome patches until vanilla Chromium builds once.

### Branding patch touches too much

Mitigation:

- Keep first patch minimal.
- Prefer visible proof over perfect branding.
- Defer icons/profile path changes if they create complexity.

### Extension support accidentally breaks

Mitigation:

- Do not touch extension code in Milestone 1.
- Test `chrome://extensions` or equivalent Chromium extension page.

### Rebase pain starts early

Mitigation:

- Keep patch order clean.
- Document every patched file.
- Avoid drive-by edits.

## Exit criteria

Milestone 1 is complete when:

- Vanilla Chromium builds on the target machine.
- Gerome branding patch applies cleanly.
- The branded app launches.
- Basic browsing and extension page access work.
- Build steps are documented accurately from actual execution.
- We are ready to research/hack the browser chrome for Milestone 2.
