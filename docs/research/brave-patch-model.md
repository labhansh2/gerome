# Research: Brave-Style Chromium Patch Model

Brave is a useful reference because it maintains a Chromium-based browser while carrying product-specific changes. Gerome should learn from that style: isolate custom code, keep patch sets disciplined, and make rebasing a first-class workflow.

This document is a planning reference, not a claim that Gerome will copy Brave's exact repository structure.

## Lessons to borrow

### 1. Treat upstream Chromium as upstream

Gerome should not casually edit Chromium as if it is a normal app codebase. Chromium is upstream. Gerome changes must be organized so we can understand and reapply them after Chromium updates.

### 2. Keep product code outside patched upstream files where possible

The best patch is often a small hook that registers or calls Gerome-owned code.

Good pattern:

```text
Chromium file: adds one Gerome hook or resource registration
Gerome file: contains most product behavior
```

Bad pattern:

```text
Chromium file: large inline Gerome implementation mixed with upstream logic
```

### 3. Separate concerns by patch

Patches should be small and themed:

- Branding.
- Build integration.
- Layout hook.
- WebUI registration.
- Keymap hook.

This makes failures easier to fix after upstream changes.

### 4. Automate apply/build steps

Manual patching is okay for one experiment, but Gerome needs scripts quickly:

```text
scripts/apply-patches.sh
scripts/build-macos.sh
scripts/run-macos.sh
```

### 5. Document every touched upstream area

For every patch, record:

- Files touched.
- Why they are touched.
- Whether the change is temporary.
- What smoke tests protect it.

## Gerome's intended patch model

Gerome repo:

```text
patches/chromium/
  0001-branding-namework.patch
  0002-register-gerome-sources.patch
  0003-browser-layout-hook.patch
  0004-register-gerome-webui.patch

gerome/
  browser/
  ui/
  resources/
```

Chromium checkout:

```text
~/chromium/src
```

Patch flow:

```bash
cd "$CHROMIUM_ROOT"
git apply "$GEROME_ROOT/patches/chromium/0001-branding-namework.patch"
git apply "$GEROME_ROOT/patches/chromium/0002-register-gerome-sources.patch"
# etc.
```

Later, use an apply script to enforce order.

## Rebase/update process

When Chromium updates:

1. Start from clean Chromium state.
2. Sync upstream.
3. Apply patches in order.
4. Fix first failing patch before moving on.
5. Build.
6. Run smoke tests.
7. Update docs if upstream internals moved.

## Patch metadata proposal

Each patch should have a matching markdown note once patches become non-trivial:

```text
docs/patches/
  0001-branding-gerome.md
  0003-browser-layout-hook.md
```

Each note should include:

```text
Purpose:
Upstream files touched:
Gerome files introduced:
Risk:
Smoke tests:
Rebase notes:
```

This is optional for tiny branding patches, but required for layout/keymap work.

## What not to borrow blindly

Gerome is a personal macOS-first project at first, not a full company browser. We should not overbuild:

- No complex release pipeline yet.
- No multi-platform packaging yet.
- No updater service yet.
- No giant CI farm yet.

The useful part is patch discipline, not organizational complexity.

## Milestone implications

### Milestone 1

One tiny branding patch. Prove patch workflow.

### Milestone 2

Introduce the first browser chrome seam. This is where patch discipline becomes critical.

### Milestone 3

Move real UI into Gerome-owned files rather than large inline Chromium edits.
