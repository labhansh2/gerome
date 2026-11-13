# Gerome visual identity: persistent tinted glass

**Status: initial implementation compiled; GUI verification outstanding.**

Gerome's tinted macOS glass across the visible browser chrome is a core part of its visual identity, not a best-effort effect. The browser should keep the tinted-glass treatment on every visible browser window, rather than silently switching to an opaque frame because Chromium changes runtime state.

## Required behavior

- Keep tinted glass on visible browser chrome while Battery Saver is active.
- Allow glass on all normal Gerome windows, not only the most recently activated window.
- Keep glass when a window is fullscreen or uses an extension theme where this does not compromise usability. Prefer a solid or less translucent fallback when necessary for a usable experience, including window capture.
- Keep the app's native glass/tint consistent when the window is activated or deactivated. Theme colors may adapt, but should not make the material appear to disappear.
- Preserve the glass in the vertical tab area and in the horizontal tab/toolbar frame.

Chromium's glass eligibility has been adjusted in the Gerome experiment. For capture, the current implementation retains Chromium's opaque fallback: Viz frame capture may otherwise omit the native AppKit glass background and render it black. A future capture-safe solution could preserve glass on screen while rendering a suitable captured background.

## Current Chromium behavior to change

At the pinned Chromium revision `61040b7900126f1ade968be7041b86b1f58ed763`:

- `GlassFrameService::IsGlassFrameAllowed()` rejects glass while Battery Saver is active or any tracked web contents is capturing a window (`chrome/browser/ui/views/frame/glass_frame_service.cc`).
- `GlassFrameService::kMaxGlassWindows` is `1`; only the most recently activated eligible normal browser window can receive glass.
- `IsBrowserEligibleForGlass()` rejects fullscreen windows and windows using an extension theme.
- On macOS 26+, `BrowserNativeWidgetMac::UpdateGlassEligibility(false)` switches the NSWindow/compositor back to opaque and removes the native glass background (`chrome/browser/ui/views/frame/browser_native_widget_mac.mm`).
- The Glass Frame feature itself must be enabled and the OS must be macOS 26 or later (`ui/base/ui_base_features.cc`).

With `GeromeChromeUi` enabled, the follow-up patch sets tint alpha to `0.60` and bypasses the Battery Saver, window-count, fullscreen, and extension-theme eligibility checks. It deliberately retains the opaque fallback for affected capture paths. The glass feature and macOS availability checks still apply.

## Validation criteria for the future change

Test that visible tinted glass remains present while:

- Battery Saver is switched on and off.
- Two or more normal browser windows are alternately activated.
- Browser or tab fullscreen is entered/exited, including any state where chrome remains visible.
- An extension theme is applied and removed.
- A site starts and stops window capture/screen sharing: verify readable captured output and the opaque fallback where required.
- The browser window is activated/deactivated and the system switches light/dark appearance.

Check macOS Accessibility > Display > Reduce transparency separately. It is a system-level accessibility choice and should not be overridden without an explicit design decision; the goal is for Gerome's own runtime states not to discard the glass treatment.
