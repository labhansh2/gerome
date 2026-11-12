# Chromium Patches

Gerome Chromium patches live here in lexical application order.

Initial patch: `0001-branding-gerome.patch` changes the Chromium product full and short names to Gerome. It was created against Chromium commit `61040b7900126f1ade968be7041b86b1f58ed763`; the bundle ID, installer names, copyright, and icon remain unchanged. An incremental build produced `Gerome.app` and its process started on a Mac; full browsing and extension smoke tests remain outstanding.

Vanilla Chromium has built successfully; keep branding separate from broader UI changes.

Patch rules:

- Keep patches focused.
- Prefer Gerome-owned source files over large inline upstream edits.
- Document non-trivial patches under `docs/patches/` once they exist.
- Apply using `scripts/apply-patches.sh` from the Gerome repo.
