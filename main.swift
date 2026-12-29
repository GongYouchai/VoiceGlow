import AVFoundation
import ApplicationServices
import Cocoa
import Sparkle
import CoreAudio
import ServiceManagement
import UniformTypeIdentifiers

func readProperty<T>(_ id: AudioObjectID, _ key: AudioObjectPropertySelector, _ result: inout T)
  -> Bool
{
  var addr = AudioObjectPropertyAddress(
    mSelector: key, mScope: kAudioObjectPropertyScopeGlobal, mElement: 0)
  var size = UInt32(MemoryLayout<T>.size)
  return withUnsafeMutablePointer(to: &result) {
    AudioObjectGetPropertyData(id, &addr, 0, nil, &size, $0) == 0
  }
}
let presets = [
  "com.bytedance.inputmethod.doubaoime": "豆包输入法",
  "com.qianwen.inputmethod.desktopime": "千问输入法",
  "com.sogou.inputmethod.sogou": "搜狗输入法",
  "com.baidu.inputmethod.BaiduIM": "百度输入法",
  "com.electron.wispr-flow": "Wispr Flow",
  "com.superduper.superwhisper": "Superwhisper",
  "com.goodsnooze.MacWhisper": "MacWhisper",
  "com.prakashjoshipax.VoiceInk": "VoiceInk",
  "com.pais.handy": "Handy",
  "com.electron.aqua-voice": "Aqua Voice",
  "com.seewillow.WillowMac": "Willow Voice",
  "com.bradenwong.whispering": "Whispering",
  "com.typewhisper.mac": "TypeWhisper",
  "com.hyperwhisper.hyperwhisper": "HyperWhisper",
  "ru.starmel.OpenSuperWhisper": "OpenSuperWhisper",
  "org.betterwispr.app": "BetterWispr",
  "com.enviouswispr.app": "EnviousWispr",
  "com.zeitalabs.jottleai": "Monologue",
  "com.chidiwilliams.buzz": "Buzz",
  "now.typeless.desktop": "Typeless", "com.tencent.inputmethod.wetype": "微信输入法"]
let preferenceKey = "dictationAppsV1"
// Carry over only VoiceFlow preferences used by the current app.
func migratePreferences(_ defaults: UserDefaults) {
  guard !defaults.bool(forKey: "didMigrateToVoiceGlow") else { return }
  let legacy = defaults.persistentDomain(forName: "com.github.gongyouchai.VoiceFlow") ?? [:]
  for key in [preferenceKey, "tierPosition", "scope", "effect", "hideIsland", "v3"] {
    if defaults.object(forKey: key) == nil, let value = legacy[key] {
      defaults.set(value, forKey: key)
    }
  }
  defaults.set(true, forKey: "didMigrateToVoiceGlow")
}
if !CommandLine.arguments.contains("--test-rules") {
  migratePreferences(.standard)
}

func selectedApps() -> [String: String] {
  UserDefaults.standard.dictionary(forKey: preferenceKey) as? [String: String] ?? presets
}

// These clients must not become triggers through custom or previously saved selections.
let blocked = [
  "com.tencent.xinwechat", "com.tencent.meeting", "us.zoom.xos", "com.microsoft.teams",
  "com.microsoft.teams2", "com.apple.facetime", "com.apple.telephonyutilities.callservicesd",
  "com.google.chrome", "com.apple.safari", "com.apple.webkit", "org.mozilla.firefox",
  "com.microsoft.edgemac", "com.hnc.discord", "com.tinyspeck.slackmacgap",
  "com.obsproject.obs-studio", "net.whatsapp.whatsapp", "ru.keepcoder.telegram",
  "com.bytedance.macos.feishu", "com.alibaba.dingtalkmac", "com.cisco.webexmeetingsapp",
  "com.tencent.qq", "com.tencent.wemeet", "com.microsoft.skypeforbusiness"
]
func excluded(_ id: String) -> Bool {
  let value = id.lowercased()
  return blocked.contains { value == $0 || value.hasPrefix($0 + ".") }
}

func matches(_ bundle: String, _ allowed: Set<String>) -> Bool {
  guard !bundle.isEmpty, !excluded(bundle) else { return false }
  return allowed.contains(bundle)
    || (bundle == "com.qianwen.inputmethod.desktopime.service" && allowed.contains("com.qianwen.inputmethod.desktopime"))
    || allowed.contains { bundle.hasPrefix($0 + ".helper.") || bundle == $0 + ".helper" }
}

func shouldShow(_ sources: [String], _ allowed: Set<String>) -> Bool {
  // CoreSpeech may start alongside dictation. It cannot trigger the overlay by itself.
  var foundDictation = false
  for source in sources where source != "com.apple.CoreSpeech" {
    guard matches(source, allowed) else { return false }
    foundDictation = true
  }
  return foundDictation
}

if CommandLine.arguments.contains("--test-rules") {
  let ids = Set(presets.keys)
  for id in [
    "now.typeless.desktop", "now.typeless.desktop.helper.Renderer",
    "com.tencent.inputmethod.wetype",
  ] {
    precondition(matches(id, ids))
    precondition(!matches(id, []))
  }
  for id in [
    "", "com.tencent.xinWeChat", "us.zoom.xos", "com.google.Chrome", "com.microsoft.teams2",
    "com.obsproject.obs-studio", "now.typeless.desktop2", "com.tencent.inputmethod.wetypefake",
    "com.github.gongyouchai.VoiceGlow",
  ] {
    precondition(!matches(id, ids))
  }
  precondition(matches("example.whisper", ["example.whisper"]))
  precondition(!shouldShow([], ids))
  precondition(shouldShow(["com.qianwen.inputmethod.desktopime.service"], ids))
  for id in ids {
    precondition(shouldShow([id, id + ".helper.Renderer"], ids))
    precondition(!shouldShow([id + ".fake"], ids))
    for other in blocked + ["", "unknown.audio"] {
      precondition(!shouldShow([id, other], ids))
      precondition(!shouldShow([other, id], ids))
    }
  }
  for id in blocked {
    precondition(!shouldShow([id], [id]))
    precondition(!shouldShow([id + ".helper"], [id]))
  }
  let speech = "com.apple.CoreSpeech"
  let helper = "now.typeless.desktop.helper"
  precondition(!shouldShow([speech, speech], [speech]))
  precondition(!shouldShow([speech, helper], []))
  precondition(shouldShow([helper, speech], ids))
  precondition(shouldShow([speech, helper, speech], ids))
  for other in blocked + ["com.tencent.xinWeChat", "com.tencent.meeting", "", "unknown.audio", speech + ".helper"] {
    precondition(!shouldShow([speech, other], ids))
    precondition(!shouldShow([speech, helper, other], ids))
    precondition(!shouldShow([other, helper, speech], ids))
  }
  var samples: [[String]?] = [nil, [helper, speech], ["com.tencent.meeting", helper], nil, nil]
  precondition(listening(ids) { samples.removeFirst() })
  precondition(!listening(ids) { samples.removeFirst() })
  precondition(samples.count == 2)
  precondition(!listening(ids) { samples.removeFirst() })
  precondition(samples.isEmpty)
  let screen = CGRect(x: -1440, y: -200, width: 1440, height: 900)
  for y in [40.0, 450, 833] {
    let home = CGPoint(x: 720, y: y)
    let cursor = CGPoint(x: screen.minX + 720, y: screen.minY + y)
    let moved = avoidPointer(home, screen, cursor)
    precondition(moved.y == y && abs(moved.x - home.x) >= 216)
    let narrow = CGRect(x: 0, y: 0, width: 320, height: 900)
    let center = CGPoint(x: 160, y: y)
    let shifted = avoidPointer(center, narrow, center)
    precondition(abs(shifted.y - y) >= 60 && (34...846).contains(shifted.y))
    precondition(avoidPointer(home, screen, .zero) == home)
  }
  for ax in [false, true] {
    for mic in [false, true] {
      let layout = PermissionState(accessibility: ax, microphone: mic)
      precondition(layout.height == (ax && mic ? 576 : (ax || mic ? 638 : 660)))
    }
  }
  print("PASS: four permission layouts")
  print("PASS: island avoids pointer at both edges and on offset displays")
  print("PASS: CoreSpeech coexistence, call priority and snapshot retries")
  print("PASS: \(ids.count) presets, concurrent input and call exclusions")
  exit(0)
}

