# Repository guidance

## Documentation and task notes

Documentation is not required for every code change. Do not create or update docs merely to narrate implementation, planning, or status unless the user asks or the change genuinely needs lasting guidance in an existing canonical doc. Prefer no new docs over redundant documentation.

The main purpose of this guidance is to prevent task residue: before finishing, inspect `git status --short` and remove or update temporary plans, drafts, scratch notes, checklists, and progress/status files created by the agent. If work is unfinished, make any retained note accurately state what remains; move only genuinely useful lasting knowledge into an appropriate existing doc. Never remove core docs/resources or unrelated user changes.

When documentation is warranted, preserve and update the relevant canonical file rather than duplicating it. Keep claims accurate and distinguish verified facts from plans. Existing references: 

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