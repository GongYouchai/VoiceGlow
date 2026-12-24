#!/bin/bash
set -eu
cd "$(dirname "$0")"
app="build/VoiceGlow.app"
identity=${VOICEGLOW_SIGN_IDENTITY-}
if [[ -n "${VOICEGLOW_SIGN_IDENTITY+x}" ]]; then
  if [[ "$identity" != "Developer ID Application: "* ]] ||
     ! security find-identity -v -p codesigning | grep -Fq "\"$identity\""; then
    echo "Configured Developer ID Application identity unavailable" >&2
    exit 1
  fi
fi
version=2.11.1
sparkle="build/Sparkle-$version"
archive="$sparkle.tar.xz"
mkdir -p build
if [ ! -f "$archive" ]; then
  curl -fsSL "https://github.com/sparkle-project/Sparkle/releases/download/$version/Sparkle-$version.tar.xz" -o "$archive.tmp"
  mv "$archive.tmp" "$archive"
fi
echo "d1ab0b72bb04127d1bc3c530a65521a69399149c772d18937e4b5a18a73ade98  $archive" | shasum -a 256 -c -
mkdir -p "$sparkle" "$app/Contents/Frameworks"
tar -xf "$archive" -C "$sparkle" Sparkle.framework bin LICENSE
ditto "$sparkle/Sparkle.framework" "$app/Contents/Frameworks/Sparkle.framework"
mkdir -p "$app/Contents/MacOS"
cat > "$app/Contents/Info.plist" <<'PLIST'
<plist version="1.0"><dict>
<key>LSMinimumSystemVersion</key><string>14.4</string>
<key>CFBundleIdentifier</key><string>com.github.gongyouchai.VoiceGlow</string>
<key>CFBundleExecutable</key><string>VoiceGlow</string>
<key>CFBundleIconFile</key><string>VoiceGlow.icns</string>
<key>CFBundleName</key><string>VoiceGlow</string>
<key>CFBundleVersion</key><string>9</string>
<key>CFBundleShortVersionString</key><string>1.5</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>NSMicrophoneUsageDescription</key><string>声波律动仅在指定输入法使用麦克风时测量音量，不保存音频。</string>
<key>SUFeedURL</key><string>https://github.com/GongYouchai/VoiceGlow/releases/latest/download/appcast.xml</string>
<key>SUPublicEDKey</key><string>+9fHDikr0Ogwif7FNYZp2qSkHXzJ3ZnO4SaNeVoXfsY=</string>
<key>SURequireSignedFeed</key><true/>
<key>SUVerifyUpdateBeforeExtraction</key><true/>
<key>SURequireFeedBundleIdentifier</key><true/>
<key>CFBundleLocalizations</key><array><string>zh-Hans</string><string>en</string></array>
<key>SUEnableAutomaticChecks</key><true/>
<key>SUScheduledCheckInterval</key><integer>86400</integer>
<key>SUAutomaticallyUpdate</key><false/>
<key>SUAllowsAutomaticUpdates</key><false/>
<key>LSUIElement</key><true/>
</dict></plist>
PLIST
mkdir -p "$app/Contents/Resources"
cp LICENSE "$app/Contents/Resources/LICENSE"
cp "$sparkle/LICENSE" "$app/Contents/Resources/Sparkle-LICENSE"
icons="build/VoiceGlow.iconset"
mkdir -p "$icons"
for size in 16 32 128 256 512; do
  sips -z "$size" "$size" VoiceGlow.png --out "$icons/icon_${size}x${size}.png" >/dev/null
  sips -z "$((size * 2))" "$((size * 2))" VoiceGlow.png --out "$icons/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$icons" -o "$app/Contents/Resources/VoiceGlow.icns"
cp MenuBar.png "$app/Contents/Resources/MenuBar.png"
cp Shiba.jpg "$app/Contents/Resources/Shiba.jpg"
export CLANG_MODULE_CACHE_PATH="$PWD/build/cache"
for arch in arm64 x86_64; do
  xcrun swiftc -target "$arch-apple-macos14.4" -F "$sparkle" -Xlinker -rpath -Xlinker @executable_path/../Frameworks -O main.swift -o "build/$arch"
done
xcrun lipo -create build/arm64 build/x86_64 -output "$app/Contents/MacOS/VoiceGlow"
if [[ -n "$identity" ]]; then
  framework="$app/Contents/Frameworks/Sparkle.framework"
  nested="$framework/Versions/B"
  for target in "$nested"/XPCServices/*.xpc "$nested/Autoupdate" "$nested/Updater.app" "$framework" "$app"; do
    codesign --force --options runtime --timestamp --sign "$identity" "$target"
  done
else
  codesign -fs - "$app"
fi
codesign --verify --deep --strict --all-architectures "$app"
