import SwiftUI
import AVFoundation
import MediaPlayer
import UserNotifications
#if canImport(AlarmKit)
import AlarmKit
import ActivityKit
#endif

// MARK: - Daten

struct ToneCat: Decodable, Identifiable { let id: String; let de: String; let en: String; func name(_ e: Bool) -> String { e ? en : de } }
struct Tone: Decodable, Identifiable, Equatable {
    let id: String, cat: String, de: String, en: String, sde: String, sen: String
    let col: [String], scene: [String]
    let len: Double
    let v: String?
    /// Fassung fürs Hochformat
    let h: String?
    func name(_ e: Bool) -> String { e ? en : de }
    func sub(_ e: Bool) -> String { e ? sen : sde }
}
private struct ToneFile: Decodable { let cats: [ToneCat]; let sounds: [Tone] }

enum ToneStore {
    private static let file: ToneFile = {
        guard let u = Bundle.main.url(forResource: "sounds", withExtension: "json"), let d = try? Data(contentsOf: u),
              let f = try? JSONDecoder().decode(ToneFile.self, from: d) else { return ToneFile(cats: [], sounds: []) }
        return f
    }()
    static var cats: [ToneCat] { file.cats }
    static var all: [Tone] { file.sounds }
    static func find(_ id: String) -> Tone? { all.first { $0.id == id } }
}

// MARK: - Abspielen

/// Spielt Naturklänge als nahtlose Schleife, auch bei gesperrtem Bildschirm. Ein zweiter Ton lässt sich dazumischen.
final class TonePlayer: ObservableObject {
    static let shared = TonePlayer()
    @Published private(set) var playing = false
    /// Der kleine Player bleibt auch bei Pause sichtbar, bis man ihn schließt
    @Published private(set) var shown = false
    /// Großer Player über den ganzen Bildschirm
    @Published var big = false
    @Published private(set) var current: String
    @Published private(set) var mix: String
    @Published private(set) var until: Date?
    @Published var volume: Double { didSet { store.set(volume, forKey: "tone.vol"); nodes[0].volume = Float(volume) } }
    @Published var mixVolume: Double { didSet { store.set(mixVolume, forKey: "tone.mixVol"); nodes[1].volume = Float(mixVolume) } }
    @Published var favorites: [String] { didSet { store.set(favorites, forKey: "tone.fav") } }
    /// Lautstärke im Moment (0…1), nur für die Anzeige
    private(set) var level: Double = 0

    private let store = UserDefaults.standard
    private let engine = AVAudioEngine()
    private let nodes = [AVAudioPlayerNode(), AVAudioPlayerNode()]
    private var ready = false
    private var clock: Timer?
    private var fade: Double = 1
    private var goal: Double = 1

