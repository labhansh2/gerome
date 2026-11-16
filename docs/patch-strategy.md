# Chromium Patch Strategy

Gerome should survive Chromium updates by keeping its patch set small, named, documented, and isolated.

## Core rule

If a change can live in a Gerome-owned module, it should not be scattered across Chromium source.

Direct Chromium edits are allowed, but each one should be intentional and easy to explain.

## Current source and build model

Chromium source remains outside this repository, in the persistent checkout `~/chromium/src` on the existing Apple Silicon EC2 Mac. The Mac also retains `~/chromium/depot_tools` and the incremental component-build output `~/chromium/src/out/Gerome`. Gerome's repository is the source of truth for the ordered patch series, build/package scripts, and Gerome-owned branding assets. The current Chromium pin is defined in `scripts/gerome-env.sh`; do not silently update the checkout independently of that pin and patch series.

The shared Mac checkout and build output are deliberately reused to avoid repeated Chromium syncs and full rebuilds. `scripts/prepare-chromium-source.sh` resets tracked Chromium changes to the pinned baseline but preserves ignored build output. Because this is destructive to tracked changes, inspect the checkout and coordinate against concurrent CI or SSH builds before resetting or modifying it. Do not run `git clean` or remove `out/` as routine preparation.

The implemented scripts include `scripts/apply-patches.sh`, `scripts/apply-branding-macos.sh`, `scripts/build-macos.sh`, `scripts/package-macos-runtime.sh`, and `scripts/fetch-macos-build.sh`. The trusted-branch/manual Actions workflow applies the committed patches, generates branding, builds incrementally, and packages the app with its sibling component-build dylibs. Manual local/SSH iteration is useful for uncommitted work but shares the same checkout and cache, so it must not race an Actions build. CI cannot build uncommitted local changes.

## Patch naming convention

Use descriptive patch names and group files by source and concern under `patches/`. `patches/series` is the authoritative application order, independent of filenames or directory order. `patches/README.md` is the patch inventory; record upstream source and revision when importing patches from other projects.

Each patch should include a short comment or matching doc note explaining:

- Why it exists.
- What Chromium area it touches.
- What upstream update risk it carries.
- Whether it is temporary or foundational.

## Patch size and ownership guideline

Prefer multiple focused patches over one giant patch, but organize patches by coherent change ownership and lifecycle—not by task, conversation, or timestamp. A patch should describe a feature or concern that can be understood and maintained as a unit.

When a request fixes, refines, or completes behavior already owned by an existing patch, update that patch rather than adding a new one by default. For example, a collapsed-state bug fix in the vertical-tab layout belongs in the patch that implements that layout. Keep the patch series readable as a set of feature units, not a log of every implementation iteration.

Create a separate patch when the change is independently understandable and reviewable, has a distinct architectural or subsystem boundary, or has a meaningful independent apply/revert lifecycle. A dependency between changes may justify separate patches when the boundary remains clear. Patch size alone, or the fact that a change arrived in a later request, is not sufficient reason to split it.

Examples:

- Good: one patch for product branding; update that patch when correcting its branding behavior.
- Good: one patch for the vertical-tab layout; amend it for fixes to that layout.
- Good: a separate patch for an independently useful WebUI route or another distinct subsystem.
- Bad: one patch per bug report or agent task, even when all changes belong to the same feature.
- Bad: one patch that changes branding, tabs, commands, settings, and unrelated build files together.

Before adding a patch, identify which existing patch owns the affected behavior and record why the change belongs in a new unit if it does not fit there. Keep `patches/series` and the inventory in `patches/README.md` aligned with the resulting feature boundaries.

## Current patch direction

The original branding-only milestone has been superseded by reversible browser-chrome experiments. The current series includes product naming and selected branded English strings, a `GeromeChromeUi` feature for vertical-tab defaults and related chrome behavior, macOS glass/startup behavior, and a native vertical-tab layout experiment. Patch filenames and exact behavior are inventoried in `patches/README.md`; keep that inventory current when the series changes.

The current work adapts Chromium's existing tab model and native UI rather than replacing the engine, session model, or extension system. The macOS layout work remains subject to build and visual/interaction validation. Keep new changes reversible and narrowly scoped; proposed sidebar/WebUI, command registry, and workspace layers elsewhere in this document are not yet implemented.

## Milestone 2 patch candidates

1. Browser layout hook
   - Add a Gerome layout mode behind a build flag or feature flag.
   - Avoid deleting Chromium code.

2. Tab strip suppression
   - Hide or bypass horizontal tab strip rendering.
   - Preserve underlying tab model.

3. Sidebar host placeholder
   - Add a left-side container for future Gerome UI.

## Milestone 3 patch candidates

1. WebUI registration
   - Register a `chrome://gerome-sidebar` or equivalent internal route.

2. Browser-to-sidebar data bridge
   - Expose tab list and tab actions to the sidebar.
   - Keep API narrow: list tabs, activate tab, create tab, close tab.

3. Resource integration
   - Include Gerome UI assets in Chromium build.

## Updating Chromium

When intentionally moving the Chromium pin, update the pin and validate the entire patch series against the new checkout. Apply patches in order; isolate any required adaptations to the affected patch, then build and smoke-test. Record material changes to Chromium internals and revise the patch inventory. Do not treat syncing/updating Chromium as an implicit part of an ordinary iteration build.

## Smoke tests after patch application

At minimum:

- App launches.
- New tab works.
- Navigation works.
- Multiple tabs work.
- Back/forward/reload work.
- DevTools opens.
- Extension page loads.
- Installing/loading an unpacked extension still works, if available.
- Browser restarts without session corruption.

## Things to avoid

- Large rewrites of Chromium UI classes before understanding them.
- Removing extension toolbar code before replacing extension action UX.
- Disabling security UI for aesthetics.
- Forking ancient Chromium versions to make patching easier.
- Changing too many things before the first successful build.
