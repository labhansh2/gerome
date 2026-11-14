---
name: gerome-iteration-build
description: Build Gerome incrementally on its existing AWS EC2 Mac and retrieve the resulting macOS app and component libraries locally. Use when asked to build Gerome or Chromium changes, test an iteration, run the Mac build, or fetch the resulting build for local testing.
---

# Gerome iteration build

Build on Gerome's existing Apple Silicon EC2 Mac, reusing its Chromium checkout and component-build cache. Retrieve the resulting runtime locally; do not merely give instructions when the user asks you to build. Read the current `.github/workflows/macos-chromium-build.yml`, `scripts/gerome-env.sh`, `scripts/build-macos.sh`, `scripts/package-macos-runtime.sh`, and `scripts/fetch-macos-build.sh` before acting: they are authoritative if this skill is stale. Use `docs/ci.md` for context, but verify live status and the workflow rather than assuming the runner is online.

## Existing environment

- Local host metadata is in `~/.config/gerome/mac-build.env`, outside the repository. Read it when needed; it identifies the account, region, instance, Dedicated Host, last known IP, SSH user and key path, but contains no private key material. Do not print the file or share its values unnecessarily. The IP and instance/runner status can change; verify before relying on them. Never print or share private keys or credentials. If the file is unavailable, ask the user for the host details rather than guessing.
- On the Mac: Chromium `~/chromium/src`, depot_tools `~/chromium/depot_tools`, cached output `~/chromium/src/out/Gerome`; Xcode `~/Applications/Xcode-26.2.0.app/Contents/Developer`. The pinned Chromium revision comes from `scripts/gerome-env.sh` (previously `61040b7900126f1ade968be7041b86b1f58ed763`).
- Cached GN args were `is_debug = false`, `is_component_build = true`, `symbol_level = 0`, `target_cpu = "arm64"`, `use_lld = false`. Inspect current `args.gn` and preserve it. Do not set `GN_ARGS` or switch to a non-component build unless requested; doing so can trigger a costly rebuild.
- GitHub repo runner `gerome-mac-build-ec2` has labels `self-hosted`, `macOS`, `ARM64`, `gerome-mac-build`; GitHub Actions runs on trusted `main` only. The runner can execute code with passwordless sudo, so do not run untrusted code or expose credentials.

## Choose the build path

1. Inspect local `git status --short` and identify the exact changes/revision the user wants in the build. Do not discard or overwrite local or remote work. Never claim a build contains uncommitted changes unless they were actually transferred and applied.
2. For committed changes already on remote `main`, prefer the existing Actions workflow. Check for an existing matching run by commit SHA and wait for it instead of duplicating it. Otherwise, dispatch the workflow on `main` with `confirm_costs=yes` **only when a build has been requested**. Watch the specific run; on failure inspect its logs and report the cause. Use `./scripts/fetch-macos-build.sh <run-id>` after success and report the run URL, SHA and extracted path. Workflow builds do not include local uncommitted changes; do not commit or push them without permission.
3. For requested **uncommitted/local iteration**, use the existing Mac over SSH and stage the exact relevant local patch series, scripts and branding resources in a separate temporary Gerome directory on the Mac. Check runner/job state and active builds first. A direct SSH build shares the checkout and `out/Gerome` with CI; do not run it concurrently with an Actions job, and be aware GitHub concurrency groups do not lock out SSH builds. If safe exclusive use cannot be established, stop and coordinate rather than racing a queued or new job.
4. Before resetting or applying patches on the shared Chromium checkout, inspect its revision, tracked/untracked changes, and whether another person or job is using it. `scripts/prepare-chromium-source.sh` executes `git reset --hard`: it preserves ignored `out/`, but destroys tracked modifications. Reset only after establishing the changes are disposable generated/applied Gerome changes or after preserving them and obtaining permission; never run `git clean` or delete the cache. Confirm the pin and fail rather than silently switching revisions. Use the staged `scripts/apply-patches.sh`, `scripts/apply-branding-macos.sh`, and `scripts/build-macos.sh` in the order specified by the current workflow, with `DEVELOPER_DIR` and depot_tools configured. Do not rely on edits accidentally left in the remote source tree.
5. Package the actual build with the staged `scripts/package-macos-runtime.sh` to a **unique** temporary artifact directory and use a unique build/package identifier. Copy the archive to a unique directory under `~/GeromeBuild` on the local Mac and extract it. Preserve `Gerome.app` together with all sibling `.dylib` files: this component build is not a standalone app. Report what local changes were included and any deviations from the workflow.

## Validate and hand off

Confirm the build completed successfully and the local artifact contains `Gerome.app` and sibling dylibs. Run the packaged executable with `--version` when feasible, but do not claim GUI, browsing, extensions, onboarding or signing were tested unless actually verified. Give the full app path and warn to keep its sibling libraries together. Packaged builds normally use a build-specific profile; do not delete profiles or caches. For an explicit first-run/onboarding test, use the `gerome-fresh-start` skill and disclose its known limitations.

## Safety and costs

The existing Dedicated Host continues to incur charges while allocated. This workflow must not provision new paid resources or stop, terminate, release, reboot, or otherwise change EC2/Dedicated Host lifecycle without explicit user approval. The root EBS volume was configured to delete on termination; preserve it first if eventual termination is authorized. If AWS credentials are expired, follow `signing-in-to-aws`; if the host is unreachable or offline, report the blocker instead of changing lifecycle. If a runner, network, or checkout state is uncertain, verify rather than guessing.
