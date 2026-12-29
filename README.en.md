<img src="VoiceGlow.png" width="112" alt="VoiceGlow">

# VoiceGlow

[Chinese](README.md) · English

**The animated border shows which display you’re typing on. The timer beside the text cursor shows how long you’ve been speaking.** Both disappear when your selected dictation app stops listening.

## One animated border across multiple displays

![Animated illustration of the cursor moving from a document to a chat and back. The light trail and timer follow it while the other border stays still.](dual-display.en.gif)

Write on the left display while reading on the right. The left border animates while the right stays softly lit and still. Click into a chat field on the right and the animation moves there. Even when a window spans two displays, the animation follows the text cursor whenever the app reports its position.

## A floating timer that follows the text cursor

The timer stays close to where your words appear. It follows you to a new line, back to an earlier paragraph, or across to another display. Near the top edge, it shifts below the cursor so you can keep reading while checking the recording time.

**The timer steps aside** when the pointer approaches and returns when it moves away. Native menus appear above the timer. Its background is slightly translucent and clicks pass through.

**To try both features**, [enable Accessibility](#verify-accessibility-access), select all displays in effect settings, turn on the floating timer and choose three-level tracking. If an app doesn’t report the cursor position, the timer follows the input field or falls back to the top of the screen.

![Illustration of the rainbow border and timer above the caret](preview.en.svg)

## Download v1.5.4

> **Enable Accessibility once. Routine updates should keep it enabled.** In our test, we updated from v1.5.1 to v1.5.2 using the in-app updater. After relaunch, the Accessibility indicator stayed green without another permission prompt.

macOS 14.4 or later on Apple Silicon or Intel. The app interface is in Chinese.

[DMG](https://github.com/GongYouchai/VoiceGlow/releases/download/v1.5.4/VoiceGlow-v1.5.4.dmg) · [ZIP](https://github.com/GongYouchai/VoiceGlow/releases/download/v1.5.4/VoiceGlow-v1.5.4.zip) · [SHA-256 checksums](https://github.com/GongYouchai/VoiceGlow/releases/download/v1.5.4/SHA256SUMS)

1. If upgrading from VoiceFlow, disable launch at login in the old app and quit it. VoiceGlow imports effect and dictation preferences on first launch. Check launch at login and Accessibility again after upgrading. Open the DMG or extract the ZIP and drag VoiceGlow into Applications.
2. Launch VoiceGlow. Official builds use Developer ID signing. Both the app and DMG include Apple notarization tickets. When upgrading from v1.5 or earlier, macOS may ask you to grant Accessibility or Microphone access again.
3. Click the black-on-white waveform icon in the menu bar and choose the preview command for a ten-second preview. Orange means preview and green means a selected app is capturing audio. Closing settings leaves VoiceGlow running.

<img src="MenuBar.png" alt="VoiceGlow" width="56"> Menu bar icon. An orange dot in the top right indicates an available update.

The settings banner pairs the VoiceGlow name and version with a glowing waveform. The footer pairs the Shiba Inu avatar with the author’s name, GONG YOUCHAI. Hover over the black-on-white waveform icon to see the version or choose About from its menu.

**Accessibility is required for full caret and field tracking.** Use the blue Accessibility button to open System Settings and enable VoiceGlow. The prompt then moves to the bottom as a small green checkmark.

## In-app updates

Upgrading from VoiceFlow or VoiceGlow v1.4 requires a manual install. Starting with v1.4.1, VoiceGlow checks daily by default. Click the menu bar icon and choose the update command above About to check now. The checkbox below the command toggles automatic checks. Follow the prompts to install and relaunch. macOS may require administrator approval.

[Sparkle](https://sparkle-project.org/) verifies the signed feed and ZIP. Move VoiceGlow into Applications before updating.

## Choose dictation apps

Open the first menu item (effect settings) and use the dictation app picker. Fresh installations select all 21 presets. Upgrades keep saved selections. Check any new apps you want to enable.

- Chinese input methods include WeType, Doubao IME, Qianwen IME, Sogou and Baidu.
- Standalone apps include Typeless, Wispr Flow, Superwhisper, Aqua Voice, Willow Voice, Monologue, VoiceInk, Handy, MacWhisper, Whispering, TypeWhisper, HyperWhisper, OpenSuperWhisper, BetterWispr, EnviousWispr, Buzz.

Whisper is a model. Select the client that runs it. The last picker item adds another standalone app. Clear all selections to disable automatic activation. Manual previews remain available.

Every 120 ms VoiceGlow checks Core Audio. A selected app, its .helper process or the Qianwen IME service must be capturing audio. As of v1.4.2, concurrent macOS CoreSpeech input no longer interrupts Typeless. CoreSpeech alone never activates the border. A concurrent call, browser or unknown input suppresses the overlay. Common calling apps are blocked even if selected.

Muted calls, listen-only meetings and meeting recordings inside a selected client cannot be distinguished reliably. Quit VoiceGlow for guaranteed silence throughout a meeting. Presets are based on bundle identifiers. Individual clients may use separate audio services and have not all been tested.

## Permissions and privacy

### Verify Accessibility access

1. Open System Settings → Privacy & Security → Accessibility and enable **VoiceGlow**. If missing, use the plus button to add it from Applications.
2. If macOS shows the warning below, read each item. **All five buttons say Revoke when all five are allowed. Leave them as shown.** These capabilities include access to sensitive data and keystrokes. Only choose the override at the bottom left if you trust this build and accept the risks. Otherwise choose Cancel and use basic borders.
3. Return to VoiceGlow and look for the green Accessibility checkmark above the author’s name. Start a ten-second preview, switch back to a text field and move the caret to check tracking.

<img src="accessibility-en.svg" width="600" alt="Illustration of the macOS warning with five Revoke buttons and the override at bottom left">

The illustration shows full access. Wording varies by macOS version. The effect of disabling each individual item has not been tested. See [Apple’s Accessibility guidance](https://support.apple.com/en-qa/guide/mac-help/mh43185/mac).

### VoiceGlow permissions

Open the first item in the menu bar menu to see both permissions in the main settings window. Only pending requests appear at the top. Each granted permission moves to the footer with a green checkmark. The window shrinks automatically. Microphone access is optional.

- Basic borders need neither permission. Accessibility lets the timer follow the caret or field. Pointer and screen-top modes are also available.
- Only the sound-reactive effect uses microphone access to measure volume. Audio goes to /dev/null. VoiceGlow does not save recordings, upload audio or typed text, or transcribe speech. Update checks and downloads connect to GitHub.
- Settings include ten effects, display selection and launch at login.

## Build and test

Local builds default to ad-hoc signing. For release builds, set `VOICEGLOW_SIGN_IDENTITY` to the full Developer ID Application identity and keep the team and bundle ID consistent. Store notarization credentials in Keychain with `notarytool store-credentials`. The default profile is `VoiceGlow`. Override it with `VOICEGLOW_NOTARY_PROFILE`. For Developer ID builds, `./package.sh` notarizes and staples both the app and the DMG.

The first build downloads Sparkle 2.11.1 and verifies its SHA-256 checksum. Install Xcode Command Line Tools and run these commands from the repository root.

```sh
./build.sh
build/VoiceGlow.app/Contents/MacOS/VoiceGlow --test-rules
build/VoiceGlow.app/Contents/MacOS/VoiceGlow --check
open build/VoiceGlow.app
```

The first check tests matching rules. The second reports current input activity and whether a selected app matches. Run `./package.sh` to generate the ZIP, DMG and SHA256SUMS in `build/`.

## Author and license

GONG YOUCHAI · v1.5.4 uses [MIT + NO CLAUDE (MITNC-1.0)](LICENSE), which excludes Anthropic and related parties defined in the license. This is source-available software outside the OSI Open Source Definition. [v1.0](https://github.com/GongYouchai/VoiceGlow/tree/v1.0) retains its original MIT license.
