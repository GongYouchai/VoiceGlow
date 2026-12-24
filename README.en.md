# VoiceFlow

[简体中文](README.md) · English

A glowing screen border and a floating timer show when a selected dictation app is listening. When dictation stops, both disappear, even if a meeting is still using the microphone.

![Illustration of the rainbow border and timer above the caret](preview.svg)

## Download v1.1

macOS 14.4 or later on Apple Silicon or Intel. The app interface is in Chinese.

[DMG](https://github.com/GongYouchai/VoiceFlow/releases/download/v1.1/VoiceFlow-v1.1.dmg) · [ZIP](https://github.com/GongYouchai/VoiceFlow/releases/download/v1.1/VoiceFlow-v1.1.zip) · [SHA-256 checksums](https://github.com/GongYouchai/VoiceFlow/releases/download/v1.1/SHA256SUMS)

1. Quit any previous copy of VoiceFlow or Typeless Glow. Open the DMG or extract the ZIP and drag VoiceFlow into Applications.
2. Launch VoiceFlow. This build is ad-hoc signed and has no Apple notarization. If macOS blocks it, verify the source and checksum first. If you trust the build, use **Open Anyway** in System Settings → Privacy & Security. You can also build from source.
3. Click the waveform in the menu bar and choose **预览 10 秒** for a ten-second preview. Orange means preview and green means a selected app is capturing audio. Closing settings leaves VoiceFlow running.

## Choose dictation apps

Open **光效设置** (settings) → **指定输入法** (dictation apps). Typeless and WeType are enabled by default. WeChat calls, Zoom, browser meetings and OBS alone do not trigger the default rules.

Choose **添加听写应用…** to add a standalone client such as a Whisper app. Choose **移除** to remove a custom app. Clear all selections to disable automatic activation. Manual previews remain available.

VoiceFlow checks Core Audio about every 120 ms for active inputs matching selected bundle IDs or their .helper processes. Unknown sources are ignored. Separate recording services and browser dictation may go undetected. Any capture by a selected app counts, so avoid adding browsers, chat clients or meeting apps. The timer measures capture time and cannot confirm transcription.

## Display and privacy

- Choose from ten effects, the primary display or all displays, and optional launch at login.
- The floating timer (显示灵动岛) can follow the caret (字), fall back to the field (框) and then the screen top (顶), or follow the pointer. Some apps do not expose caret coordinates.
- Basic effects require no microphone or Accessibility access. Grant Accessibility to VoiceFlow for caret and field tracking. **测试定位** checks WeChat and Chrome positioning for two minutes.
- Only **声波律动** requests microphone access to measure live volume. Audio goes to /dev/null. The timer waveform is decorative. VoiceFlow saves no recordings, sends no data over the network and performs no transcription.

## Build and test

Install Xcode Command Line Tools and run these commands from the repository root.

```sh
./build.sh
build/VoiceFlow.app/Contents/MacOS/VoiceFlow --test-rules
build/VoiceFlow.app/Contents/MacOS/VoiceFlow --check
open build/VoiceFlow.app
```

The first check tests matching rules. The second reports current input activity and whether a selected app matches. Run `./package.sh` to generate the ZIP, DMG and SHA256SUMS in `build/`.

## Author and license

龚有柴 · v1.1 uses [MIT + NO CLAUDE (MITNC-1.0)](LICENSE), which excludes Anthropic and related parties defined in the license. This is source-available software outside the OSI Open Source Definition. [v1.0](https://github.com/GongYouchai/VoiceFlow/tree/v1.0) retains its original MIT license.
