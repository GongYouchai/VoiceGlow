#!/bin/bash
# Maintainer only. Run after package.sh and attach appcast.xml to the same release.
set -eu
cd "$(dirname "$0")/build"
tools=Sparkle-2.11.1/bin
account=GongYouchai.VoiceGlow
plist=VoiceGlow.app/Contents/Info.plist
version=$(plutil -extract CFBundleShortVersionString raw "$plist")
test "$("$tools/generate_keys" --account "$account" -p)" = "$(plutil -extract SUPublicEDKey raw "$plist")"
shasum -a 256 -c SHA256SUMS
stage=$(mktemp -d "$PWD/feed.XXXXXX")
trap 'rm -rf "$stage"' EXIT
zip="VoiceGlow-v$version.zip"
# Verify the actual release artifacts before signing the update feed.
unpacked="$stage/unpacked"
ditto -x -k "$zip" "$unpacked"
app="$unpacked/VoiceGlow.app"
test "$(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist")" = "$version"
codesign --verify --deep --strict --all-architectures "$app"
xcrun stapler validate "$app"
spctl --assess --type execute --verbose=2 "$app"
xcrun stapler validate "VoiceGlow-v$version.dmg"
cp "$zip" "$stage/"
"$tools/generate_appcast" --account "$account" --download-url-prefix "https://github.com/GongYouchai/VoiceGlow/releases/download/v$version/" --link "https://github.com/GongYouchai/VoiceGlow/releases/tag/v$version" "$stage"
"$tools/sign_update" --account "$account" --verify "$stage/appcast.xml"
signature=$(xmllint --xpath 'string(//enclosure/@*[local-name()="edSignature"])' "$stage/appcast.xml")
"$tools/sign_update" --account "$account" --verify "$zip" "$signature"
cp "$stage/appcast.xml" appcast.xml