    private init() {
        let s = UserDefaults.standard
        current = s.string(forKey: "tone.last") ?? "regen"
        mix = s.string(forKey: "tone.mix") ?? ""
        volume = s.object(forKey: "tone.vol") as? Double ?? 0.8
        mixVolume = s.object(forKey: "tone.mixVol") as? Double ?? 0.5
        favorites = s.stringArray(forKey: "tone.fav") ?? []
        NotificationCenter.default.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) { [weak self] n in
            guard let self, self.playing, let raw = n.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt else { return }
            if raw == 0 { self.play() } // Unterbrechung (Anruf, Wecker) ist vorbei
        }
        NotificationCenter.default.addObserver(forName: .AVAudioEngineConfigurationChange, object: engine, queue: .main) { [weak self] _ in
            guard let self, self.playing else { return } // Kopfhörer an oder ab
            self.play()
        }
    }

    private func buffer(_ id: String) -> AVAudioPCMBuffer? {
        guard let tone = ToneStore.find(id), let u = Bundle.main.url(forResource: "ton_" + id, withExtension: "m4a"),
              let f = try? AVAudioFile(forReading: u) else { return nil }
        let rate = f.processingFormat.sampleRate, want = AVAudioFrameCount(tone.len * rate)
        // Vorn und hinten hat jede Datei etwas Rand derselben Schleife – so ist der Übergang nicht zu hören
        f.framePosition = min(AVAudioFramePosition(0.125 * rate), max(0, f.length - AVAudioFramePosition(want)))
        guard let b = AVAudioPCMBuffer(pcmFormat: f.processingFormat, frameCapacity: want), (try? f.read(into: b, frameCount: want)) != nil else { return nil }
        return b
    }

    private func prepare(_ format: AVAudioFormat) {
        guard !ready else { return }
        ready = true
        for n in nodes { engine.attach(n); engine.connect(n, to: engine.mainMixerNode, format: format) }
    }

    func play(_ id: String? = nil) {
        if let id { current = id; store.set(id, forKey: "tone.last") }
        if mix == current { mix = ""; store.set("", forKey: "tone.mix") }
        AmbientSound.shared.stop()
        let first = current, second = mix
        playing = true; shown = true; goal = 1; if !engine.isRunning { fade = 0 }
        DispatchQueue.global(qos: .userInitiated).async {
            let a = self.buffer(first), b = second.isEmpty ? nil : self.buffer(second)
            DispatchQueue.main.async {
                guard self.playing, self.current == first else { return }
                guard let a else { self.stop(); return }
                try? AVAudioSession.sharedInstance().setCategory(.playback)
                try? AVAudioSession.sharedInstance().setActive(true)
                self.prepare(a.format)
                if !self.engine.isRunning { do { try self.engine.start() } catch { self.stop(); return } }
                self.start(0, a, self.volume)
                if let b { self.start(1, b, self.mixVolume) } else { self.nodes[1].stop() }
                self.refreshMeter()
                self.tick(); self.info(); self.remote()
            }
        }
    }

    private func start(_ i: Int, _ b: AVAudioPCMBuffer, _ v: Double) {
        nodes[i].stop(); nodes[i].volume = Float(v)
        nodes[i].scheduleBuffer(b, at: nil, options: .loops, completionHandler: nil)
        nodes[i].play()
    }

    func stop() {
        playing = false; until = nil; goal = 0; info()
        if !engine.isRunning { clock?.invalidate(); clock = nil }
    }
    func toggle() { playing ? stop() : play() }
    func close() { shown = false; if playing { stop() } }
    func step(_ d: Int, in list: [Tone]) {
        let l = list.isEmpty ? ToneStore.all : list
        guard !l.isEmpty else { return }
        let i = l.firstIndex { $0.id == current } ?? 0
        play(l[(i + d + l.count) % l.count].id)
    }
    func setMix(_ id: String) {
        mix = id; store.set(id, forKey: "tone.mix")
        if id.isEmpty { nodes[1].stop() } else { play() }
    }
    func sleep(_ minutes: Int) {
        until = minutes > 0 ? Date().addingTimeInterval(Double(minutes) * 60) : nil
        if minutes > 0 && !playing { play() }
    }

    /// Sanftes Ein- und Ausblenden und der Schlaf-Timer
    private func tick() {
        guard clock == nil else { return }
        let c = Timer(timeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self else { return }
            var target = self.goal
            if let u = self.until {
                let left = u.timeIntervalSinceNow
                if left <= 0 { self.stop(); return }
                if left < 25 { target = min(target, left / 25) }
            }
            if self.fade != target {
                self.fade += max(-0.12, min(0.12, target - self.fade))
                self.engine.mainMixerNode.outputVolume = Float(self.fade)
            }
            if !self.playing && self.fade <= 0.001 {
                self.nodes.forEach { $0.stop() }; self.engine.stop()
                try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
                self.clock?.invalidate(); self.clock = nil
            }
        }
        RunLoop.main.add(c, forMode: .common); clock = c
    }

    /// Misst die Lautstärke nur, solange der große Player zu sehen ist
    private var watchers = 0
    private var watching: Bool { watchers > 0 }
    private var tapped = false
    func meter(_ on: Bool) {
        watchers = max(0, watchers + (on ? 1 : -1))
        refreshMeter()
    }
    private func refreshMeter() {
        if tapped { engine.mainMixerNode.removeTap(onBus: 0); tapped = false }
        guard watching, engine.isRunning else { return }
        tapped = true
        engine.mainMixerNode.installTap(onBus: 0, bufferSize: 2048, format: nil) { [weak self] b, _ in
            guard let self, let d = b.floatChannelData?[0], b.frameLength > 0 else { return }
            var sum: Float = 0
            for i in stride(from: 0, to: Int(b.frameLength), by: 8) { sum += d[i] * d[i] }
            let r = Double((sum / Float(max(1, Int(b.frameLength) / 8))).squareRoot())
            self.level = self.level * 0.6 + min(1, r * 6) * 0.4
        }
    }

    private func info() {
        guard playing, let t = ToneStore.find(current) else { MPNowPlayingInfoCenter.default().nowPlayingInfo = nil; return }
        let en = store.string(forKey: "lang") != "de"
        MPNowPlayingInfoCenter.default().nowPlayingInfo = [MPMediaItemPropertyTitle: t.name(en), MPMediaItemPropertyArtist: t.sub(en), MPNowPlayingInfoPropertyIsLiveStream: true]
    }
    private var remoteOn = false
    private func remote() {
        guard !remoteOn else { return }
        remoteOn = true
        let c = MPRemoteCommandCenter.shared()
        c.playCommand.addTarget { [weak self] _ in self?.play(); return .success }
        c.pauseCommand.addTarget { [weak self] _ in self?.stop(); return .success }
        c.togglePlayPauseCommand.addTarget { [weak self] _ in self?.toggle(); return .success }
        c.nextTrackCommand.addTarget { [weak self] _ in self?.step(1, in: []); return .success }
        c.previousTrackCommand.addTarget { [weak self] _ in self?.step(-1, in: []); return .success }
    }
}

