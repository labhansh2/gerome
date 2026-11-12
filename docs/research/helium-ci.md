# Research: Helium CI and Build Workflow

**Inspected:** 2026-11-12, current `main` workflow files and build docs in the public Helium repositories. Links below point to the upstream files.

## Repository split and overall philosophy

Helium keeps its main repository focused on source, patches, configuration, and developer tooling. Platform-specific packaging and full browser builds live in separate repositories for macOS, Linux, and Windows. This separates frequent code/patch validation from heavyweight platform builds and release packaging.

The main Helium repository does not build full Chromium binaries on every PR. Its CI validates utilities, repository configuration, patch applicability, and generated source lists. It restores a cache of Chromium source downloads keyed to the pinned Chromium version and dependency/configuration inputs. In the macOS repository, source preparation and build/release are separate workflows; the full binary build is manually dispatched.

## What the workflows do

### Main repository (`imputnet/helium`)

- [`ci.yml`](https://github.com/imputnet/helium/blob/main/.github/workflows/ci.yml) runs on pull requests, pushes to branches, and manual dispatch. Its jobs run on `ubuntu-latest` and cover formatting, linting, tests, config validation, Chromium source/dependency retrieval, patch validation, and generated source-list validation.
- The Chromium download cache key includes the Chromium version and source/dependency manifests. If the prepared source archive is unavailable, CI can fall back to a clone and create a source archive. This is a **source-input cache**, not a cache of a finished browser build.
- [`lint.yml`](https://github.com/imputnet/helium/blob/main/.github/workflows/lint.yml) separately checks patch-series consistency and localization on pushes and pull requests.
- [`release-and-tag.yml`](https://github.com/imputnet/helium/blob/main/.github/workflows/release-and-tag.yml) creates a release when the version changes; it does not compile browser binaries.

### macOS repository (`imputnet/helium-macos`)

- [`build.yml`](https://github.com/imputnet/helium-macos/blob/main/.github/workflows/build.yml) is `workflow_dispatch`-only. It accepts a runner image, builds `arm64` and `x86_64`, and makes release creation optional.
- [`building.yml`](https://github.com/imputnet/helium-macos/blob/main/.github/workflows/building.yml) prepares source/resources as a separate job, uploads them as an Actions artifact, then invokes reusable build phases.
- [`build-phase.yml`](https://github.com/imputnet/helium-macos/blob/main/.github/workflows/build-phase.yml) supports resuming a long build from archived build outputs and logs. The workflow is designed around hosted runner phases and architecture-specific artifacts.
- [`docs/building.md`](https://github.com/imputnet/helium-macos/blob/main/docs/building.md) explains local development and packaging. The standard macOS build downloads prepared Chromium source archives; `./build.sh -c` opts to clone Chromium instead. The documented official build produces a `.dmg`.
- The macOS repository also runs [`sanity.yml`](https://github.com/imputnet/helium-macos/blob/main/.github/workflows/sanity.yml) and [`lint.yml`](https://github.com/imputnet/helium-macos/blob/main/.github/workflows/lint.yml) for code/patch validation. The README links distinct platform repositories and update/release channels.

## Principles to borrow for Gerome

1. **Separate cheap validation from the browser build.** Keep small repository checks distinct from expensive Chromium compilation.
2. **Pin and validate the Chromium inputs.** Tie patches to an explicit Chromium revision; fail early if the source base or patch series is wrong.
3. **Cache the expensive stable inputs.** Gerome already has a persistent Chromium checkout and GN output on EC2. Preserve the ignored output directory and let `autoninja` rebuild only affected targets.
4. **Separate source patching from source ownership.** Keep Gerome patches in this repository and apply them to the EC2 checkout for each trusted build.
5. **Make the artifact boundary explicit.** Build, verify, and deliver a defined self-contained app bundle; keep release publication/signing as a separate, gated step.
6. **Use deliberate full builds rather than compiling on every trivial change.** Helium's full macOS build is manual; that fits Gerome's cost-aware early stage.

## What not to copy blindly

- Helium's main-repo PR checks suit its public contributor workflow. Gerome is private and has deliberately deferred PR-triggered CI for now; reconsider if the repository is shared or accepts outside contributions.
- Helium's multi-platform repositories, `arm64`/`x86_64` matrix, staged resource artifacts, and build-resume phases solve a larger cross-platform release problem. Gerome is macOS-first and has a persistent Mac host, so an initial single-runner incremental build can be simpler.
- Do not fetch/clone Chromium on every Gerome build. The EC2 checkout and output cache are intentional persistent inputs.
- Do not mistake a cached source archive for a cached Chromium build. Helium separates these concerns; Gerome should keep reusing its compiled output cache too.

## Gerome-specific distributable build implication

The existing EC2 `out/Gerome` uses `is_component_build = true`. It is suitable for incremental development, but its runtime dependencies live beside `Gerome.app`, so it cannot meet the app-only artifact requirement by copying the bundle alone. Chromium's macOS signing guide says signing requires `is_component_build = false`; the build GN also distinguishes the static/non-component framework from the component build's external shared libraries.

Keep the existing development output intact and plan a separate distributable output directory with `is_component_build = false`. The first build in that directory will be a larger build than an incremental component build. Validate that the resulting `.app` launches after being copied by itself to a clean directory. Actual distribution beyond local testing may additionally require Developer ID signing/notarization and final product identity decisions.

## Sources

- [Helium main repository](https://github.com/imputnet/helium)
- [Helium main CI](https://github.com/imputnet/helium/blob/main/.github/workflows/ci.yml)
- [Helium main lint workflow](https://github.com/imputnet/helium/blob/main/.github/workflows/lint.yml)
- [Helium release workflow](https://github.com/imputnet/helium/blob/main/.github/workflows/release-and-tag.yml)
- [Helium macOS repository](https://github.com/imputnet/helium-macos)
- [Helium macOS build workflow](https://github.com/imputnet/helium-macos/blob/main/.github/workflows/build.yml)
- [Helium macOS resource/build workflow](https://github.com/imputnet/helium-macos/blob/main/.github/workflows/building.yml)
- [Helium macOS build phases](https://github.com/imputnet/helium-macos/blob/main/.github/workflows/build-phase.yml)
- [Helium macOS build documentation](https://github.com/imputnet/helium-macos/blob/main/docs/building.md)
- [Chromium macOS signing README](https://source.chromium.org/chromium/chromium/src/+/main:chrome/installer/mac/signing/README.md)
