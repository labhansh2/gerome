# Gerome

Gerome is a macOS-first personal Chromium-based browser project.

The goal is to keep Chromium's web platform strengths — Blink, V8, networking, sandboxing, DevTools, profiles, sessions, and extension support — while owning the browser chrome: vertical tabs, workspaces, command palette, shortcuts, themes, and settings UX.

## Current status

- **Milestone 0 — complete:** research, architecture, and patch strategy are documented.
- **Milestone 1 — in progress:** Chromium `160.0.8157.0` has been built from source as `Gerome.app` and tested on a local Mac. Basic browsing works; extension smoke tests remain outstanding.
    - **First UI experiment — built, awaiting visual review:** new profiles default to vertical tabs (horizontal remains selectable), Tab Search is hidden from the tab strips, and macOS Glass tint opacity is reduced. The feature is reversible with `--disable-features=GeromeChromeUi`.
    - The initial branding patch changes the product/app name to Gerome only. The icon and bundle ID remain Chromium's for now. The horizontal Glass surface is shared with the toolbar, so the opacity experiment affects both.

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
- [Branding concept assets](docs/branding/concepts/README.md)
- [Tinted-glass visual identity requirement](docs/branding/visual-identity-requirements.md)
- [Chromium API-key research](docs/research/chromium-api-keys.md)
- [`docs/research/helium-ci.md`](docs/research/helium-ci.md)
- [`docs/ci.md`](docs/ci.md)

## Scripts

Lightweight shell checks run on pushes and manual dispatch; pull-request CI is deferred while the repo is private. The Mac workflow uses the persistent Chromium checkout/cache and packages the component-build app with its runtime dylibs. The self-hosted runner is online; the first end-to-end Actions build awaits a commit/push of the workflow changes. See [`docs/ci.md`](docs/ci.md) and the [Helium CI research](docs/research/helium-ci.md).

- `scripts/bootstrap-chromium-macos.sh` — gated bootstrap for Chromium source.
- `scripts/apply-patches.sh` — apply Gerome patches in order.
- `scripts/prepare-chromium-source.sh` — reset tracked source changes to the pinned base while preserving ignored build outputs.
- `scripts/build-macos.sh` — generate/build the Chromium target incrementally.
- `scripts/package-macos-runtime.sh` — package `Gerome.app` and the component-build runtime libraries.
- `scripts/fetch-macos-build.sh` — download/unpack a successful CI build by workflow run ID.
- `scripts/run-macos.sh` — open a built app bundle.

## Initial direction

- Project name: Gerome.
- Platform: macOS first.
- Audience: personal browser initially.
- Engine/platform: Chromium.
- Extension support: preserve Chromium's extension stack where possible.
- First technical milestone: build vanilla Chromium with Gerome branding.
