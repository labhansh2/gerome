# Gerome

![Gerome running with its macOS vertical tab strip](gerome/resources/branding/v0001.png)

Gerome is a macOS-first personal Chromium-based browser project.

The goal is to keep Chromium's web platform strengths — Blink, V8, networking, sandboxing, DevTools, profiles, sessions, and extension support — while owning the browser chrome: vertical tabs, workspaces, command palette, shortcuts, themes, and settings UX.

## Current status

- **Milestone 0 — complete:** research, architecture, and patch strategy are documented.
- **Milestone 1 — build path proven; product verification ongoing:** Chromium `160.0.8157.0` has been built as `Gerome.app`; basic browsing works. Extension smoke tests and broader UI/branding verification remain outstanding.
- **Current UI direction:** Chromium's existing tab model and vertical-tab UI are being adapted through a reversible `GeromeChromeUi` feature and a macOS layout experiment. The `0005-gerome-vertical-tab-strip-layout.patch` provides inset content in normal windows, edge-to-edge fullscreen content, a toolbar toggle and hover-revealed collapsed strip, and native glass behind margins. The latest iteration has been built and visually reviewed; some animation polish and broader regression checks remain. See `patches/chromium/README.md` for details.
- **Branding/glass:** product naming, selected English branded strings, generated Gerome icon resources, and macOS glass/startup experiments are in the patch/build path. The glass surface is shared with the toolbar in horizontal mode and falls back to opaque during the legacy window-capture path. The stable bundle ID and full localization/branding audit remain deferred.


## Initial direction

- Project name: Gerome.
- Platform: macOS first.
- Audience: personal browser initially.
- Engine/platform: Chromium.
- Extension support: preserve Chromium's extension stack where possible.
- First technical milestone: build vanilla Chromium with Gerome branding.
