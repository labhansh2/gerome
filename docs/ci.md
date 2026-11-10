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

The manual build workflow is a safe trigger skeleton, not proof that the AWS runner is configured or that Chromium builds successfully. We have only syntax-checked the shell scripts so far. Before using it for the first real build, manually provision the Mac host, install Xcode/depot_tools, prepare the source checkout and adequate EBS storage, configure a trusted runner, then run a deliberate Milestone 1 build.

## Why not build every push?

- A fresh Mac host has a 24-hour minimum charge.
- Chromium checkout/build work is large and should reuse a persistent source/build cache.
- Building every branch push would consume credits without improving the early development loop.
- Lightweight CI catches script mistakes; full browser builds happen only when explicitly requested.
