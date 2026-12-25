#!/bin/sh
set -e
cd "$(dirname "$0")"
app="build.noindex/No Refunds.app"
swift build -c release
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
xcrun actool AppIcon.icon --compile "$app/Contents/Resources" --app-icon AppIcon --platform macosx \
    --minimum-deployment-target 14.0 --output-partial-info-plist build.noindex/icon.plist > /dev/null
cp Info.plist "$app/Contents/Info.plist"
# SwiftPM stamps the oldest supported macOS as the SDK, which makes macOS draw the old control style.
vtool -set-build-version macos 14.0 "$(xcrun --show-sdk-version)" -replace \
    -output "$app/Contents/MacOS/NoRefunds" "$(swift build -c release --show-bin-path)/NoRefunds"
codesign --force --sign - "$app"
touch "$app"
echo "Built $app"
