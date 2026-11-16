# Chromium Patches

`series` is the authoritative application order, with paths relative to this directory. Gerome patches live under `gerome/`, grouped by concern; patches imported from other projects may live under their own source directory. Record the upstream source and revision for any imported patch. The inventory below describes the patches currently listed in `series`; update the owning entry when its patch is refined, and add an entry for each independent patch.

1. `gerome/core/0001-branding-namework.patch`
   - Changes Chromium's full and short product names to Gerome.
   - Leaves bundle ID, installer names, copyright, and icons unchanged.
   - Based on Chromium `61040b7900126f1ade968be7041b86b1f58ed763`.
   - Changes selected branded English source strings to Gerome; does not cover every branding surface or translation.

2. `gerome/ui/0002-base-ui.patch`
   - Adds the reversible, enabled-by-default `GeromeChromeUi` feature.
   - Defaults new profiles to vertical tabs and hides Tab Search buttons from tab strips; horizontal tabs remain available from View.
   - Sets the macOS Glass frame tint to 25% and adjusts startup and glass eligibility under `GeromeChromeUi`.
   - Suppresses the macOS Tab Search command while Gerome UI is enabled, including its keyboard shortcut; disabling the feature restores Chromium's command and strip visibility. Existing profiles retain their saved vertical-tab preference.

3. `gerome/ui/0003-vertical-tab-strip.patch`
   - **Adds:** macOS vertical-tab layout, collapsed-edge hover panel, toolbar collapse control, fullscreen transparent-titlebar integration, subtle resize grip, and interactive layout/transition coverage.
   - **Changes:** standard-window content is inset; fullscreen content is edge-to-edge; floating panel uses a minimum width and sits below navigation; fullscreen sidebar tint and windowed caption-control alignment are adjusted.
   - **Changes:** Gerome vertical tabs use a translucent active tile and no inactive hover tile; multi-selected tabs retain their selection feedback.
   - **Changes:** increases pinned vertical-tab border thickness by one pixel, including split tabs.
   - **Changes:** adds a small leading inset to the collapsed-strip toolbar toggle in standard windows.
   - **Changes:** adds a web-content gutter in windowed horizontal-tab mode; fullscreen remains edge-to-edge.
   - **Removes:** Chromium's separate fullscreen top-chrome hosting for always-visible Gerome navigation, the sidebar divider, and the extra fullscreen sidebar action row. Retains Chromium's opaque screen-capture fallback.
   - **Known limitation:** collapse/expand control visibility is abrupt and not yet synchronized smoothly with panel motion. The latest iteration has been built and visually reviewed; broader regression checks remain. Exercise normal/fullscreen, hover, resize, tabs, keyboard focus, side panels/bookmarks, horizontal tabs, website fullscreen, toolbar-preference changes, and screen capture.

## Notes

- The glass tint uses Chromium's shared macOS Glass frame. In horizontal mode it covers combined top chrome, including the toolbar, rather than a tab-strip-only layer; this remains a visual experiment.
- The ordered patch series targets Chromium `61040b7900126f1ade968be7041b86b1f58ed763`.
- Keep branding and browser-UI experiments as separate feature patches.

Patch rules:

- Keep patches focused.
- Prefer Gerome-owned source files over large inline upstream edits.
- Document non-trivial patches under `docs/patches/` once they exist.
- Apply using `scripts/apply-patches.sh` from the Gerome repo.
