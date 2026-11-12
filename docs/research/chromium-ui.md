# Research: Chromium UI Areas for Gerome

This document records Chromium UI areas Gerome must understand before replacing or extending the visible browser chrome.

## Verified findings from the current Chromium checkout

Inspected Chromium commit `61040b7900126f1ade968be7041b86b1f58ed763` on the EC2 Mac. Chromium already has a substantial, reversible vertical-tab implementation on macOS:

- `BrowserViewLayoutDelegate::TabStripType` distinguishes `kNone`, `kVertical`, and `kHorizontal` in `chrome/browser/ui/views/frame/layout/browser_view_layout_delegate.h`.
- `BrowserViewLayoutDelegateImpl::GetTabStripType()` selects vertical mode from `VerticalTabStripStateController`; otherwise it selects horizontal mode. On macOS, content fullscreen suppresses the strip.
- `BrowserView` constructs `VerticalTabStripRegionView`; the layout system already knows how to reserve space for it.
- The controller stores profile state using `prefs::kVerticalTabsEnabled`, registered with a default of `false` upstream in `chrome/browser/ui/tabs/tab_strip_prefs.cc`.
- macOS menu commands can toggle vertical tabs and collapse state (`chrome/browser/ui/views/frame/browser_native_widget_mac.mm`); mac-specific browser tests exist.
- Gerome's separate `0002-gerome-chrome-ui.patch` adds the `GeromeChromeUi` feature, enabled by default. New Gerome profiles default to vertical tabs, and the existing View-menu toggle still switches to horizontal tabs.
- The same patch unpins Tab Search by default and hides its button from both tab-strip contexts, including its temporary reveal while the Tab Search bubble is open. The underlying action remains intact for a future Gerome-owned UI.
- On macOS, the patch lowers `GetGlassFrameTintOpacity()` by 0.10. Chromium uses a shared Glass frame for horizontal top chrome, so this also changes the toolbar's material; vertical mode changes the Glass surface behind the side strip. This is a first-pass visual compromise, not yet a strip-only background treatment.

`GeromeChromeUi` can be turned off with `--disable-features=GeromeChromeUi` for stock defaults/visibility. The UI patch has been compiled on the EC2 Mac and copied to `~/GeromeBuild/ui-experiment/out/Gerome/Gerome.app` with the runtime libraries required to launch it locally. Visual review and the horizontal-mode toggle test are pending.

## Main UI question

How do we preserve Chromium's browser internals while replacing or suppressing the default Chrome UI?

Gerome needs to understand:

- Browser window creation.
- Tab model and tab strip presentation.
- Toolbar/omnibox layout.
- Keyboard accelerator routing.
- WebUI registration and resources.
- Extension action UI anchoring.

## Likely source areas

Expected directories to inspect:

```text
chrome/browser/ui/
chrome/browser/ui/views/
chrome/browser/ui/views/frame/
chrome/browser/ui/views/tabs/
chrome/browser/ui/views/toolbar/
chrome/browser/ui/webui/
chrome/browser/extensions/
chrome/common/
ui/views/
```

macOS-specific areas may include:

```text
chrome/browser/ui/views/frame/browser_frame_mac*
chrome/app/theme/chromium/mac/
chrome/browser/mac/
```

Exact paths may differ by Chromium revision.

## Browser window and layout

Likely concepts/classes to inspect:

- `Browser`
- `BrowserWindow`
- `BrowserView`
- `BrowserFrame`
- `ContentsWebView`
- `ToolbarView`
- `TabStrip`

Research questions:

1. Where is the tab strip constructed?
2. Where is it added to the browser view hierarchy?
3. Where is its height/visibility calculated?
4. How does layout change in fullscreen or immersive modes?
5. How does macOS titlebar/window control layout interact with top chrome?
6. Can we introduce a Gerome layout mode without deleting upstream code?

## Tab model vs tab presentation

Critical distinction:

