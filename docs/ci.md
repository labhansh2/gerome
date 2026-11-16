# Gerome CI and Build Workflow

## Policy

- This repository is private. For now, lightweight checks run on pushes and manual dispatch only; **there is no pull-request CI trigger**. Revisit Linux PR checks if the project becomes shared or contribution volume warrants them.
- Full Chromium builds run for pushes to repository branches that touch `patches/**`, `scripts/**`, branding resources, or the Mac workflow, plus confirmed manual dispatch. There is no PR-triggered Mac build.
- Mac builds require the pre-provisioned Apple Silicon runner labeled `gerome-mac-build` and reuse its Chromium checkout and `out/Gerome` component-build cache.
- The workflow does not provision, start, stop, or release an EC2 host.
- For now, the runtime artifact contains `Gerome.app` plus its sibling `.dylib` files. A self-contained, signed distribution build is deferred until Gerome is ready to share beyond local testing.

## Lightweight workflow

`.github/workflows/ci.yml` runs `scripts/check-scripts.sh` on pushes and manual dispatch. It checks shell syntax and executable bits only. It deliberately has no `pull_request` trigger while the repository is private. The future value of Linux PR checks is documented as an open decision, not a current guarantee.

## Mac build

`.github/workflows/macos-chromium-build.yml` runs on trusted repository-branch pushes when Chromium patches/build scripts change, and supports manual dispatch on a branch after selecting `yes` for the cost confirmation. The repository runner `gerome-mac-build-ec2` is installed as a persistent launchd service on the existing EC2 Mac and carries the labels `self-hosted`, `macOS`, `ARM64`, and `gerome-mac-build`. It reuses the checkout at `$HOME/chromium/src` and `depot_tools` at `$HOME/chromium/depot_tools`.

Each run checks the pinned Chromium revision, resets tracked source changes to that baseline without cleaning ignored build output, applies the committed patch series, builds incrementally, and stages the runtime bundle. Download a successful run locally with:

```bash
./scripts/fetch-macos-build.sh <workflow-run-id>
```

The archive includes the app and its sibling runtime dylibs; put them together in one directory when launching. This workflow never provisions, starts, stops, or releases the EC2 host. The Dedicated Host continues to incur charges while allocated, even if its instance is stopped. Self-hosted runners execute repository code with host privileges: only trusted users should push branches, and do not attach the runner to untrusted pull-request workflows.

## Persistent build host, artifact, and deferred distribution

The repository runner (`gerome-mac-build-ec2`) uses an existing Apple Silicon EC2 Mac with a persistent Chromium checkout and `out/Gerome` build cache. Jobs reuse these large assets; they do not provision, start, stop, or release the instance or Dedicated Host. The Dedicated Host continues to incur charges while allocated, including between jobs. Confirm current host and runner state before relying on them. The runner executes repository code with host-level privileges, so restrict branch push access to trusted users and do not attach it to untrusted pull-request workflows.

The workflow resets tracked Chromium changes to the configured pin before applying committed Gerome patches, but preserves ignored build output. CI sees only the checked-out commit, never local uncommitted edits. Actions builds share one concurrency group and do not cancel an active build; GitHub may replace an older pending run with a newer one. Manual SSH iterations share the same checkout and cache and must not run concurrently with Actions builds. The Actions concurrency group is not a lock for SSH work.

The current `out/Gerome` uses `is_component_build = true`, preserving faster incremental builds while requiring the runtime dylibs beside `Gerome.app`. Packaging assigns each run/attempt its own profile root under `~/Library/Application Support/Gerome/Development Builds/`; it does not delete older profiles. `scripts/fetch-macos-build.sh <workflow-run-id>` downloads and extracts the artifact locally. Keep the app and sibling dylibs together when launching.

A prior end-to-end Actions build completed successfully (run `43289839268`); check the workflow and current run state rather than assuming the runner is online. For distribution beyond local testing, revisit a separate `is_component_build = false` build directory. Signing/notarization and final bundle identity remain deferred.

## Verified EC2 Mac build (November 2026)

- Chromium revision: `61040b7900126f1ade968be7041b86b1f58ed763`.
- Host: Apple Silicon M2, macOS 15.8 (24H23), Xcode 26.2 (17C52), macOS SDK 26.2, and Metal Toolchain 17C7003j. Set `DEVELOPER_DIR` to the installed Xcode's `Contents/Developer`. Xcode first-launch setup and the separately installed Metal Toolchain were required.
- Checkout: `$HOME/chromium/src`; `depot_tools`: `$HOME/chromium/depot_tools`; build output: `out/Gerome`.
- The working `args.gn` contains `is_debug = false`, `is_component_build = true`, `symbol_level = 0`, `target_cpu = "arm64"`, and `use_lld = false`. `scripts/build-macos.sh` preserves an existing `args.gn` unless `GN_ARGS` is explicitly provided; replacing these arguments may trigger a large rebuild.
- Incremental builds have produced `Gerome.app`; a component build depends on libraries next to the app, so copying the app bundle alone is insufficient. The generated app retains Chromium's bundle ID; a stable Gerome-owned bundle identity remains deferred. CI-packaged builds use `CrProductDirName` to keep each workflow run/attempt in a separate profile root; this does not delete existing profiles.
- A packaged build was downloaded locally and basic browsing was verified. Extension smoke tests and broad GUI/branding checks remain outstanding.
- Stopping an EC2 instance does not release its Dedicated Host. The root EBS volume was reported configured to delete on termination, so preserve any needed checkout and build output before any explicitly approved termination. Host and storage charges must be considered separately.

## Why not build every push?

- Full builds are limited to trusted repository-branch pushes that change patches/build scripts, plus confirmed manual dispatch; ordinary documentation and unrelated changes do not trigger them.
- A fresh Mac host has a 24-hour minimum charge, and an allocated Dedicated Host continues to incur charges between jobs.
- Chromium checkout/build work is large; builds reuse the persistent source and `out/Gerome` cache.
- Lightweight checks remain separate, and pull-request CI is deferred while the repo is private.
