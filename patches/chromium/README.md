# Chromium Patches

Gerome Chromium patches live here in lexical application order.

Planned initial patch:

```text
0001-branding-gerome.patch
```

Do not add broad UI changes before vanilla Chromium builds successfully.

Patch rules:

- Keep patches focused.
- Prefer Gerome-owned source files over large inline upstream edits.
- Document non-trivial patches under `docs/patches/` once they exist.
- Apply using `scripts/apply-patches.sh` from the Gerome repo.
