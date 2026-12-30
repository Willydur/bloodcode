#!/bin/sh
# Builds Bloodcode.app for Apple Silicon and Intel Macs, with its typefaces and icon inside, and
# the installer dist/Bloodcode-<version>.dmg.
set -eu
cd "$(dirname "$0")/.."
PATH="$HOME/.blood/bin:$PATH"
version=$(sed -n 's/^    version: "\(.*\)"/\1/p' package.blood)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
blood build bloodcode.main -o bloodcode
blood build bloodcode.main --target x86_64-apple-darwin -o "$tmp/intel"
app=Bloodcode.app
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources/fonts"
lipo -create bloodcode "$tmp/intel" -output "$app/Contents/MacOS/bloodcode"
cp assets/fonts/* "$app/Contents/Resources/fonts/"
cp assets/Bloodcode.icns LICENSE THIRD-PARTY-NOTICES.md "$app/Contents/Resources/"
cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>Bloodcode</string>
<key>CFBundleIdentifier</key><string>local.bloodcode</string>
<key>CFBundleExecutable</key><string>bloodcode</string>
<key>CFBundleIconFile</key><string>Bloodcode</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$version</string>
<key>CFBundleVersion</key><string>1</string>
<key>CFBundleDevelopmentRegion</key><string>fr</string>
<key>LSMinimumSystemVersion</key><string>15.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
codesign --force --sign - "$app"
# The disk image: drag the application onto the Applications folder.
mkdir -p "$tmp/image" dist
cp -R "$app" "$tmp/image/"
ln -s /Applications "$tmp/image/Applications"
hdiutil create -quiet -ov -volname Bloodcode -srcfolder "$tmp/image" -format UDZO "dist/Bloodcode-$version.dmg"
echo "dist/Bloodcode-$version.dmg"