func activeSources() -> [String]? {
  var addr = AudioObjectPropertyAddress(
    mSelector: kAudioHardwarePropertyProcessObjectList, mScope: kAudioObjectPropertyScopeGlobal,
    mElement: 0)
  var size: UInt32 = 0
  guard AudioObjectGetPropertyDataSize(1, &addr, 0, nil, &size) == 0, size > 0 else { return nil }
  var ids = [UInt32](repeating: 0, count: Int(size) / 4)
  guard AudioObjectGetPropertyData(1, &addr, 0, nil, &size, &ids) == 0 else { return nil }
  var sources = [String]()
  for id in ids.prefix(Int(size) / 4) {
    // Ignore our optional volume meter so it cannot keep the overlay alive.
    var active: UInt32 = 0
    guard readProperty(id, kAudioProcessPropertyIsRunningInput, &active) else { return nil }
    guard active != 0 else { continue }
    var pid: pid_t = 0
    guard readProperty(id, kAudioProcessPropertyPID, &pid) else { return nil }
    if pid == ProcessInfo.processInfo.processIdentifier { continue }
    var name: Unmanaged<CFString>?
    let audioID =
      readProperty(id, kAudioProcessPropertyBundleID, &name)
      ? name?.takeRetainedValue() as String? : nil
    let bundle =
      audioID.flatMap { $0.isEmpty ? nil : $0 } ?? NSRunningApplication(processIdentifier: pid)?
      .bundleIdentifier ?? ""
    sources.append(bundle)
  }
  return sources
}

func listening(_ allowed: Set<String>, read: () -> [String]? = activeSources) -> Bool {
  // Retry a failed snapshot once if Core Audio processes changed during enumeration.
  // Never reuse a previous positive decision or retry a valid blocked result.
  guard !allowed.isEmpty, let sources = read() ?? read() else { return false }
  if CommandLine.arguments.contains("--check") {
    for source in sources { print("Input", source) }
  }
  return shouldShow(sources, allowed)
}
if CommandLine.arguments.contains("--check") {
  print(listening(Set(selectedApps().keys)))
  exit(0)
}
private var enabledPID: pid_t = -1
struct FocusInfo {
  var field: CGRect?
  var window: CGRect?
}
func caret(
  _ top: CGFloat, _ info: inout FocusInfo,
  front: NSRunningApplication? = NSWorkspace.shared.frontmostApplication
) -> CGRect? {
  guard AXIsProcessTrusted(), let front,
    front.processIdentifier != ProcessInfo.processInfo.processIdentifier
  else { return nil }
  let pid = front.processIdentifier
  let app = AXUIElementCreateApplication(pid)
  AXUIElementSetMessagingTimeout(app, 0.1)
  if enabledPID != pid {
    enabledPID = pid
    if front.bundleURL.map({
      FileManager.default.fileExists(
        atPath: $0.appendingPathComponent("Contents/Frameworks/Electron Framework.framework").path)
    }) == true || front.bundleIdentifier?.contains("Chrome") == true {
      AXUIElementSetAttributeValue(app, "AXManualAccessibility" as CFString, kCFBooleanTrue)
    }
  }
  func attr(_ el: AXUIElement, _ key: String) -> CFTypeRef? {
    var value: CFTypeRef?
    return AXUIElementCopyAttributeValue(el, key as CFString, &value) == .success ? value : nil
  }
  func element(_ obj: CFTypeRef?) -> AXUIElement? {
    guard let obj, CFGetTypeID(obj) == AXUIElementGetTypeID() else { return nil }
    return (obj as! AXUIElement)
  }
  func frameOf(_ el: AXUIElement) -> CGRect? {
    var p = CGPoint.zero
    var size = CGSize.zero
    guard let a = attr(el, "AXPosition"), let b = attr(el, "AXSize"),
      CFGetTypeID(a) == AXValueGetTypeID(), CFGetTypeID(b) == AXValueGetTypeID(),
      AXValueGetValue(a as! AXValue, .cgPoint, &p), AXValueGetValue(b as! AXValue, .cgSize, &size),
      size.width > 1, size.height > 1
    else { return nil }
    return CGRect(x: p.x, y: top - p.y - size.height, width: size.width, height: size.height)
  }
  if let w = element(attr(app, "AXFocusedWindow")) { info.window = frameOf(w) }
  guard
    var field = element(attr(app, "AXFocusedUIElement"))
      ?? element(attr(AXUIElementCreateSystemWide(), "AXFocusedUIElement"))
  else { return nil }
  for depth in 0..<5 {
    AXUIElementSetMessagingTimeout(field, 0.07)
    if attr(field, "AXSubrole") as? String == "AXSecureTextField" { return nil }
    let role = attr(field, "AXRole") as? String ?? ""
    let input =
      ["AXTextField", "AXTextArea", "AXComboBox", "AXSearchField"].contains(role)
      || (attr(field, "AXEditable") as? Bool) == true
    if input && info.field == nil { info.field = frameOf(field) }
    if depth > 0 && !input && role != "AXWebArea" { break }
    func bounds(_ key: String, _ param: CFTypeRef) -> CGRect? {
      var value: CFTypeRef?
      var r = CGRect.zero
      guard
        AXUIElementCopyParameterizedAttributeValue(field, key as CFString, param, &value)
          == .success, let value, CFGetTypeID(value) == AXValueGetTypeID(),
        AXValueGetValue(value as! AXValue, .cgRect, &r), r.height > 0, r.height < 200, r.width >= 0,
        r.width < 60
      else { return nil }
      return CGRect(x: r.minX, y: top - r.maxY, width: r.width, height: r.height)
    }
    var range = CFRange()
    var offset: Int?
    if let sel = attr(field, "AXSelectedTextRange"), CFGetTypeID(sel) == AXValueGetTypeID(),
      AXValueGetValue(sel as! AXValue, .cfRange, &range), range.location >= 0,
      range.location < 100_000_000, range.length >= 0, range.length < 100_000_000
    {
      if info.field == nil && role != "AXWebArea" { info.field = frameOf(field) }
      offset = range.location + range.length
      if range.length == 0, let rect = bounds("AXBoundsForRange", sel) { return rect }
    }
    if let marker = attr(field, "AXSelectedTextMarkerRange"),
      let rect = bounds("AXBoundsForTextMarkerRange", marker), rect.width < 5
    {
      return rect
    }
    if let n = offset {
      if range.length > 0 {
        var end = CFRange(location: n, length: 0)
        if let arg = AXValueCreate(.cfRange, &end), let rect = bounds("AXBoundsForRange", arg) {
          return rect
        }
      }

      for i in [n, n - 1] where i >= 0 {
        var one = CFRange(location: i, length: 1)
        if let arg = AXValueCreate(.cfRange, &one), let r = bounds("AXBoundsForRange", arg) {
          return CGRect(x: i == n ? r.minX : r.maxX, y: r.minY, width: 0, height: r.height)
        }
      }
    }
    guard let parent = element(attr(field, "AXParent")) else { break }
    field = parent
  }
  return nil
}
// Test the preferred position, not the last displayed one, to avoid bouncing.
func avoidPointer(_ home: CGPoint, _ screen: CGRect, _ mouse: CGPoint) -> CGPoint {
  guard screen.contains(mouse) else { return home }
  let x = mouse.x - screen.minX, y = mouse.y - screen.minY
  guard abs(home.x - x) < 108, abs(home.y - y) < 34 else { return home }
  // Prefer a stable sideways step so the pill stays off the typing line.
  if home.x + 222 <= screen.width - 108 { return CGPoint(x: home.x + 222, y: home.y) }
  if home.x - 222 >= 108 { return CGPoint(x: home.x - 222, y: home.y) }
  let below = home.y - 76, above = home.y + 76
  let goUp = below < 34 || (above <= screen.height - 54 && y < home.y)
  return CGPoint(x: home.x, y: goUp ? above : below)
}

