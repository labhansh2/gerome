# Gerome CI and Build Workflow

## Policy

- This repository is private. For now, lightweight checks run on pushes and manual dispatch only; **there is no pull-request CI trigger**. Revisit Linux PR checks if the project becomes shared or contribution volume warrants them.
- Full Chromium builds run only for pushes to `main` that touch `patches/chromium/**`, `scripts/**`, or the Mac workflow, plus manual dispatch. There is no PR-triggered Mac build.
- Mac builds require the pre-provisioned Apple Silicon runner labeled `gerome-mac-build` and reuse its Chromium checkout and `out/Gerome` component-build cache.
- The workflow does not provision, start, stop, or release an EC2 host.
- For now, the runtime artifact contains `Gerome.app` plus its sibling `.dylib` files. A self-contained, signed distribution build is deferred until Gerome is ready to share beyond local testing.

## Lightweight workflow

`.github/workflows/ci.yml` runs `scripts/check-scripts.sh` on pushes and manual dispatch. It checks shell syntax and executable bits only. It deliberately has no `pull_request` trigger while the repository is private. The future value of Linux PR checks is documented as an open decision, not a current guarantee.

## Mac build

`.github/workflows/macos-chromium-build.yml` runs on trusted pushes to `main` when Chromium patches/build scripts change, and supports manual dispatch from `main` after selecting `yes` for the cost confirmation. The repository runner `gerome-mac-build-ec2` is installed as a persistent launchd service on the existing EC2 Mac and carries the labels `self-hosted`, `macOS`, `ARM64`, and `gerome-mac-build`. It reuses the checkout at `$HOME/chromium/src` and `depot_tools` at `$HOME/chromium/depot_tools`.

Each run checks the pinned Chromium revision, resets tracked source changes to that baseline without cleaning ignored build output, applies the committed patch series, builds incrementally, and stages the runtime bundle. Download a successful run locally with:

```bash
./scripts/fetch-macos-build.sh <workflow-run-id>
```

The archive includes the app and its sibling runtime dylibs; put them together in one directory when launching. This workflow never provisions, starts, stops, or releases the EC2 host. The Dedicated Host continues to incur charges while allocated, even if its instance is stopped. Self-hosted runners execute repository code, so keep this runner restricted to trusted `main` builds and do not attach it to pull-request workflows.

## Current limitation and deferred distribution build

The EC2 Mac is registered as the repository's self-hosted runner (`gerome-mac-build-ec2`) and is online. The workflow and packaging scripts are implemented locally, but an end-to-end Actions run still requires these changes to be committed and pushed. CI only sees committed repository changes, never uncommitted local patches.

The current `out/Gerome` uses `is_component_build = true`, which preserves fast incremental builds but leaves runtime dylibs beside `Gerome.app`. `scripts/package-macos-runtime.sh` packages the app and those sibling dylibs together; `scripts/fetch-macos-build.sh` downloads and extracts that package from a workflow run.

When Gerome is ready for distribution beyond local testing, revisit a separate `is_component_build = false` build directory. Chromium's `chrome/installer/mac/signing/README.md` says its signing pipeline requires a static/non-component build, and `chrome/BUILD.gn` describes the external libraries used by component builds. A standalone app and formal distribution are distinct goals: Developer ID signing/notarization and product identity (bundle ID/icon) remain deferred.

## Verified EC2 Mac build (November 2026)

- Chromium revision: `61040b7900126f1ade968be7041b86b1f58ed763`.
- Host: Apple Silicon M2, macOS 15.8 (24H23), Xcode 26.2 (17C52), macOS SDK 26.2, and Metal Toolchain 17C7003j. Set `DEVELOPER_DIR` to the installed Xcode's `Contents/Developer`. Xcode first-launch setup and the separately installed Metal Toolchain were required.
- Checkout: `$HOME/chromium/src`; `depot_tools`: `$HOME/chromium/depot_tools`; build output: `out/Gerome`.
- The working `args.gn` contains `is_debug = false`, `is_component_build = true`, `symbol_level = 0`, `target_cpu = "arm64"`, and `use_lld = false`. `scripts/build-macos.sh` preserves an existing `args.gn` unless `GN_ARGS` is explicitly provided; replacing these arguments may trigger a large rebuild.
- After applying the branding patch, `autoninja -C out/Gerome -j8 chrome` succeeded incrementally and produced `Gerome.app`. A component build depends on libraries next to the app, so copying the app bundle alone is insufficient. The generated app reports bundle ID `org.chromium.Chromium`; use a separate `--user-data-dir` for testing until profile isolation is designed.
- The vanilla and branded executables' `--version` commands succeeded. The branded app process was started on the local Mac with a separate test profile; browsing and extension smoke tests remain outstanding.
- Stopping an EC2 instance does not release its Dedicated Host. The current instance's root EBS volume is set to delete on termination, so preserve any needed checkout and build output before terminating it. Host and storage charges must be considered separately.

## Why not build every push?

- Full builds are limited to trusted `main` pushes that change patches/build scripts, plus manual dispatch; ordinary documentation and unrelated changes do not trigger them.
- A fresh Mac host has a 24-hour minimum charge, and an allocated Dedicated Host continues to incur charges between jobs.
- Chromium checkout/build work is large; builds reuse the persistent source and `out/Gerome` cache.
- Lightweight checks remain separate, and pull-request CI is deferred while the repo is private.
