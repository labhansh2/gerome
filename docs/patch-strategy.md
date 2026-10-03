# Chromium Patch Strategy

Gerome should survive Chromium updates by keeping its patch set small, named, documented, and isolated.

## Core rule

If a change can live in a Gerome-owned module, it should not be scattered across Chromium source.

Direct Chromium edits are allowed, but each one should be intentional and easy to explain.

## Desired workflow

Chromium source lives outside this repository:

```text
~/chromium/src
```

Gerome repository stores:

```text
patches/chromium/*.patch
scripts/*.sh
docs/*.md
gerome-owned source/resources
```

Typical workflow:

```text
# 1. Sync Chromium
scripts/sync-chromium.sh

# 2. Apply Gerome patches
scripts/apply-patches.sh

# 3. Build
scripts/build-macos.sh

# 4. Run
scripts/run-macos.sh
```

The scripts above are planned; they do not exist yet.

## Patch naming convention

Use ordered patch names:

```text
patches/chromium/
  0001-branding-gerome.patch
  0002-build-register-gerome-sources.patch
  0003-browser-view-gerome-layout-hook.patch
  0004-register-gerome-webui.patch
```

Each patch should include a short comment or matching doc note explaining:

- Why it exists.
- What Chromium area it touches.
- What upstream update risk it carries.
- Whether it is temporary or foundational.

## Patch size guideline

Prefer multiple focused patches over one giant patch.

Good:

- One patch for branding.
- One patch for registering a WebUI route.
- One patch for hiding/replacing the tab strip.

Bad:

- One patch that changes branding, tabs, commands, settings, and build files together.

## Initial patch list for Milestone 1

Milestone 1 should be boring on purpose.

Expected patches:

1. `0001-branding-gerome.patch`
   - Change product/app name where feasible.
   - Use placeholder icon if easy.
   - Keep functional behavior identical.

2. `0002-build-notes-or-build-args.patch` if needed
   - Only if Chromium requires a checked-in change for the local build setup.

Avoid in Milestone 1:

- Hiding tab strip.
- Replacing toolbar.
- Touching accelerators.
- Touching extensions.
- Touching profiles/sessions.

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

## Rebase discipline

When updating Chromium:

1. Sync upstream Chromium.
2. Apply patches in order.
3. If a patch fails, fix that patch only.
4. Build.
5. Run smoke tests.
6. Document any changed Chromium internals.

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
