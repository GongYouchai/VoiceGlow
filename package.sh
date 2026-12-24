#!/bin/bash
set -eu
cd "$(dirname "$0")"
./build.sh
cd build
name=VoiceFlow-v1.0
ditto -c -k --keepParent VoiceFlow.app "$name.zip"
stage=$(mktemp -d "$PWD/stage.XXXXXX")
trap 'rm -rf "$stage"' EXIT
ditto VoiceFlow.app "$stage/VoiceFlow.app"
ln -s /Applications "$stage/Applications"
hdiutil makehybrid -ov -hfs -hfs-volume-name VoiceFlow -o raw.dmg "$stage"
hdiutil convert -ov raw.dmg -format UDZO -o "$name.dmg"
hdiutil verify "$name.dmg"
unzip -tq "$name.zip"
shasum -a 256 "$name.zip" "$name.dmg" > SHA256SUMS
