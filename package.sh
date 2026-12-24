#!/bin/bash
set -eu
cd "$(dirname "$0")"
./build.sh
cd build
name=VoiceGlow-v1.4.3
ditto -c -k --keepParent VoiceGlow.app "$name.zip"
stage=$(mktemp -d "$PWD/stage.XXXXXX")
trap 'rm -rf "$stage"' EXIT
ditto VoiceGlow.app "$stage/VoiceGlow.app"
ln -s /Applications "$stage/Applications"
hdiutil makehybrid -ov -hfs -hfs-volume-name VoiceGlow -o raw.dmg "$stage"
hdiutil convert -ov raw.dmg -format UDZO -o "$name.dmg"
hdiutil verify "$name.dmg"
unzip -tq "$name.zip"
shasum -a 256 "$name.zip" "$name.dmg" > SHA256SUMS
