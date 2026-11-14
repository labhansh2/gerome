---
name: gerome-docs-update
description: Keep Gerome project documentation current with verified architectural, strategy, and workflow changes while preserving accurate material. Use when asked to update/amend Gerome docs or bring documentation up to date.
---

# Gerome documentation updates

Update canonical docs to reflect lasting project facts and decisions—not to narrate the task or create a rigid one-to-one procedure.

1. Inspect the active worktree, `git status`, relevant implementation/workflow files, and existing canonical docs before editing. Verify what changed; do not infer current state from stale prose.
2. Amend the existing relevant document. Add only missing information or correct claims made obsolete by an architectural, strategic, or operational change. Preserve content that remains accurate; avoid duplicate docs, progress logs, and unnecessary rewrites.
3. Describe stable principles and current boundaries rather than exhaustive click-by-click steps. For example, document that Gerome reuses a persistent EC2 Mac Chromium checkout/build cache, that trusted CI and direct SSH builds share it and must not race, and that the host continues to incur costs while allocated. Keep sensitive identifiers, IPs, key paths, and credentials out of repository docs.
4. In `docs/patch-strategy.md`, explain that patches are organized by coherent feature ownership and lifecycle, not by task or timestamp. Fixes/refinements normally amend the patch that owns the behavior; create a new patch only for a clearly independent concern or meaningful apply/revert boundary.
5. Keep statements evidence-based and distinguish implemented/verified behavior from experiments, plans, and remaining validation. Check related docs for contradictions without rewriting unrelated sections.
6. Run `git diff --check` and inspect `git status --short` and the final diff. Preserve unrelated user changes and untracked work; do not commit unless asked.
