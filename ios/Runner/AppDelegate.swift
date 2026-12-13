import Flutter
import UIKit
import AVFoundation
import Security

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "FamilyTools") else { return }
    let asset = registrar.lookupKey(forAsset: "assets/quiet.wav")
    let musicURL = Bundle.main.url(forResource: asset, withExtension: nil)
      ?? Bundle.main.privateFrameworksURL?.appendingPathComponent("App.framework/flutter_assets/assets/quiet.wav")
    var rallyURLs: [String: URL] = [:]
    for cue in ["start", "boost", "quick", "turbo", "win", "car", "suv", "sport", "tank", "rocket", "buggy", "monster", "bee", "comet", "stock", "ford", "ram", "shark", "rescue", "sundae", "dragon", "saucer", "tractor", "bulldozer", "police", "ambulance"] {
      let path = registrar.lookupKey(forAsset: "assets/rally/\(cue).wav")
      rallyURLs[cue] = Bundle.main.url(forResource: path, withExtension: nil)
        ?? Bundle.main.privateFrameworksURL?.appendingPathComponent("App.framework/flutter_assets/assets/rally/\(cue).wav")
    }
    let audio = AudioPlayback(musicURL: musicURL, rallyURLs: rallyURLs)
    let channel = FlutterMethodChannel(name: "thinkaroo/family", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { [weak self] call, reply in
      switch call.method {
      case "speak", "music", "rallyEngine", "rallySound":
        audio.submit(call.method, call.arguments, reply)
      default:
        self?.handle(call, reply)
      }
    }
  }

  private let pinQuery: [String: Any] = [
    kSecClass as String: kSecClassGenericPassword,
    kSecAttrService as String: "thinkaroo.local.parent",
    kSecAttrAccount as String: "adult"
  ]

  private func handle(_ call: FlutterMethodCall, _ reply: @escaping FlutterResult) {
    let error = FlutterError(code: "unavailable", message: "Device service unavailable", details: nil)
    switch call.method {
    case "hasPin", "unlock", "createPin":
      var query = pinQuery
      query[kSecReturnData as String] = true
      var stored: CFTypeRef?
      let status = SecItemCopyMatching(query as CFDictionary, &stored)
      guard status == errSecSuccess || status == errSecItemNotFound else { reply(error); return }
      if call.method == "hasPin" { reply(status == errSecSuccess); return }
      guard let pin = call.arguments as? String, pin.count == 6 else { reply(false); return }
      let prefs = UserDefaults.standard
      let now = Date().timeIntervalSince1970
      guard now >= prefs.double(forKey: "waitUntil") else { reply(false); return }
      if call.method == "createPin" && status == errSecItemNotFound {
        var item = pinQuery
        item[kSecValueData as String] = Data(pin.utf8)
        item[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        guard SecItemAdd(item as CFDictionary, nil) == errSecSuccess else { reply(error); return }
        reply(true)
      } else {
        let ok = status == errSecSuccess && (stored as? Data) == Data(pin.utf8)
        let failures = ok ? 0 : prefs.integer(forKey: "misses") + 1
        prefs.set(failures, forKey: "misses")
        if failures >= 5 { prefs.set(now + 60, forKey: "waitUntil") }
        reply(ok)
      }
    case "print":
      guard let rows = call.arguments as? [String], rows.count == 12,
        let view = UIApplication.shared.connectedScenes.compactMap({$0 as? UIWindowScene})
          .flatMap({$0.windows}).first(where: {$0.isKeyWindow})?.rootViewController?.view
      else { reply(error); return }
      let pdf = UIGraphicsPDFRenderer(bounds: CGRect(x:0,y:0,width:612,height:792))
      let data = pdf.pdfData { ctx in
        for page in 0...1 {
          ctx.beginPage()
          let title = page == 0 ? "Grade 1    /    Practice" : "Grade 1    /    Answer key"
          title.draw(at: CGPoint(x:44,y:42), withAttributes:[.font:UIFont.boldSystemFont(ofSize:22), .foregroundColor:UIColor.black])
          for i in 0..<6 {
            let text = "\(i + 1).  " + rows[page * 6 + i] + (page == 0 ? "\n\nAnswer  __________" : "")
            text.draw(in:CGRect(x:44,y:100+i*106,width:524,height:100),
              withAttributes:[.font:UIFont.systemFont(ofSize:17),.foregroundColor:UIColor.black])
          }
        }
      }
      let printer = UIPrintInteractionController.shared
      let info = UIPrintInfo(dictionary:nil)
      info.jobName = "Thinkaroo practice and key"
      info.duplex = .none
      printer.printInfo = info
      printer.printingItem = data
      let anchor = CGRect(x:view.bounds.midX,y:view.bounds.midY,width:1,height:1)
      reply(printer.present(from:anchor,in:view,animated:true,completionHandler:nil))
    default: reply(FlutterMethodNotImplemented)
    }
  }
}

