# VoiceFlow

[Chinese](README.md) · English

**The animated border shows which display you’re typing on. The timer beside the text cursor shows how long you’ve been speaking.** Both disappear when your selected dictation app stops listening.

## One animated border across multiple displays

![Animated illustration of the cursor moving from a document to a chat and back. The light trail and timer follow it while the other border stays still.](dual-display.en.gif)

Write on the left display while reading on the right. The left border animates while the right stays softly lit and still. Click into a chat field on the right and the animation moves there. Even when a window spans two displays, the animation follows the text cursor whenever the app reports its position.

## A floating timer that follows the text cursor

The timer stays close to where your words appear. It follows you to a new line, back to an earlier paragraph, or across to another display. Near the top edge, it shifts below the cursor so you can keep reading while checking the recording time.

**To try both features**, [enable Accessibility](#verify-accessibility-access), select all displays in effect settings, turn on the floating timer and choose three-level tracking. If an app doesn’t report the cursor position, the timer follows the input field or falls back to the top of the screen.

![Illustration of the rainbow border and timer above the caret](preview.en.svg)

## Download v1.3

macOS 14.4 or later on Apple Silicon or Intel. The app interface is in Chinese.

[DMG](https://github.com/GongYouchai/VoiceFlow/releases/download/v1.3/VoiceFlow-v1.3.dmg) · [ZIP](https://github.com/GongYouchai/VoiceFlow/releases/download/v1.3/VoiceFlow-v1.3.zip) · [SHA-256 checksums](https://github.com/GongYouchai/VoiceFlow/releases/download/v1.3/SHA256SUMS)

1. Quit any previous copy of VoiceFlow or Typeless Glow. Open the DMG or extract the ZIP and drag VoiceFlow into Applications.
2. Launch VoiceFlow. This build is ad-hoc signed and has no Apple notarization. If macOS blocks it, verify the source and checksum first. If you trust the build, use **Open Anyway** in System Settings → Privacy & Security. You can also build from source.
3. Click the waveform in the menu bar and choose the preview command for a ten-second preview. Orange means preview and green means a selected app is capturing audio. Closing settings leaves VoiceFlow running.

The settings header shows the Shiba Inu avatar and version. Hover over the waveform to see the version or choose About from its menu.

**Accessibility is required for full caret and field tracking.** Use the button in the orange banner to open System Settings and enable VoiceFlow. The banner turns green when access is granted.

## Choose dictation apps

Open the first menu item (effect settings) and use the dictation app picker. Fresh installations select all 21 presets. Upgrades keep saved selections. Check any new apps you want to enable.

- Chinese input methods include WeType, Doubao IME, Qianwen IME, Sogou and Baidu.
- Standalone apps include Typeless, Wispr Flow, Superwhisper, Aqua Voice, Willow Voice, Monologue, VoiceInk, Handy, MacWhisper, Whispering, TypeWhisper, HyperWhisper, OpenSuperWhisper, BetterWispr, EnviousWispr, Buzz.

Whisper is a model. Select the client that runs it. The last picker item adds another standalone app. Clear all selections to disable automatic activation. Manual previews remain available.

Every 120 ms VoiceFlow checks Core Audio. All active external inputs must belong to selected bundle IDs, their .helper processes or the Qianwen IME service. A concurrent call, browser or unknown input suppresses the overlay. Common calling apps are blocked even if selected.

Muted calls, listen-only meetings and meeting recordings inside a selected client cannot be distinguished reliably. Quit VoiceFlow for guaranteed silence throughout a meeting. Presets are based on bundle identifiers. Individual clients may use separate audio services and have not all been tested.

## Permissions and privacy

### Verify Accessibility access

1. Open System Settings → Privacy & Security → Accessibility and enable **VoiceFlow**. If missing, use the plus button to add it from Applications.
2. If macOS shows the warning below, read each item. **All five buttons say Revoke when all five are allowed. Leave them as shown.** These capabilities include access to sensitive data and keystrokes. Only choose the override at the bottom left if you trust this build and accept the risks. Otherwise choose Cancel and use basic borders.
3. Return to VoiceFlow and look for the green confirmation banner. Start a ten-second preview, switch back to a text field and move the caret to check tracking.

<img src="accessibility-en.svg" width="600" alt="Illustration of the macOS warning with five Revoke buttons and the override at bottom left">

The illustration shows full access. Wording varies by macOS version. The effect of disabling each individual item has not been tested. See [Apple’s Accessibility guidance](https://support.apple.com/en-qa/guide/mac-help/mh43185/mac).

### VoiceFlow permissions

Choose **Permissions** from the waveform menu. Microphone access is separate and only needed for the sound-reactive effect.

![VoiceFlow permissions window](permissions-en.png)

- Basic borders need neither permission. Accessibility lets the timer follow the caret or field. Pointer and screen-top modes are also available.
- Only the sound-reactive effect uses microphone access to measure volume. Audio goes to /dev/null. VoiceFlow saves no recordings, sends no data over the network and performs no transcription.
- Settings include ten effects, display selection and launch at login.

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

Gong Youchai · v1.3 uses [MIT + NO CLAUDE (MITNC-1.0)](LICENSE), which excludes Anthropic and related parties defined in the license. This is source-available software outside the OSI Open Source Definition. [v1.0](https://github.com/GongYouchai/VoiceFlow/tree/v1.0) retains its original MIT license.
