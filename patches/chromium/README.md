# Chromium Patches

Gerome Chromium patches live here in lexical application order.

`0001-branding-gerome.patch` changes Chromium's product full and short names to Gerome. It was created against Chromium commit `61040b7900126f1ade968be7041b86b1f58ed763`; the bundle ID, installer names, copyright, and icon remain unchanged.

`0002-gerome-chrome-ui.patch` adds the reversible `GeromeChromeUi` feature (enabled by default): new profiles default to vertical tabs, Tab Search is hidden from the tab strips, and macOS Glass frame tint opacity is reduced by 0.10. Horizontal tabs remain available through Chromium's existing View-menu toggle. Disable the experiment with `--disable-features=GeromeChromeUi`; this restores stock defaults for new profiles and stock strip visibility. Existing profiles retain their saved vertical-tab preference. The Tab Search command itself is retained for a future Gerome UI.

The glass tint is applied to Chromium's shared macOS Glass frame: in horizontal mode it covers the combined top-chrome surface, including the toolbar, rather than a tab-strip-only layer. This is an intentional first-pass visual experiment and should be reviewed on-device.

Both patches were applied to Chromium `61040b7900126f1ade968be7041b86b1f58ed763`; the UI patch was verified with `git apply --check` and an incremental Mac build. Keep branding and UI experiments as separate patches.

Patch rules:

- Keep patches focused.
- Prefer Gerome-owned source files over large inline upstream edits.
- Document non-trivial patches under `docs/patches/` once they exist.
- Apply using `scripts/apply-patches.sh` from the Gerome repo.