final class Border: NSPanel {
  let timerLabel = CATextLayer()
  let pill = CALayer()
  let dot = CALayer()
  var lastMove = Date.distantPast
  private var avoiding = false
  func follow(_ target: CGRect?, mouse: CGPoint, demo: Bool, seconds: Int, source: String) {
    guard pill.superlayer != nil else { return }
    let b = frame
    var p = CGPoint(x: b.width / 2, y: b.height - 67)
    if let t = target {
      let above = t.maxY - b.minY + (t.width > 60 ? 32 : 60)
      p.x = min(b.width - 108, max(108, t.midX - b.minX))
      p.y = above > b.height - 55 ? t.minY - b.minY - (t.width > 60 ? 32 : 60) : above
      p.y = max(34, min(b.height - 54, p.y))
    }
    let home = p
    p = avoidPointer(home, b, mouse)
    let wasAvoiding = avoiding
    avoiding = p != home
    let fresh = pill.position == .zero
    let moved = hypot(pill.position.x - p.x, pill.position.y - p.y) > 1
    if moved && !fresh { lastMove = Date() }
    CATransaction.begin()
    CATransaction.setDisableActions(true)
    if fresh || moved {
      if avoiding || wasAvoiding {
        pill.removeAnimation(forKey: "follow")
      } else if !fresh && !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
        let a = CABasicAnimation(keyPath: "position")
        a.fromValue = pill.presentation()?.position ?? pill.position
        a.toValue = p
        a.duration = 0.13
        pill.add(a, forKey: "follow")
      }
      pill.position = p
    }
    pill.opacity = Date().timeIntervalSince(lastMove) < 0.2 ? 0.62 : 1
    dot.backgroundColor = (demo ? NSColor.orange : NSColor.systemGreen).cgColor
    timerLabel.string = String(
      format: (demo ? "预览" : "拾音") + source + " %02d:%02d", seconds / 60, seconds % 60)
    CATransaction.commit()
  }
  var style = -2
  init(_ rect: NSRect) {
    super.init(
      contentRect: rect, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered,
      defer: false)
    isOpaque = false
    backgroundColor = .clear
    hasShadow = false
    ignoresMouseEvents = true
    hidesOnDeactivate = false
    // Stay above document windows but below native menus and popovers.
    level = .floating
    collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
    contentView?.wantsLayer = true
  }
  func paint(_ mode: Int, island: Bool, demo: Bool, level: CGFloat) {
    if mode == 8, style == 8, let layer = contentView?.layer?.sublayers?.first {
      layer.opacity = Float(0.28 + level * 0.72)
      layer.mask?.sublayers?.forEach { ($0 as? CAShapeLayer)?.lineWidth = 5 + level * 24 }
    }
    guard mode != style, let view = contentView, let root = view.layer else { return }
    style = mode
    CATransaction.begin()
    CATransaction.setDisableActions(true)
    defer { CATransaction.commit() }
    let start = style == mode && root.sublayers?.isEmpty != false
    pill.removeFromSuperlayer()
    root.sublayers = nil
    let b = view.bounds
    let path = CGPath(rect: b.insetBy(dx: 3, dy: 3), transform: nil)
    func stroke(_ width: CGFloat, _ color: NSColor) -> CAShapeLayer {
      let s = CAShapeLayer()
      s.path = path
      s.fillColor = nil
      s.strokeColor = color.cgColor
      s.lineWidth = width
      s.lineJoin = .miter
      return s
    }
    let g = CAGradientLayer()
    g.frame = b
    g.type = .conic
    g.startPoint = CGPoint(x: 0.5, y: 0.5)
    g.endPoint = CGPoint(x: 0.5, y: 1)
    let colors = [
      NSColor.cyan, .systemBlue, .systemPurple, .systemPink, .systemOrange, .yellow, .systemGreen,
      .cyan,
    ].map { $0.cgColor }
    g.colors = colors
    let mask = CALayer()
    mask.frame = b
    for (w, a) in [(38, 0.07), (26, 0.13), (16, 0.28), (7, 1.0)] {
      mask.addSublayer(stroke(CGFloat(w), NSColor.white.withAlphaComponent(a)))
    }
    g.mask = mask
    root.addSublayer(g)
    func dash(
      _ fraction: Double, _ offset: Double, _ speed: Double, _ color: NSColor, _ width: CGFloat
    ) {
      let length = Double((b.width + b.height - 12) * 2)
      let line = stroke(width, color)
      line.lineDashPattern = [
        NSNumber(value: length * fraction), NSNumber(value: length * (1 - fraction)),
      ]
      root.addSublayer(line)
      let anim = CABasicAnimation(keyPath: "lineDashPhase")
      anim.fromValue = length * offset
      anim.toValue = length * (offset + (speed > 0 ? -1 : 1))
      anim.duration = abs(speed)
      anim.repeatCount = .infinity
      line.add(anim, forKey: "orbit")
    }
    func wave(_ repeatWave: Bool) {
      for sign in [-1.0, 1.0] {
        let p = CGMutablePath()
        p.move(to: CGPoint(x: b.midX, y: 4))
        let x = sign < 0 ? 4 : b.width - 4
        p.addLine(to: CGPoint(x: x, y: 4))
        p.addLine(to: CGPoint(x: x, y: b.height - 4))
        p.addLine(to: CGPoint(x: b.midX, y: b.height - 4))
        let line = stroke(9, .cyan)
        line.path = p
        root.addSublayer(line)
        let a = CAKeyframeAnimation(keyPath: "strokeEnd")
        a.values = [0, 1, 1]
        let z = CAKeyframeAnimation(keyPath: "strokeStart")
        z.values = [0, 0, 1]
        let group = CAAnimationGroup()
        group.animations = [a, z]
        group.duration = repeatWave ? 2 : 0.88
        group.repeatCount = repeatWave ? .infinity : 1
        line.strokeStart = 1
        line.add(group, forKey: "surge")
      }
    }
    if start && mode != 5 { wave(false) }
    if island && mode >= 0 {
      pill.sublayers = nil
      pill.bounds = CGRect(x: 0, y: 0, width: 188, height: 40)
      pill.position = .zero
      pill.backgroundColor = NSColor.black.withAlphaComponent(0.88).cgColor
      pill.cornerRadius = 20
      root.addSublayer(pill)
      dot.frame = CGRect(x: 16, y: 16, width: 8, height: 8)
      dot.cornerRadius = 4
      dot.backgroundColor = (demo ? NSColor.orange : NSColor.systemGreen).cgColor
      pill.addSublayer(dot)
      for i in 0..<7 {
        let bar = CALayer()
        bar.frame = CGRect(x: 136 + i * 5, y: 10, width: 3, height: 20)
        bar.backgroundColor = NSColor.cyan.cgColor
        bar.cornerRadius = 1.5
        let a = CABasicAnimation(keyPath: "transform.scale.y")
        a.fromValue = 0.2
        a.toValue = 1
        a.duration = 0.23 + Double(i % 3) * 0.09
        a.timeOffset = Double(i) * 0.12
        a.autoreverses = true
        a.repeatCount = .infinity
        bar.add(a, forKey: "wave")
        pill.addSublayer(bar)
      }
      timerLabel.foregroundColor = NSColor.white.cgColor
      timerLabel.font = NSFont.monospacedDigitSystemFont(ofSize: 13, weight: .medium)
      timerLabel.fontSize = 13
      timerLabel.contentsScale = backingScaleFactor
      timerLabel.frame = CGRect(x: 34, y: 10, width: 101, height: 20)
      pill.addSublayer(timerLabel)
    }
    if mode < 0 {
      g.opacity = 0.55
      return
    }
    if mode == 0 {
      let anim = CABasicAnimation(keyPath: "opacity")
      anim.fromValue = 0.22
      anim.toValue = 1
      anim.duration = 0.68
      anim.autoreverses = true
      anim.repeatCount = .infinity
      g.add(anim, forKey: "pulse")
    } else if mode == 1 {
      let step = (b.width + b.height - 12) / 6
      for i in 0...4 {
        let s = stroke(7 + CGFloat(i), NSColor.white.withAlphaComponent(1 - Double(i) * 0.19))
        s.lineDashPattern = [
          NSNumber(value: Double(step * 0.12)), NSNumber(value: Double(step * 0.88)),
        ]
        s.shadowColor = NSColor.cyan.cgColor
        s.shadowOpacity = 0.9
        s.shadowRadius = 6
        s.shadowOffset = .zero
        root.addSublayer(s)
        let a = CABasicAnimation(keyPath: "lineDashPhase")
        let offset = step * CGFloat(i) * 0.055
        a.fromValue = offset
        a.toValue = offset - step
        a.duration = 0.85
        a.repeatCount = .infinity
        s.add(a, forKey: "chase")
      }
    } else if mode == 3 {
      g.opacity = 0.62
      for i in (0..<16).reversed() {
        let t = Double(i) / 16
        dash(
          0.014, 0.013 * Double(i), 3.1,
          NSColor(calibratedRed: 1 - t, green: 1, blue: 1, alpha: 1 - t), 13 - 8 * t)
      }
    } else if mode == 5 {
      wave(true)
    } else if mode == 6 {
      dash(0.11, 0, 3, .cyan, 12)
      dash(0.11, 0.5, -3, .systemPink, 12)
    } else if mode == 7 {
      g.colors = [NSColor.systemGreen.cgColor, NSColor.systemGreen.cgColor]
    } else if mode == 8 {
      g.opacity = 0.6
    } else if mode == 9 {
      dash(0.045, 0, 1.65, .white, 16)
    } else {
      let colors =
        mode == 4
        ? [
          NSColor.systemIndigo, .cyan, .systemTeal, .systemBlue, .systemPurple, .systemIndigo,
          .cyan, .systemIndigo,
        ].map { $0.cgColor } : colors
      if mode == 4 { mask.sublayers?.forEach { ($0 as? CAShapeLayer)?.lineWidth *= 2 } }
      let a = CAKeyframeAnimation(keyPath: "colors")
      a.values = (0...7).map { i -> [CGColor] in (0...7).map { colors[($0 + i) % 7] } }
      a.duration = mode == 4 ? 6 : 3
      a.repeatCount = .infinity
      g.add(a, forKey: "rainbow")
    }
  }
}
// Draw at the window's backing scale so the waveform stays sharp on each display.
final class VoiceBanner: NSView {
  override func draw(_ dirtyRect: NSRect) {
    let panel = NSBezierPath(roundedRect: bounds.insetBy(dx: 1, dy: 1), xRadius: 17, yRadius: 17)
    panel.addClip()
    NSGradient(colors: [NSColor(srgbRed: 0.02, green: 0.06, blue: 0.14, alpha: 1),
                        NSColor(srgbRed: 0.13, green: 0.09, blue: 0.30, alpha: 1)])?.draw(in: bounds, angle: 15)
    let colors = [NSColor.cyan, NSColor(srgbRed: 0.32, green: 0.56, blue: 1, alpha: 1),
                  NSColor(srgbRed: 0.71, green: 0.45, blue: 1, alpha: 1),
                  NSColor(srgbRed: 1, green: 0.34, blue: 0.68, alpha: 1)]
    guard let spectrum = NSGradient(colors: colors) else { return }
    let rim = NSBezierPath(roundedRect: bounds.insetBy(dx: 2, dy: 2), xRadius: 16, yRadius: 16)
    for pass in [16, 4, 1] {
      NSGraphicsContext.saveGraphicsState()
      let shadow = NSShadow()
      shadow.shadowOffset = .zero
      shadow.shadowBlurRadius = CGFloat(pass)
      shadow.shadowColor = colors[1]
      shadow.set()
      rim.lineWidth = pass == 1 ? 2 : 1
      colors[1].setStroke()
      rim.stroke()
      NSGraphicsContext.restoreGraphicsState()
    }
    let wave = NSRect(x: 190, y: 0, width: 192, height: bounds.height)
    for (i, h) in [3,4,6,10,16,24,36,48,36,22,14,8,14,30,56,76,62,40,24,14,10,16,30,44,32,20,12,8,5,4,3].enumerated() {
      let color = spectrum.interpolatedColor(atLocation: CGFloat(i) / 30)
      let bar = NSRect(x: wave.minX + CGFloat(i) * 6, y: bounds.midY - CGFloat(h)/2, width: 3.5, height: CGFloat(h))
      NSGraphicsContext.saveGraphicsState()
      let glow = NSShadow()
      glow.shadowOffset = .zero
      glow.shadowColor = color
      glow.shadowBlurRadius = 12
      glow.set()
      color.setFill()
      NSBezierPath(roundedRect: bar, xRadius: 1.75, yRadius: 1.75).fill()
      NSGraphicsContext.restoreGraphicsState()
    }
    let edge = NSBezierPath(rect: bounds)
    edge.append(NSBezierPath(roundedRect: bounds.insetBy(dx: 3, dy: 3), xRadius: 15, yRadius: 15))
    edge.windingRule = .evenOdd
    edge.addClip()
    spectrum.draw(in: bounds, angle: 12)
  }
}

