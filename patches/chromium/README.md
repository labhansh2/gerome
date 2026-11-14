# Chromium Patches

Gerome Chromium patches live here in lexical application order.

`0001-branding-gerome.patch` changes Chromium's product full and short names to Gerome. It was created against Chromium commit `61040b7900126f1ade968be7041b86b1f58ed763`; the bundle ID, installer names, copyright, and icon remain unchanged.

`0002-gerome-chrome-ui.patch` adds the reversible `GeromeChromeUi` feature (enabled by default): new profiles default to vertical tabs, Tab Search is hidden from the tab strips, and macOS Glass frame tint opacity is reduced. Horizontal tabs remain available through Chromium's existing View-menu toggle. Disable the experiment with `--disable-features=GeromeChromeUi` to restore stock defaults for new profiles and stock strip visibility. Existing profiles retain their saved vertical-tab preference. The Tab Search command itself is retained for a future Gerome UI.

`0003-gerome-branding-strings.patch` changes branded English source strings to Gerome. It is not an exhaustive audit of other branding surfaces or translations.

`0004-gerome-glass-startup.patch` adjusts the glass tint to 25% and changes startup and glass eligibility behavior under `GeromeChromeUi`.

`0005-gerome-vertical-tab-strip-layout.patch` changes the macOS vertical-tab layout: an inset content surface in normal windows, edge-to-edge fullscreen content, a toolbar toggle and edge-triggered overlay when collapsed, and full-window native glass behind the margins. It retains Chromium's opaque capture fallback. The patch includes interactive layout coverage; it has not yet been built or visually verified on a running app. Check normal and fullscreen transitions, edge hover, tab drag and keyboard focus, bookmarks/side panels, horizontal tabs, website fullscreen and screen capture after building. The layout and macOS immersive-window integration are sensitive to upstream Chromium changes.

The glass tint is applied to Chromium's shared macOS Glass frame: in horizontal mode it covers the combined top-chrome surface, including the toolbar, rather than a tab-strip-only layer. This is an intentional first-pass visual experiment and should be reviewed on-device.

The patch series targets Chromium `61040b7900126f1ade968be7041b86b1f58ed763`. Keep branding and UI experiments as separate patches.

Patch rules:

- Keep patches focused.
- Prefer Gerome-owned source files over large inline upstream edits.
- Document non-trivial patches under `docs/patches/` once they exist.
- Apply using `scripts/apply-patches.sh` from the Gerome repo.
