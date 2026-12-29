#!/bin/bash
set -eu
cd "$(dirname "$0")"
source ./signing.sh
profile=${VOICEGLOW_NOTARY_PROFILE:-VoiceGlow}
if [[ -n "$identity" ]]; then
  xcrun notarytool history --keychain-profile "$profile" >/dev/null
fi
./build.sh
cd build
name=VoiceGlow-v1.5.2
notarize() {
  xcrun notarytool submit "$1" --keychain-profile "$profile" --wait
  xcrun stapler staple "$2"
  xcrun stapler validate "$2"
}
if [[ -n "$identity" ]]; then
  ditto -c -k --keepParent VoiceGlow.app "$name-notary.zip"
  notarize "$name-notary.zip" VoiceGlow.app
  spctl --assess --type execute --verbose=2 VoiceGlow.app
fi
ditto -c -k --keepParent VoiceGlow.app "$name.zip"
stage=$(mktemp -d "$PWD/stage.XXXXXX")
trap 'rm -rf "$stage"' EXIT
ditto VoiceGlow.app "$stage/VoiceGlow.app"
ln -s /Applications "$stage/Applications"
# makehybrid adds FinderInfo inside signed bundles, breaking strict validation.
hdiutil create -ov -volname VoiceGlow -fs HFS+ -srcfolder "$stage" -format UDZO "$name.dmg"
if [[ -n "$identity" ]]; then
  codesign --force --timestamp --sign "$identity" "$name.dmg"
  notarize "$name.dmg" "$name.dmg"
  codesign --verify --strict "$name.dmg"
fi
hdiutil verify "$name.dmg"
unzip -tq "$name.zip"
shasum -a 256 "$name.zip" "$name.dmg" > SHA256SUMS