struct PermissionState: Equatable {
  let accessibility: Bool
  let microphone: Bool
  var pending: Int { (accessibility ? 0 : 1) + (microphone ? 0 : 1) }
  var footerHeight: CGFloat { pending == 2 ? 56 : 84 }
  var promptHeight: CGFloat { CGFloat(pending) * 50 }
  var bannerY: CGFloat { footerHeight + 368 + promptHeight + (pending == 0 ? 0 : 12) }
  var height: CGFloat { bannerY + 124 }
}

final class PermissionRow: NSView {
  let confirmation = NSView()

  init(_ title: String, _ detail: String, optional: Bool = false, target: AnyObject, action: Selector) {
    super.init(frame: NSRect(x: 0, y: 0, width: 382, height: 50))
    let icon = NSImageView(frame: NSRect(x: 12, y: 11, width: 28, height: 28))
    icon.wantsLayer = true
    icon.layer?.backgroundColor = NSColor.systemOrange.cgColor
    icon.layer?.cornerRadius = 7
    icon.image = NSImage(systemSymbolName: optional ? "mic.fill" : "figure.arms.open",
                         accessibilityDescription: nil)
    icon.symbolConfiguration = .init(pointSize: 16, weight: .medium)
    icon.contentTintColor = .white
    let name = NSTextField(labelWithString: title)
    name.font = .boldSystemFont(ofSize: 14)
    name.frame = NSRect(x: 50, y: 25, width: 200, height: 19)
    if optional {
      let note = NSTextField(labelWithString: "可选")
      note.font = .systemFont(ofSize: 11)
      note.textColor = .secondaryLabelColor
      note.frame = NSRect(x: 101, y: 26, width: 50, height: 16)
      addSubview(note)
    }
    let info = NSTextField(labelWithString: detail)
    info.font = .systemFont(ofSize: 12)
    info.textColor = .secondaryLabelColor
    info.frame = NSRect(x: 50, y: 6, width: 216, height: 18)
    let button = NSButton(title: "前往授权", target: target, action: action)
    button.frame = NSRect(x: 274, y: 9, width: 100, height: 32)
    if !optional { button.bezelColor = .controlAccentColor }
    button.setAccessibilityLabel("授权" + title)
    for view in [icon, name, info, button] { addSubview(view) }

    let check = NSImageView(frame: NSRect(x: 0, y: 2, width: 14, height: 16))
    check.image = NSImage(systemSymbolName: "checkmark.circle.fill", accessibilityDescription: nil)
    check.contentTintColor = .systemGreen
    let label = NSTextField(labelWithString: title + "已授权")
    label.font = .systemFont(ofSize: 11)
    label.textColor = .secondaryLabelColor
    label.sizeToFit()
    label.frame.origin = NSPoint(x: 17, y: floor((20 - label.frame.height) / 2))
    confirmation.frame.size = NSSize(width: label.frame.maxX, height: 20)
    confirmation.addSubview(check)
    confirmation.addSubview(label)
  }
  required init?(coder: NSCoder) { fatalError() }
}

