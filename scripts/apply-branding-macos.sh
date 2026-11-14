#!/usr/bin/env bash
# Generate Chromium's macOS app and product icon resources from Gerome artwork.
set -euo pipefail
source "$(dirname "$0")/gerome-env.sh"

if [[ "$(uname -s)" != Darwin ]]; then
  echo "macOS and Xcode's actool are required to generate app icons." >&2
  exit 1
fi
art="$GEROME_ROOT/gerome/resources/branding/app-icon.png"
theme="$CHROMIUM_ROOT/chrome/app/theme/chromium"
[[ -f "$art" && -d "$theme/mac/Assets.xcassets" ]] || {
  echo "Missing Gerome artwork or Chromium icon resources." >&2; exit 1;
}
tmp="$(mktemp -d "${TMPDIR:-/tmp}/gerome-icons.XXXXXX")"
trap 'rm -rf "$tmp"' EXIT
catalog="$tmp/Assets.xcassets"
mkdir -p "$catalog/AppIcon.appiconset" "$tmp/output"
cp "$theme/mac/Assets.xcassets/Contents.json" "$catalog/Contents.json"
cp "$theme/mac/Assets.xcassets/AppIcon.appiconset/Contents.json" "$catalog/AppIcon.appiconset/Contents.json"
for size in 16 32 64 128 256 512 1024; do
  sips -z "$size" "$size" "$art" --out "$catalog/AppIcon.appiconset/appicon_${size}.png" >/dev/null
done
xcrun actool --compile "$tmp/output" --platform macosx \
  --minimum-deployment-target 13.0 --app-icon AppIcon \
  --output-partial-info-plist "$tmp/partial.plist" "$catalog"
cp "$tmp/output/Assets.car" "$theme/mac/Assets.car"
cp "$tmp/output/AppIcon.icns" "$theme/mac/app.icns"
for size in 16 24 48 64 128 256; do
  sips -z "$size" "$size" "$art" --out "$theme/product_logo_${size}.png" >/dev/null
done
# The first-run WebUI uses a separate animated SVG, not the PNG product icons.
# Use the same artwork for both SVG resources so WebUI branding stays in sync.
encoded_icon="$(base64 < "$theme/product_logo_256.png" | tr -d '\n')"
for logo in product_logo.svg product_logo_animation.svg; do
  [[ -f "$theme/$logo" ]] || { echo "Missing Chromium resource: $theme/$logo" >&2; exit 1; }
  printf '<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="0 0 256 256"><image width="256" height="256" xlink:href="data:image/png;base64,%s"/></svg>\n' "$encoded_icon" > "$theme/$logo"
done
echo "Generated Gerome macOS app and product icons."
