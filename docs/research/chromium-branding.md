# Research: Chromium Branding Targets

Milestone 1's first Gerome patch should be branding-only. This document defines what to inspect after Chromium source is available.

## Branding objective for Milestone 1

Show visible Gerome identity with minimal risk.

Acceptable first proof:

- A visible string says `Gerome` somewhere reliable, such as app name/about string.
- App launches and behaves like Chromium.
- Extension page still works.

Perfect app bundle/icon/profile renaming can wait if it creates complexity.

## Likely branding surfaces

### Product/app name

Potential outputs:

- macOS menu bar app name.
- Dock app name.
- App bundle name.
- About/version UI.
- Internal product strings.

### macOS bundle metadata

Potential outputs:

- `CFBundleName`
- `CFBundleDisplayName`
- `CFBundleIdentifier`
- `CFBundleExecutable`

Be careful with bundle identifiers and profile paths. Changing them may affect signing, app launch, or user data locations.

### Icons

Potential outputs:

- `.icns` app icon.
- Resource pack icons.

Icon changes are visually satisfying but not necessary for the first proof.

### User data directory

Potential outputs:

- Chromium user profile path.
- App-specific support directory.

Changing this may be desirable eventually so Gerome does not share Chromium profile data. For Milestone 1, treat it carefully because it can interact with profiles, policies, and extension storage.

## Source searches after checkout

Run from `$CHROMIUM_ROOT`:

```bash
rg "Chromium" chrome app build components
rg "Chrome" chrome/app chrome/common chrome/browser/ui
rg "CFBundleName|CFBundleDisplayName|CFBundleIdentifier|Info.plist" .
rg "PRODUCT_NAME|product_name|app_name|channel_name" .
rg "chromium.icns|chrome.icns|app.icns" .
```

## Patch strategy

### First attempt: minimal visible string

Patch the least invasive string that proves Gerome branding without changing package mechanics.

### Second attempt: app bundle display name

If straightforward, make the macOS app display as Gerome.

### Later: icon and profile path

After first build and smoke tests:

- App icon.
- User data dir.
- Bundle identifier.

## Risks

### Breaking macOS bundle launch

Changing executable or bundle metadata incorrectly can stop the `.app` from launching.

### Profile confusion

If Gerome and Chromium share a user data directory, local testing may be confusing. If we change it too early, we might introduce subtle profile/session bugs. Decide after inspecting Chromium's user data dir handling.

### Branding too broadly

Replacing every occurrence of `Chromium` could alter internal assumptions, tests, or build outputs unnecessarily. Avoid global search/replace.

## Milestone 1 branding exit criteria

- At least one visible Gerome brand surface exists.
- The browser launches.
- Basic browsing works.
- `chrome://extensions` or equivalent works.
- Patch is small and understandable.
