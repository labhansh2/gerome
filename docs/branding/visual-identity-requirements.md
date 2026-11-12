# Gerome visual identity: persistent tinted glass

**Status: product requirement; implementation change required.**

Gerome's tinted macOS glass across the visible browser chrome is a core part of its visual identity, not a best-effort effect. The browser should keep the tinted-glass treatment on every visible browser window, rather than silently switching to an opaque frame because Chromium changes runtime state.

## Required behavior

- Keep tinted glass on visible browser chrome while Battery Saver is active.
- Allow glass on all normal Gerome windows, not only the most recently activated window.
- Do not disable glass solely because a window is fullscreen, uses an extension theme, or is involved in window capture. If chrome is visible (for example, a fullscreen toolbar overlay), it should retain the treatment.
- Keep the app's native glass/tint consistent when the window is activated or deactivated. Theme colors may adapt, but should not make the material appear to disappear.
- Preserve the glass in the vertical tab area and in the horizontal tab/toolbar frame.

A Chromium implementation change is required: decouple the on-screen glass from power-saving and window-eligibility decisions. For capture, separate the local UI appearance from the captured output; Chromium currently turns off glass because its Viz frame capture does not include the native AppKit glass background and could otherwise capture black. The desired approach is to keep the local frame glass while making capture output render a suitable deterministic background, if feasible.

## Current Chromium behavior to change

At the pinned Chromium revision `61040b7900126f1ade968be7041b86b1f58ed763`:

- `GlassFrameService::IsGlassFrameAllowed()` rejects glass while Battery Saver is active or any tracked web contents is capturing a window (`chrome/browser/ui/views/frame/glass_frame_service.cc`).
- `GlassFrameService::kMaxGlassWindows` is `1`; only the most recently activated eligible normal browser window can receive glass.
- `IsBrowserEligibleForGlass()` rejects fullscreen windows and windows using an extension theme.
- On macOS 26+, `BrowserNativeWidgetMac::UpdateGlassEligibility(false)` switches the NSWindow/compositor back to opaque and removes the native glass background (`chrome/browser/ui/views/frame/browser_native_widget_mac.mm`).
- The Glass Frame feature itself must be enabled and the OS must be macOS 26 or later (`ui/base/ui_base_features.cc`).

Gerome's current `GeromeChromeUi` patch does **not** change these eligibility rules. It only subtracts `0.10` from Chromium's theme tint alpha in `GetGlassFrameTintOpacity()`. That changes how translucent the glass looks; it cannot prevent Chromium from replacing the glass frame with an opaque one. The tint also varies with light/dark theme, horizontal/vertical layout, and whether multiple profiles are open.

## Validation criteria for the future change

Test that visible tinted glass remains present while:

- Battery Saver is switched on and off.
- Two or more normal browser windows are alternately activated.
- Browser or tab fullscreen is entered/exited, including any state where chrome remains visible.
- An extension theme is applied and removed.
- A site starts and stops window capture/screen sharing.
- The browser window is activated/deactivated and the system switches light/dark appearance.

Check macOS Accessibility > Display > Reduce transparency separately. It is a system-level accessibility choice and should not be overridden without an explicit design decision; the goal is for Gerome's own runtime states not to discard the glass treatment.
