# Gerome

Gerome is a macOS-first personal Chromium-based browser project.

The goal is to keep Chromium's web platform strengths — Blink, V8, networking, sandboxing, DevTools, profiles, sessions, and extension support — while owning the browser chrome: vertical tabs, workspaces, command palette, shortcuts, themes, and settings UX.

## Current status

Milestone 0: research and planning.

We are intentionally planning the Chromium path directly rather than starting with an Electron prototype or Chrome extension.

## Docs

- [`docs/vision.md`](docs/vision.md)
- [`docs/architecture.md`](docs/architecture.md)
- [`docs/roadmap.md`](docs/roadmap.md)
- [`docs/patch-strategy.md`](docs/patch-strategy.md)
- [`docs/milestone-0.md`](docs/milestone-0.md)
- [`docs/milestone-1-build.md`](docs/milestone-1-build.md)
- [`docs/research/chromium-build-macos.md`](docs/research/chromium-build-macos.md)
- [`docs/research/chromium-ui.md`](docs/research/chromium-ui.md)
- [`docs/research/brave-patch-model.md`](docs/research/brave-patch-model.md)
- [`docs/research/chromium-branding.md`](docs/research/chromium-branding.md)
- [`docs/ci.md`](docs/ci.md)

## Scripts

The scripts are prepared for Milestone 1. Lightweight checks run on pushes and pull requests; Chromium builds are manual-only and require an already configured self-hosted Mac runner. See [`docs/ci.md`](docs/ci.md).

- `scripts/bootstrap-chromium-macos.sh` — gated bootstrap for Chromium source.
- `scripts/apply-patches.sh` — apply Gerome patches in order.
- `scripts/build-macos.sh` — generate/build local Chromium target.
- `scripts/run-macos.sh` — open the built app bundle.

## Initial direction

- Project name: Gerome.
- Platform: macOS first.
- Audience: personal browser initially.
- Engine/platform: Chromium.
- Extension support: preserve Chromium's extension stack where possible.
- First technical milestone: build vanilla Chromium with Gerome branding.
