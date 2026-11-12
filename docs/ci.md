# Gerome CI and Build Workflow

## Policy

- Pushes and pull requests run only lightweight checks on GitHub-hosted Linux runners.
- No automatic Chromium checkout or build runs on push.
- A Chromium build is manually dispatched on `main` only, after a cost confirmation.
- The manual build requires a pre-provisioned self-hosted Apple Silicon Mac runner labeled `gerome-mac-build`.
- The workflow does not provision, start, stop, or release an EC2 host.

## Lightweight workflow

`.github/workflows/ci.yml` runs `scripts/check-scripts.sh` on pushes, pull requests, and manual dispatch. It checks shell syntax and executable bits only. This should stay quick and inexpensive.

Branches can be used for normal development. They receive lightweight CI; they do not trigger the Mac build. To require the lightweight check before merging, configure a branch protection rule / ruleset for `main` in GitHub and require the `Validate shell scripts (no Chromium build)` check.

## Manual Mac build

`.github/workflows/macos-chromium-build.yml` is `workflow_dispatch` only. It requires:

1. Dispatch from `main`.
2. Select `yes` for the cost confirmation.
3. A self-hosted runner with labels `self-hosted`, `macOS`, `ARM64`, and `gerome-mac-build`.
4. A pre-existing Chromium checkout at `$HOME/chromium/src` and `depot_tools` at `$HOME/chromium/depot_tools`, unless overridden by environment variables.

This is deliberately not an automatic EC2 lifecycle workflow. An EC2 Mac dedicated host incurs charges while allocated, including when its instance is merely stopped. The operator remains responsible for releasing the host after the minimum billing period. Do not install a self-hosted runner on a machine that should be treated as disposable or untrusted: runner jobs execute repository code.

## Current limitation

The manual build workflow is a trigger skeleton: the EC2 Mac has successfully built vanilla and branded Chromium via SSH, but it is not configured as a GitHub Actions runner and the workflow has not been tested end to end. Before dispatching it, configure a trusted runner, its Xcode environment, and the existing checkout; verify the checkout revision and patch state. The workflow only builds committed changes on `main`, not uncommitted local work.

## Verified EC2 Mac build (November 2026)

- Chromium revision: `61040b7900126f1ade968be7041b86b1f58ed763`.
- Host: Apple Silicon M2, macOS 15.8 (24H23), Xcode 26.2 (17C52), macOS SDK 26.2, and Metal Toolchain 17C7003j. Set `DEVELOPER_DIR` to the installed Xcode's `Contents/Developer`. Xcode first-launch setup and the separately installed Metal Toolchain were required.
- Checkout: `$HOME/chromium/src`; `depot_tools`: `$HOME/chromium/depot_tools`; build output: `out/Gerome`.
- The working `args.gn` contains `is_debug = false`, `is_component_build = true`, `symbol_level = 0`, `target_cpu = "arm64"`, and `use_lld = false`. `scripts/build-macos.sh` preserves an existing `args.gn` unless `GN_ARGS` is explicitly provided; replacing these arguments may trigger a large rebuild.
- After applying the branding patch, `autoninja -C out/Gerome -j8 chrome` succeeded incrementally and produced `Gerome.app`. A component build depends on libraries next to the app, so copying the app bundle alone is insufficient. The generated app reports bundle ID `org.chromium.Chromium`; use a separate `--user-data-dir` for testing until profile isolation is designed.
- The vanilla and branded executables' `--version` commands succeeded. The branded app process was started on the local Mac with a separate test profile; browsing and extension smoke tests remain outstanding.
- Stopping an EC2 instance does not release its Dedicated Host. The current instance's root EBS volume is set to delete on termination, so preserve any needed checkout and build output before terminating it. Host and storage charges must be considered separately.

## Why not build every push?

- A fresh Mac host has a 24-hour minimum charge.
- Chromium checkout/build work is large and should reuse a persistent source/build cache.
- Building every branch push would consume credits without improving the early development loop.
- Lightweight CI catches script mistakes; full browser builds happen only when explicitly requested.
