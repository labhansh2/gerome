# Gerome Roadmap

This roadmap is intentionally milestone-based. The project should prove one layer at a time rather than designing the entire browser up front.

## Milestone 0: Research and planning

Status: complete.

Goal: understand the Chromium surface area we need to touch and define a patch strategy before downloading/building the full source tree.

Deliverables:

- Vision document.
- Architecture plan.
- Patch strategy.
- Milestone 1 build plan.
- Research notes on Chromium UI, Brave-style patching, and extension preservation.

Key questions:

- Where does Chromium create and lay out the browser window on macOS?
- Where is the horizontal tab strip created?
- How does Chromium route keyboard accelerators to browser commands?
- How are WebUI pages registered and connected to browser internals?
- How can we keep Chrome extension support intact while replacing the visible chrome?

Exit criteria:

- We know how to bootstrap Chromium on macOS.
- We know where Gerome source/patches should live.
- We have an initial patch list for Milestone 1.
- We understand the hardware and disk requirements enough to proceed.

## Milestone 1: Build Chromium with Gerome branding

Status: build path proven; branding and product verification remain in progress.

Goal: build Chromium on macOS and prove we can carry a Gerome patch set.

Deliverables:

- Working local Chromium build.
- Documented bootstrap/build commands.
- Minimal Gerome branding patch.
- Launchable app bundle on macOS.
- Patch application script.

Expected patch areas:

- Branding strings/resources.
- Build args/configuration.
- App name/product name.
- Possibly icon placeholder.

Exit criteria:

- `Gerome.app` or equivalent local app launches.
- The browser still behaves like Chromium.
- Extension system remains present.
- Patch can be removed/reapplied cleanly.

## Milestone 2: Adapt Chromium's tab chrome for vertical use

Status: active experiment. Reversible vertical-tab defaults and a macOS vertical-tab layout patch exist; the latest layout patch still needs an incremental build and focused visual/interaction testing.

Goal: understand and minimally adapt Chromium's tab strip and toolbar/window layout.

Deliverables:

- Notes on BrowserView, TabStrip, ToolbarView, and macOS window frame interactions.
- Feature flag or build flag for Gerome layout mode.
- Experimental build where horizontal tabs are hidden or visually disabled.

Exit criteria:

- Browser can run without relying visually on the default tab strip.
- Navigation still works.
- Multiple tabs still work internally.
- No major extension/session regressions.

## Milestone 3: Gerome-owned sidebar prototype inside Chromium

Status: planned; the current direction is to build on Chromium's native vertical-tab UI and tab model, not replace it with a WebUI sidebar.

Goal: evolve Chromium's native vertical tab strip into Gerome's sidebar while preserving its existing integration with tabs, sessions, and browser actions.

Current direction: continue adapting Chromium Views/C++ for the sidebar and its window/layout behavior. This avoids introducing a separate UI-to-browser bridge for basic tab operations and keeps native tab interactions integrated with Chromium. The original WebUI/isolated-UI sidebar proposal is not the planned implementation; there remains a small (roughly 0.1%) chance that we revisit that choice if future requirements or implementation experience justify it.

Initial sidebar features:

- List open tabs.
- Show active tab.
- Switch tabs.
- New tab.
- Close tab.
- Gerome styling and sidebar-specific interactions, implemented in the native UI layer.

Exit criteria:

- Vertical tab sidebar can replace basic tab strip usage.
- Gerome-specific behavior is isolated behind the existing feature/patch boundary enough to survive Chromium rebases.

## Milestone 4: Command registry and keymap prototype

Goal: start replacing hardcoded shortcut behavior with a Gerome command system.

Initial features:

- Command identifiers for common tab/window/navigation actions.
- macOS default shortcuts.
- User preference storage design.
- Basic command palette prototype.

Exit criteria:

- A small set of commands can be remapped without editing C++ constants.
- Command palette can trigger browser actions.

## Milestone 5: Workspaces and session model

Goal: layer a Gerome workspace model over Chromium tabs/sessions.

Initial features:

- Workspace IDs attached to tabs.
- Sidebar workspace switcher.
- Persist/restore workspace membership.
- Hide inactive workspace tabs from the sidebar, while preserving session state.

Exit criteria:

- Workspaces survive restart.
- The model does not break ordinary Chromium session restore.

## Later milestones

- New landing tab
- Theme system.
- Polished compact UI.
- Split view.
- Pinned tabs.
- Shortcut editor UI.
- Settings UI.
- Extension toolbar integration.
- Updates/signing/distribution.
- Before distribution, choose a stable Gerome-owned macOS bundle ID and profile strategy; test migration, Keychain access, permissions, and signing before changing existing identities.
- Audit localized branding and evaluate a Helium-inspired localization pipeline when broader language support is needed; preserve Chromium attribution and compatibility references.
- Security review.