// AVAudioPlayer can activate the session implicitly. All player creation,
// transport and release belong to this queue, including speech completion.
private final class AudioPlayback: NSObject, AVSpeechSynthesizerDelegate {
  private let queue = DispatchQueue(label: "thinkaroo.audio", qos: .userInitiated)

  init(musicURL: URL?, rallyURLs: [String: URL]) {
    self.musicURL = musicURL
    self.rallyURLs = rallyURLs
    super.init()
  }

  func submit(_ method: String, _ arguments: Any?, _ reply: @escaping FlutterResult) {
    queue.async {
      let success = self.performAudio(method, arguments)
      DispatchQueue.main.async {
        if success {
          reply(nil)
        } else {
          reply(FlutterError(code: "unavailable", message: "Audio unavailable", details: nil))
        }
      }
    }
  }

  private lazy var voice: AVSpeechSynthesizer = {
    let synth = AVSpeechSynthesizer()
    synth.delegate = self
    return synth
  }()
  private var musicLevel: Float = 0
  private var narration: AVSpeechUtterance?

  // Keep the music well below the voice, even at the top of the slider.
  private func resumeMusic() -> Bool {
    guard musicLevel > 0, narration == nil else { return true }
    guard let player = music else { return false }
    let starting = !player.isPlaying
    if starting {
      player.volume = 0
      guard player.play() else { return false }
    }
    player.setVolume(musicLevel * 0.22, fadeDuration: starting ? 1.2 : 0.08)
    return true
  }

  private let rallyURLs: [String: URL]
  private var rallyPlayer: AVAudioPlayer?
  private var motor: AVAudioPlayer?

  // The engine loops under the one-shot start, boost and finish cues.
  private func drive(_ arguments: Any?) {
    guard let state = arguments as? [String: Any],
          let name = state["vehicle"] as? String, let url = rallyURLs[name],
          let speed = state["speed"] as? NSNumber, narration == nil else {
      motor?.stop()
      motor = nil
      return
    }
    if motor?.url != url {
      motor?.stop()
      motor = try? AVAudioPlayer(contentsOf: url)
      motor?.numberOfLoops = -1
      motor?.enableRate = true
      motor?.volume = 0
    }
    guard let motor else { return }
    let load = min(1, max(0, speed.floatValue / 130))
    motor.rate = 0.85 + load * 0.75
    if !motor.isPlaying { motor.play() }
    motor.setVolume(0.12 + load * 0.10, fadeDuration: 0.18)
  }

  private let musicURL: URL?
  private var music: AVAudioPlayer?
  private func performAudio(_ method: String, _ arguments: Any?) -> Bool {
    dispatchPrecondition(condition: .onQueue(queue))
    switch method {
    case "speak":
      if narration != nil {
        narration = nil
        voice.stopSpeaking(at: .immediate)
      }
      if let text = arguments as? String, !text.isEmpty {
        let line = AVSpeechUtterance(string: text)
        line.voice = AVSpeechSynthesisVoice(language: "en-US")
        line.rate = 0.43
        narration = line
        music?.pause()
        voice.speak(line)
      } else {
        _ = resumeMusic()
      }
    case "rallyEngine":
      drive(arguments)
    case "rallySound":
      rallyPlayer?.stop()
      rallyPlayer = nil
      if let cue = arguments as? String, let url = rallyURLs[cue], narration == nil {
        rallyPlayer = try? AVAudioPlayer(contentsOf: url)
        rallyPlayer?.volume = ["start", "boost", "quick", "turbo", "win"].contains(cue) ? 0.48 : 0.18
        rallyPlayer?.play()
      }
    case "music":
      let level = (arguments as? NSNumber)?.floatValue ?? 0
      musicLevel = min(100, max(0, level)) / 100
      if musicLevel == 0 {
        music?.pause()
      } else {
        if music == nil, let url = musicURL {
          music = try? AVAudioPlayer(contentsOf: url)
          music?.numberOfLoops = -1
        }
        return resumeMusic()
      }
    default: return false
    }
    return true
  }


  func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
    finishNarration(utterance)
  }
  func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
    finishNarration(utterance)
  }
  private func finishNarration(_ utterance: AVSpeechUtterance) {
    queue.async {
      guard self.narration === utterance else { return }
      self.narration = nil
      _ = self.resumeMusic()
    }
  }
}