final class Glow: NSObject, NSApplicationDelegate, SPUStandardUserDriverDelegate {
  private lazy var updates = SPUStandardUpdaterController(
    startingUpdater: false, updaterDelegate: nil, userDriverDelegate: self)
  private let checkItem = NSMenuItem(title: "检查更新…", action: #selector(checkUpdate), keyEquivalent: "")
  private let autoItem = NSMenuItem(title: "自动检查更新", action: #selector(toggleChecks), keyEquivalent: "")
  var supportsGentleScheduledUpdateReminders: Bool { true }

  func standardUserDriverWillHandleShowingUpdate(_ handleShowingUpdate: Bool,
    forUpdate update: SUAppcastItem, state: SPUUserUpdateState) {
    checkItem.title = "更新到 v" + update.displayVersionString + "…"
    item.button?.image = menuIcon(update: true)
    item.button?.toolTip = checkItem.title
  }
  func standardUserDriverWillFinishUpdateSession() {
    checkItem.title = "检查更新…"
    item.button?.image = menuIcon()
    item.button?.toolTip = "VoiceGlow v" + version
  }
  @objc private func checkUpdate() {
    NSApp.activate(ignoringOtherApps: true)
    updates.checkForUpdates(nil)
  }
  @objc private func toggleChecks() {
    updates.updater.automaticallyChecksForUpdates.toggle()
    autoItem.state = updates.updater.automaticallyChecksForUpdates ? .on : .off
  }

  let item = NSStatusBar.system.statusItem(withLength: 34)
  private func menuIcon(update: Bool = false) -> NSImage {
    let size = NSSize(width: 28, height: 20)
    let window = Bundle.main.image(forResource: "MenuBar")
    let image = NSImage(size: size, flipped: false) { rect in
      NSGraphicsContext.current?.imageInterpolation = .high
      window?.draw(in: rect)
      if update {
        NSColor.black.setFill()
        NSBezierPath(ovalIn: NSMakeRect(19, 11, 9, 9)).fill()
        NSColor.systemOrange.setFill()
        NSBezierPath(ovalIn: NSMakeRect(20, 12, 7, 7)).fill()
      }
      return true
    }
    image.isTemplate = false
    image.accessibilityDescription = update ? checkItem.title : "VoiceGlow"
    return image
  }
  let win = NSWindow(
    contentRect: NSMakeRect(0, 0, 430, 666), styleMask: [.titled, .closable, .miniaturizable],
    backing: .buffered, defer: false)
  let position = NSSegmentedControl(
    labels: ["智能", "鼠标", "顶部", "三级定位"], trackingMode: .selectOne, target: nil, action: nil)
  private let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "–"
  private let productIcon = Bundle.main.url(forResource: "VoiceGlow", withExtension: "icns")
    .flatMap { NSImage(contentsOf: $0) }
  private let authorImage = Bundle.main.image(forResource: "Shiba")
  private let banner = VoiceBanner()
  private let prompt = NSBox()
  private let promptDivider = NSBox()
  private let divider = NSBox()
  private let settings = NSView(frame: NSRect(x: 0, y: 0, width: 430, height: 356))
  private var lastPermissions: PermissionState?
  private lazy var accessibilityRow = PermissionRow("辅助功能", "让灵动岛跟随输入光标",
    target: self, action: #selector(authorize))
  private lazy var microphoneRow = PermissionRow("麦克风", "仅用于声波律动", optional: true,
    target: self, action: #selector(authorizeMic))
  @objc func about() {
    NSApp.activate(ignoringOtherApps: true)
    var options: [NSApplication.AboutPanelOptionKey: Any] = [
      .applicationName: "VoiceGlow", .applicationVersion: version,
      .credits: NSAttributedString(string: "龚有柴 · GONG YOUCHAI", attributes: [.foregroundColor: NSColor.labelColor])
    ]
    options[.applicationIcon] = productIcon
    NSApp.orderFrontStandardAboutPanel(options: options)
  }
  private func updateAccess(_ trusted: Bool) {
    let state = PermissionState(accessibility: trusted,
      microphone: AVCaptureDevice.authorizationStatus(for: .audio) == .authorized)
    guard state != lastPermissions else { return }
    lastPermissions = state
    let rows = [accessibilityRow, microphoneRow]
    let granted = [state.accessibility, state.microphone]
    let footer = rows.enumerated().filter { granted[$0.offset] }.map { $0.element.confirmation }
    let width = footer.reduce(CGFloat(0)) { $0 + $1.frame.width } + (footer.count == 2 ? 18 : 0)
    var x = floor((430 - width) / 2)
    var y = state.promptHeight
    for (index, row) in rows.enumerated() {
      row.isHidden = granted[index]
      row.confirmation.isHidden = !granted[index]
      if granted[index] {
        row.confirmation.frame.origin = NSPoint(x: x, y: 51)
        x += row.confirmation.frame.width + 18
      } else {
        y -= row.frame.height
        row.frame.origin.y = y
      }
    }
    prompt.isHidden = state.pending == 0
    prompt.frame = NSRect(x: 24, y: state.footerHeight + 368, width: 382, height: state.promptHeight)
    promptDivider.isHidden = state.pending != 2
    divider.frame.origin.y = state.footerHeight - 2
    settings.frame.origin.y = state.footerHeight
    banner.frame.origin.y = state.bannerY

    // Keep the title bar still as rows appear or collapse.
    var frame = win.frame
    let height = win.frameRect(forContentRect: NSRect(x: 0, y: 0, width: 430, height: state.height)).height
    frame.origin.y = frame.maxY - height
    frame.size.height = height
    if let visible = win.screen?.visibleFrame, frame.minY < visible.minY {
      frame.origin.y = min(visible.minY, visible.maxY - height)
    }
    win.setFrame(frame, display: true)
  }
  let hint = NSTextField(labelWithString: "")
  @objc func authorizeMic() {
    if AVCaptureDevice.authorizationStatus(for: .audio) == .notDetermined {
      AVCaptureDevice.requestAccess(for: .audio) { _ in }
    } else {
      NSWorkspace.shared.open(URL(string:"x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone")!)
    }
  }
  @objc func authorize() {
    NSWorkspace.shared.open(
      URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
  }
  let effects = NSPopUpButton(frame: .zero, pullsDown: false)
  let island = NSButton(checkboxWithTitle: "显示灵动岛", target: nil, action: nil)
  var inputs = selectedApps()
  lazy var allowed = Set(inputs.keys)
  let picker = NSPopUpButton(frame: .zero, pullsDown: true)
  func refreshPicker() {
    picker.removeAllItems()
    picker.addItem(
      withTitle: inputs.isEmpty ? "未选择 · 自动提示已关闭" : "已选择 \(inputs.count) 个听写应用")
    func entry(_ title: String, _ id: String) {
      let item = NSMenuItem(title: title, action: #selector(toggleInput(_:)), keyEquivalent: "")
      item.target = self
      item.representedObject = id
      item.toolTip = id
      item.state = inputs[id] == nil ? .off : .on
      picker.menu?.addItem(item)
    }
    for (id, title) in presets.sorted(by: { $0.value < $1.value }) { entry(title, id) }
    for (id, title) in inputs.sorted(by: { $0.value < $1.value }) where presets[id] == nil {
      entry("移除 " + title, id)
    }
    picker.menu?.addItem(.separator())
    picker.menu?.addItem(withTitle: "添加听写应用…", action: #selector(addInput), keyEquivalent: "")
      .target = self
  }
  func saveInputs() {
    allowed = Set(inputs.keys)
    defaults.set(inputs, forKey: preferenceKey)
    until = .distantPast
    refreshPicker()
    tick()
  }
  @objc func toggleInput(_ sender: NSMenuItem) {
    guard let id = sender.representedObject as? String else { return }
    inputs[id] = inputs[id] == nil ? presets[id] : nil
    saveInputs()
  }
  @objc func addInput() {
    let panel = NSOpenPanel()
    panel.allowedContentTypes = [.applicationBundle]
    panel.directoryURL = URL(fileURLWithPath: "/Applications")
    panel.message = "仅选择独立听写工具。所选应用的所有麦克风活动都会触发提示。"
    guard panel.runModal() == .OK, let url = panel.url, let id = Bundle(url: url)?.bundleIdentifier,
      !id.isEmpty
    else { return }
    if excluded(id) {
      let alert = NSAlert()
      alert.messageText = "为避免通话和会议误触，无法添加此应用。"
      alert.runModal()
      return
    }
    inputs[id] = presets[id] ?? url.deletingPathExtension().lastPathComponent
    saveInputs()
  }
  var began = Date()
  var lastOn = false
  var meter: AVAudioRecorder?
  func amplitude(_ demo: Bool) -> CGFloat {
    if demo { return 0.5 + 0.5 * sin(Date().timeIntervalSince1970 * 9) }
    guard AVCaptureDevice.authorizationStatus(for: .audio) == .authorized else { return 0 }
    if meter == nil {
      meter = try? AVAudioRecorder(
        url: URL(fileURLWithPath: "/dev/null"),
        settings: [
          AVFormatIDKey: kAudioFormatLinearPCM, AVSampleRateKey: 16000, AVNumberOfChannelsKey: 1,
          AVLinearPCMBitDepthKey: 16,
        ])
      meter?.isMeteringEnabled = true
      meter?.record()
    }
    meter?.updateMeters()
    return CGFloat(min(1, max(0, ((meter?.averagePower(forChannel: 0) ?? -60) + 55) / 45)))
  }
  let scope = NSSegmentedControl(
    labels: ["仅主屏幕", "所有屏幕"], trackingMode: .selectOne, target: nil, action: nil)
  let defaults = UserDefaults.standard
  var borders = [Border]()
  var until = Date.distantPast
  let login = NSButton(checkboxWithTitle: "登录时启动", target: nil, action: nil)
  let status = NSTextField(labelWithString: "")
  func applicationDidFinishLaunching(_ notification: Notification) {
    for other in NSRunningApplication.runningApplications(
      withBundleIdentifier: "com.github.gongyouchai.VoiceGlow")
    where other.processIdentifier != ProcessInfo.processInfo.processIdentifier
      && other.bundleURL?.lastPathComponent == "VoiceGlow.app"
    { other.terminate() }
    item.button?.image = menuIcon()
    item.button?.toolTip = "VoiceGlow v\(version)"
    let menu = NSMenu()
    menu.addItem(withTitle: "光效设置…", action: #selector(show), keyEquivalent: ",").target = self
    menu.addItem(withTitle: "预览 10 秒", action: #selector(preview), keyEquivalent: "").target = self
    menu.addItem(.separator())
    checkItem.target = self
    autoItem.target = self
    menu.addItem(checkItem)
    menu.addItem(autoItem)
    menu.addItem(.separator())
    menu.addItem(withTitle: "关于 VoiceGlow v\(version)…", action: #selector(about), keyEquivalent: "").target = self
    menu.addItem(
      withTitle: "退出 VoiceGlow", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
    item.menu = menu
    win.title = "VoiceGlow v\(version)"
    win.isReleasedWhenClosed = false
    defaults.register(defaults: ["effect": 1, "scope": 1])
    func put(_ v: NSView, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) {
      v.frame = NSMakeRect(x, y, w, h)
      win.contentView?.addSubview(v)
    }
    put(banner, 24, 0, 382, 110)
    let avatar = NSImageView()
    avatar.image = authorImage
    avatar.imageScaling = .scaleProportionallyUpOrDown
    avatar.wantsLayer = true
    avatar.layer?.cornerRadius = 14
    avatar.layer?.masksToBounds = true
    divider.boxType = .separator
    put(divider, 26, 54, 378, 2)
    let author = NSTextField(labelWithString: "GONG YOUCHAI")
    author.font = .systemFont(ofSize: 12, weight: .semibold)
    author.textColor = .secondaryLabelColor
    author.sizeToFit()
    let left = floor((430 - author.frame.width - 36) / 2)
    put(avatar, left, 13, 28, 28)
    put(author, left + 36, 18, author.frame.width, 18)
    let brand = NSTextField(labelWithString: "VoiceGlow")
    brand.font = .systemFont(ofSize: 29, weight: .bold)
    brand.textColor = .white
    brand.sizeToFit()
    brand.frame.origin = NSPoint(x: 20, y: 50)
    banner.addSubview(brand)
    let badge = NSTextField(labelWithString: "v\(version)")
    badge.textColor = NSColor(srgbRed: 0.68, green: 0.83, blue: 1, alpha: 1)
    badge.font = .monospacedDigitSystemFont(ofSize: 14, weight: .medium)
    badge.sizeToFit()
    badge.frame.origin = NSPoint(x: 22, y: 27)
    banner.addSubview(badge)
    prompt.boxType = .custom
    prompt.titlePosition = .noTitle
    prompt.contentViewMargins = .zero
    prompt.borderWidth = 0
    prompt.cornerRadius = 10
    prompt.fillColor = NSColor.systemOrange.withAlphaComponent(0.12)
    put(prompt, 24, 0, 382, 100)
    promptDivider.boxType = .separator
    promptDivider.frame = NSRect(x: 12, y: 49, width: 358, height: 2)
    prompt.contentView?.addSubview(promptDivider)
    for row in [accessibilityRow, microphoneRow] {
      prompt.contentView?.addSubview(row)
      win.contentView?.addSubview(row.confirmation)
    }
    win.contentView?.addSubview(settings)
    if !defaults.bool(forKey: "v3") {
      defaults.set(3, forKey: "effect")
      defaults.set(true, forKey: "v3")
    }
    effects.addItems(withTitles: [
      "呼吸灯", "跑马灯", "彩虹", "流星", "极光", "能量波", "双向追逐", "霓虹常亮", "声波律动", "扫描光",
    ])
    effects.selectItem(at: defaults.integer(forKey: "effect"))
    scope.selectedSegment = defaults.integer(forKey: "scope")
    scope.segmentDistribution = .fillEqually
    island.state = defaults.bool(forKey: "hideIsland") ? .off : .on
    position.selectedSegment = defaults.object(forKey: "tierPosition") as? Int ?? 3
    position.segmentDistribution = .fillEqually
    refreshPicker()
    func control(_ v: NSView, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) {
      v.frame = NSMakeRect(x, y, w, h)
      settings.addSubview(v)
    }
    control(NSTextField(labelWithString: "指定输入法"), 26, 328, 82, 22)
    control(picker, 108, 324, 298, 32)
    control(position, 108, 182, 298, 32)
    control(NSTextField(labelWithString: "岛的位置"), 26, 186, 80, 22)
    for c in [effects as NSControl, scope, island, position] {
      c.target = self
      c.action = #selector(change)
    }
    control(NSTextField(labelWithString: "焦点光效"), 26, 280, 80, 22)
    control(effects, 108, 276, 298, 32)
    control(NSTextField(labelWithString: "显示范围"), 26, 232, 80, 22)
    control(scope, 108, 228, 298, 32)
    control(island, 225, 80, 170, 26)
    hint.font = .systemFont(ofSize: 12)
    hint.textColor = .secondaryLabelColor
    control(hint, 26, 142, 230, 22)
    probe.frame = NSMakeRect(258, 139, 149, 30)
    probe.target = self
    probe.action = #selector(testFocus)
    settings.addSubview(probe)
    results.font = .monospacedDigitSystemFont(ofSize: 12, weight: .regular)
    control(results, 26, 112, 390, 20)
    login.target = self
    login.action = #selector(toggle)
    control(login, 24, 80, 170, 26)
    status.textColor = .secondaryLabelColor
    control(status, 26, 26, 235, 22)
    control(NSButton(title: "预览 10 秒", target: self, action: #selector(preview)), 274, 19, 134, 36)
    updateAccess(AXIsProcessTrusted())
    win.center()
    let timer = Timer(timeInterval: 0.12, repeats: true) { [weak self] _ in self?.tick() }
    RunLoop.main.add(timer, forMode: .common)
    updates.startUpdater()
    autoItem.state = updates.updater.automaticallyChecksForUpdates ? .on : .off
    if NSAppleEventManager.shared().currentAppleEvent?.paramDescriptor(forKeyword: keyAEPropData)?
      .enumCodeValue != keyAELaunchedAsLogInItem
    {
      show()
    }
  }
  func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool
  {
    show()
    return true
  }
  @objc func show() {
    updateLogin()
    NSApp.activate(ignoringOtherApps: true)
    win.makeKeyAndOrderFront(nil)
  }
  @objc func change() {
    defaults.set(position.selectedSegment, forKey: "tierPosition")
    defaults.set(effects.indexOfSelectedItem, forKey: "effect")
    defaults.set(island.state == .off, forKey: "hideIsland")
    if effects.indexOfSelectedItem == 8
      && AVCaptureDevice.authorizationStatus(for: .audio) == .notDetermined
    {
      AVCaptureDevice.requestAccess(for: .audio) { _ in }
    }
    borders.forEach { $0.style = -2 }
    defaults.set(scope.selectedSegment, forKey: "scope")
    preview()
  }
  @objc func preview() {
    until = Date().addingTimeInterval(10)
    tick()
  }
  func updateLogin() { login.state = SMAppService.mainApp.status == .enabled ? .on : .off }
  @objc func toggle() {
    do {
      if SMAppService.mainApp.status == .enabled {
        try SMAppService.mainApp.unregister()
      } else {
        try SMAppService.mainApp.register()
      }
    } catch { NSAlert(error: error).runModal() }
    updateLogin()
    if SMAppService.mainApp.status == .requiresApproval {
      SMAppService.openSystemSettingsLoginItems()
    }
  }
  let probe = NSButton(title: "测试定位", target: nil, action: nil)
  let results = NSTextField(labelWithString: "")
  var testing = Date.distantPast
  @objc func testFocus() {
    testing = Date().addingTimeInterval(120)
    results.stringValue = "请将光标移到微信或 Chrome"
  }
  func inspect(_ top: CGFloat) {
    guard Date() < testing else { return }
    var lines = [String]()
    for (id, name) in [("com.tencent.xinWeChat", "微信"), ("com.google.Chrome", "Chrome")] {
      guard let app = NSRunningApplication.runningApplications(withBundleIdentifier: id).first
      else { continue }
      var info = FocusInfo()
      let rect = caret(top, &info, front: app)
      let value =
        rect.map { "字 " + String(Int($0.midX)) + "," + String(Int($0.midY)) }
        ?? (info.field != nil ? "框" : "顶")
      lines.append(name + " " + value)
    }
    results.stringValue = lines.joined(separator: "    ")
  }

  func tick() {
    let screens = NSScreen.screens
    let demo = Date() < until
    let on = demo || listening(allowed)
    if on && !lastOn { began = Date() }
    lastOn = on
    let useMeter = on && effects.indexOfSelectedItem == 8
      && (demo || AVCaptureDevice.authorizationStatus(for: .audio) == .authorized)
    if !useMeter || demo {
      meter?.stop()
      meter = nil
    }
    let power = useMeter ? amplitude(demo) : 0
    let label = "\(screens.count) 块屏幕  ·  " + (demo ? "正在预览" : on ? "指定输入法拾音中" : "等待指定输入法")
    if status.stringValue != label { status.stringValue = label }
    let frames =
      on ? screens.prefix(scope.selectedSegment == 0 ? 1 : screens.count).map { $0.frame } : []
    if borders.map({ $0.frame }) != frames {
      borders.forEach { $0.orderOut(nil) }
      borders = frames.map { Border($0) }
    }
    let strict = position.selectedSegment == 3
    let smart = (strict || position.selectedSegment == 0) && island.state == .on
    let trusted = AXIsProcessTrusted()
    updateAccess(trusted)
    let note =
      smart
      ? (trusted ? "优先跟随输入光标" : (strict ? "未授权 · 暂时固定在顶部" : "未授权 · 当前跟随鼠标"))
      : (island.state == .off ? "灵动岛已关闭" : position.selectedSegment == 1 ? "灵动岛跟随鼠标" : "灵动岛固定在屏幕顶部")
    if hint.stringValue != note { hint.stringValue = note }
    position.isEnabled = island.state == .on
    probe.isHidden = !trusted
    if trusted, let screen = screens.first { inspect(screen.frame.maxY) }
    guard on, let primary = frames.first else { return }
    let mouse = NSEvent.mouseLocation
    var info = FocusInfo()
    let candidate = smart ? caret(primary.maxY, &info) : nil
    func visible(_ r: CGRect) -> Bool {
      frames.contains { $0.contains(CGPoint(x: r.midX, y: r.midY)) }
    }
    let exact = candidate.flatMap { visible($0) ? $0 : nil }
    let field = info.field.flatMap { visible($0) ? $0 : nil }
    let active = frames.max { a, b in
      func area(_ f: CGRect) -> CGFloat {
        let r = f.intersection(info.window ?? .zero)
        return r.isNull ? 0 : r.width * r.height
      }
      return area(a) < area(b)
    }
    let fallback =
      info.window != nil ? (active ?? primary) : frames.first { $0.contains(mouse) } ?? primary
    let chosen = exact ?? field
    let mouseMode = position.selectedSegment == 1 || (!strict && smart && chosen == nil)
    let target = mouseMode ? CGRect(origin: mouse, size: .zero) : smart ? chosen : nil
    let point =
      target.map { CGPoint(x: $0.midX, y: $0.midY) } ?? CGPoint(x: fallback.midX, y: fallback.midY)
    let source = exact != nil ? "｜字" : field != nil ? "｜框" : mouseMode ? "" : "｜顶"
    for panel in borders {
      panel.paint(
        borders.count == 1 || panel.frame.contains(point) ? effects.indexOfSelectedItem : -1,
        island: island.state == .on, demo: demo, level: power)
      panel.follow(
        panel.frame.contains(point) ? target : nil, mouse: mouse, demo: demo,
        seconds: max(0, Int(Date().timeIntervalSince(began))), source: source)
      if !panel.isVisible { panel.orderFrontRegardless() }
    }
  }
}
let app = NSApplication.shared
let glow = Glow()
app.delegate = glow
app.run()