// MARK: - Wecker

/// Ab iOS 26 klingelt der Wecker über das System (auch bei „Nicht stören“ und lautlos). Davor über Mitteilungen.
enum WakeAlarm {
    static var native: Bool {
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) { return true }
        #endif
        return false
    }
    private static var turn = 0 // nur die letzte Änderung zählt
    private static let ids = (0..<8).flatMap { d in (0..<6).map { "wecker-\(d)-\($0)" } }

    /// days: 0 = Montag. Leer = einmal. Rückmeldung: hat es geklappt?
    static func set(on: Bool, hour: Int, minute: Int, days: [Int], en: Bool, done: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) {
            turn += 1; let mine = turn
            Task { @MainActor in done(await system(mine, on: on, hour: hour, minute: minute, days: days, en: en)) }
            return
        }
        #endif
        guard on else { done(true); return }
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound]) { ok, _ in
            guard ok else { DispatchQueue.main.async { done(false) }; return }
            for (n, d) in (days.isEmpty ? [-1] : days).enumerated() {
                for i in 0..<6 { // jede Minute noch einmal, falls du weiterschläfst
                    let c = UNMutableNotificationContent()
                    c.title = en ? "Good morning" : "Guten Morgen"
                    c.body = en ? "Time to get up. God bless your day." : "Zeit zum Aufstehen. Gott segne deinen Tag."
                    c.sound = UNNotificationSound(named: UNNotificationSoundName("wecker.caf"))
                    var at = DateComponents(); let m = hour * 60 + minute + i
                    at.hour = (m / 60) % 24; at.minute = m % 60
                    if d >= 0 { at.weekday = (d + 1 + (m >= 1440 ? 1 : 0)) % 7 + 1 }
                    center.add(UNNotificationRequest(identifier: "wecker-\(n)-\(i)", content: c, trigger: UNCalendarNotificationTrigger(dateMatching: at, repeats: d >= 0)))
                }
            }
            DispatchQueue.main.async { done(true) }
        }
    }

    #if canImport(AlarmKit)
    @available(iOS 26.0, *)
    struct Info: AlarmMetadata {}

    @available(iOS 26.0, *)
    @MainActor private static func system(_ mine: Int, on: Bool, hour: Int, minute: Int, days: [Int], en: Bool) async -> Bool {
        let m = AlarmManager.shared
        func clear() { for a in (try? m.alarms) ?? [] { try? m.cancel(id: a.id) } }
        clear()
        guard on else { return true }
        do {
            guard try await m.requestAuthorization() == .authorized else { return false }
            guard mine == turn else { return true }
            clear()
            let week: [Locale.Weekday] = [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday]
            let schedule = Alarm.Schedule.relative(.init(time: .init(hour: hour, minute: minute), repeats: days.isEmpty ? .never : .weekly(days.map { week[$0] })))
            let title: LocalizedStringResource = en ? "Good morning" : "Guten Morgen", stop: LocalizedStringResource = en ? "Get up" : "Aufstehen"
            let alert = AlarmPresentation.Alert(title: title, stopButton: AlarmButton(text: stop, textColor: .white, systemImageName: "sun.max.fill"))
            let look = AlarmAttributes<Info>(presentation: AlarmPresentation(alert: alert), metadata: Info(), tintColor: .orange)
            _ = try await m.schedule(id: UUID(), configuration: .alarm(schedule: schedule, attributes: look, sound: .default))
            return true
        } catch { return false }
    }
    #endif
}
