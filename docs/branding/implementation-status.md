# Branding implementation status

`0003-gerome-branding-strings.patch` changes Chromium's branded English source messages to Gerome; it is not an exhaustive audit of Chromium surfaces. `0004-gerome-glass-startup.patch` sets the Gerome glass tint alpha to 0.25, bypasses the ordinary startup profile picker, and keeps glass enabled during Battery Saver, fullscreen, extension themes, and across normal browser windows. The UI behavior is gated by `GeromeChromeUi`.

`scripts/apply-branding-macos.sh` generates the macOS icon resources and raster and SVG product logos from the black G concept in `gerome/resources/branding/app-icon.png`. CI runs it after applying patches. The original concepts remain in `docs/branding/concepts/`.

The packaged CI app has an isolated profile directory selected by `CrProductDirName` in its outer Info.plist: `~/Library/Application Support/Gerome/Development Builds/<run-id>-<attempt>`. Every workflow run/attempt gets a fresh profile; restarting or re-downloading the same build retains that build's data. Older profiles are not deleted. Explicit `--user-data-dir` overrides still work. Unpackaged developer builds do not receive this isolation automatically.

## Intentional UX fallback

Chromium's legacy Viz window-capture path cannot capture the native AppKit glass background. To avoid a black captured frame, glass falls back to opaque while Chromium detects that capture path. macOS accessibility settings and OS availability remain system-controlled. The horizontal glass surface is shared with the toolbar.

## Remaining verification

- Perform a visual audit of menus, About, settings, startup, and logo surfaces; not all branding lives in the two branded string resource files, and translations or other hard-coded resources can still contain Chromium branding. Preserve legitimate upstream attribution and URLs.
- Verify first-run onboarding independently of the ordinary startup profile picker; special first-run and explicit profile-selection paths remain intact.
- Test Battery Saver, multiple windows, extension themes, fullscreen, and actual screen sharing. The EC2 incremental build compiled and the packaged build ran a local headless page load with an isolated profile, but these GUI behaviors have not been verified.
- Inspect the macOS icon in Finder/Dock and product logos at small sizes; the current black G concept is a provisional selection.
