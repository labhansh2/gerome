# Gerome

Gerome is a macOS-first personal Chromium-based browser project.

The goal is to keep Chromium's web platform strengths — Blink, V8, networking, sandboxing, DevTools, profiles, sessions, and extension support — while owning the browser chrome: vertical tabs, workspaces, command palette, shortcuts, themes, and settings UX.

## Current status

- **Milestone 0 — complete:** research, architecture, and patch strategy are documented.
- **Milestone 1 — in progress:** Chromium `160.0.8157.0` has been built from source as `Gerome.app` and tested on a local Mac. Basic browsing works; extension smoke tests remain outstanding.
    - **First UI experiment — built, awaiting visual review:** new profiles default to vertical tabs (horizontal remains selectable), Tab Search is hidden from the tab strips, and macOS Glass tint opacity is reduced. The feature is reversible with `--disable-features=GeromeChromeUi`.
    - The initial branding patch changes the product/app name to Gerome only. The icon and bundle ID remain Chromium's for now. The horizontal Glass surface is shared with the toolbar, so the opacity experiment affects both.

## Initial direction

- Project name: Gerome.
- Platform: macOS first.
- Audience: personal browser initially.
- Engine/platform: Chromium.
- Extension support: preserve Chromium's extension stack where possible.
- First technical milestone: build vanilla Chromium with Gerome branding.