- Keep Chromium's tab model.
- Replace or hide the visual tab presentation.

Research questions:

1. What APIs expose the current tab list?
2. How do tab activation, close, reorder, pin, group, and duplicate actions flow?
3. What observer APIs notify UI when tabs change?
4. Which objects own tab state versus just render tabs?
5. Can a Gerome sidebar observe the tab model without depending on `TabStrip` internals?

Milestone 3 sidebar should use browser/tab model APIs, not scrape visual tab strip state.

## Toolbar and omnibox

Gerome may eventually replace or heavily restyle the toolbar/omnibox area.

Research questions:

1. Can the toolbar be hidden while keeping navigation commands functional?
2. Can the omnibox be hosted in a different container?
3. How are extension action icons placed in the toolbar?
4. Where do permission/content setting icons live?
5. Which security indicators must remain visible or accessible?

Initial strategy: do not modify toolbar in Milestone 1. In Milestone 2, only inspect and minimally suppress where necessary.

## WebUI as Gerome UI host

Gerome wants product UI that can be built quickly and beautifully. Chromium WebUI may be the right host for sidebar/settings/command palette.

Research questions:

1. How are `chrome://` pages registered?
2. How are resources bundled into the binary?
3. How does WebUI call C++ browser handlers?
4. Can a WebUI surface be embedded persistently in browser chrome rather than navigated as a tab?
5. What security restrictions apply to privileged WebUI?

Likely source area:

```text
chrome/browser/ui/webui/
```

## Accelerators and commands

Gerome's shortcut system is a major product differentiator.

Research questions:

1. Where are browser command IDs declared?
2. Where are default accelerators registered?
3. How do macOS menu shortcuts relate to command execution?
4. Can Gerome intercept key events before Chromium's hardcoded accelerator map?
5. How do webpage-focused shortcuts, browser shortcuts, and extension commands conflict?

Target architecture:

```text
Key event -> Gerome keymap resolver -> command id -> Chromium browser command/action
```

But the first implementation may wrap existing Chromium commands.

## Extensions and toolbar actions

Because extension support is desirable, Gerome must preserve extension internals and eventually give extension UI a new home.

Research questions:

1. Where are extension action buttons created?
2. How are extension popups anchored to toolbar buttons?
3. What happens if toolbar visibility changes?
4. Does `chrome://extensions` still work after UI patches?
5. How does unpacked extension loading behave in Chromium builds?

Important: do not break extension background/service worker/runtime internals while changing visible chrome.

## Candidate first UI experiment

The first reversible UI experiment is now implemented in `patches/chromium/0002-gerome-chrome-ui.patch`:

1. Default fresh profiles to Chromium's existing vertical-tab mode while retaining the native horizontal/vertical View-menu toggle.
2. Reduce macOS Glass tint opacity by 0.10 for the current orientation. In horizontal mode this affects the shared top-chrome surface, including the toolbar; revisit this if a tab-strip-only surface is required.
3. Hide the Tab Search button in both strip contexts while retaining its command/action for a future Gerome-owned UI.
4. Review on the local Mac in a fresh profile, then toggle to horizontal tabs and back. Adjust tint strength based on the visual result.

Only after this baseline is evaluated should Gerome introduce a custom tab layout or sidebar. Keep the underlying `TabStripModel` and browser services intact.

Keep navigation, profiles, bookmarks, downloads, DevTools, extensions, and the underlying tab model intact. The initial goal is a safe customization seam, not a redesigned browser.

## Source inspection checklist after checkout

Run searches such as:

```bash
rg "class BrowserView" chrome/browser/ui
rg "class TabStrip" chrome/browser/ui
rg "ToolbarView" chrome/browser/ui
rg "Accelerator" chrome/browser/ui chrome/app
rg "WebUI" chrome/browser/ui/webui
rg "ExtensionAction" chrome/browser
rg "BrowserCommand" chrome/browser/ui
```

Then record exact findings in this document.
