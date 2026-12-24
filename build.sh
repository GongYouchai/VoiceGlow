#!/bin/bash
set -eu
cd "$(dirname "$0")"
app="build/VoiceFlow.app"
mkdir -p "$app/Contents/MacOS"
cat > "$app/Contents/Info.plist" <<'PLIST'
<plist version="1.0"><dict>
<key>LSMinimumSystemVersion</key><string>14.4</string>
<key>CFBundleIdentifier</key><string>com.github.gongyouchai.VoiceFlow</string>
<key>CFBundleExecutable</key><string>VoiceFlow</string>
<key>CFBundleName</key><string>VoiceFlow</string>
<key>CFBundleVersion</key><string>4</string>
<key>CFBundleShortVersionString</key><string>1.3</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>NSMicrophoneUsageDescription</key><string>声波律动仅在指定输入法使用麦克风时测量音量，不保存音频。</string>
<key>LSUIElement</key><true/>
</dict></plist>
PLIST
mkdir -p "$app/Contents/Resources"
cp LICENSE "$app/Contents/Resources/LICENSE"
cp Shiba.jpg "$app/Contents/Resources/Shiba.jpg"
export CLANG_MODULE_CACHE_PATH="$PWD/build/cache"
for arch in arm64 x86_64; do
  xcrun swiftc -target "$arch-apple-macos14.4" -O main.swift -o "build/$arch"
done
xcrun lipo -create build/arm64 build/x86_64 -output "$app/Contents/MacOS/VoiceFlow"
codesign -fs - "$app"
codesign --verify --strict "$app"
