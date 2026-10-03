# Milestone 0: Research and Planning

Milestone 0 prepares Gerome for direct Chromium work. We are not building an Electron prototype and we are not trying to validate the idea through an extension. The plan is to start from Chromium and make the first milestone a real local Chromium-based browser build.

## User decisions locked in

- Project name: **Gerome**.
- Initial audience: personal browser.
- Platform: macOS first.
- Engine/platform: Chromium.
- Extension support: desirable; preserve Chromium extension stack.
- First technical target: build Chromium with Gerome branding.

## What Milestone 0 must answer

1. How do we bootstrap Chromium on macOS?
2. Where should Chromium source live?
3. What hardware/disk requirements should we expect?
4. What is the smallest meaningful Gerome patch?
5. Which Chromium UI areas do we need to study for tabs/sidebar/shortcuts?
6. How do we avoid making upstream rebases impossible?

## Hardware expectations

Chromium builds are heavy. Exact requirements vary, but plan for:

- macOS machine.
- Xcode installed.
- Large disk headroom, commonly hundreds of GB once source, build output, and caches are included.
- Significant RAM and CPU for acceptable compile times.
- Long first build time.

Gerome should not begin by hiding this cost. The first successful build is itself a major milestone.

## Proposed local paths

Recommended structure:

```text
~/Dev/gerome                  # this repo: docs, patches, scripts, Gerome code
~/chromium/src                # Chromium source checkout
~/chromium/depot_tools        # Chromium tooling
```

Alternative paths are fine, but scripts should eventually allow overriding paths through environment variables.

Potential variables:

```text
GEROME_ROOT=/Users/<user>/Dev/gerome
CHROMIUM_ROOT=/Users/<user>/chromium/src
DEPOT_TOOLS=/Users/<user>/chromium/depot_tools
```

## Research targets

### Chromium build/bootstrap

Things to document:

- `depot_tools` installation.
- `fetch chromium` or equivalent checkout path.
- macOS dependencies.
- `gn gen` args.
- `autoninja` target for Chromium app.
- Where the app bundle appears after build.

### Branding

Find how Chromium controls:

- Product name.
- App bundle name.
- Icons.
- About/version strings.
- macOS bundle metadata.

### Browser window and tab strip

Research classes/areas likely involved:

- Browser window creation.
- BrowserView.
- TabStrip.
- ToolbarView.
- ContentsWebView.
- macOS frame/titlebar integration.

The goal is not to patch these in Milestone 0, only to know where they live.

### Accelerators and commands

Research:

- Browser command IDs.
- Accelerator tables.
- macOS menu item shortcuts.
- How command execution reaches browser actions.
- Where a future Gerome keymap resolver could hook in.

### WebUI

Research:

- How Chromium registers `chrome://` WebUI pages.
- How WebUI resources are bundled.
- How WebUI talks to browser-side C++.
- Whether a persistent sidebar can be WebUI-hosted cleanly.

### Extensions

Research:

- How extension action icons attach to the toolbar.
- What breaks if the default toolbar is hidden.
- How extension popups are anchored.
- How to preserve unpacked extension loading as a smoke test.

## Milestone 0 deliverables

Created now:

- `docs/vision.md`
- `docs/architecture.md`
- `docs/roadmap.md`
- `docs/patch-strategy.md`
- `docs/milestone-0.md`

Recommended next docs:

- `docs/research/chromium-ui.md`
- `docs/research/chromium-build-macos.md`
- `docs/research/brave-patch-model.md`

Created as follow-up:

- `docs/milestone-1-build.md`

## Exit criteria

Milestone 0 is complete when:

- We have a clear build plan for macOS.
- We know the required machine setup.
- We know where Chromium will be checked out.
- We have an initial patch naming/apply strategy.
- We are ready to run the Chromium bootstrap without deciding architecture mid-stream.
