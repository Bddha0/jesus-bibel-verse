import SwiftUI
import UIKit
import AVFoundation

// MARK: - ElevenLabs: Stimmen, Vorlesen, Spracherkennung

struct ElevenError: LocalizedError { let message: String; var errorDescription: String? { message } }

enum Eleven {
    static let de: [(id: String, name: String)] = [
        ("S3B28HJQD38WYxWyv9pR", "Saurom – tief & kinoreif"),
        ("5KvpaGteYkNayiswuX2h", "Helmut – tief & erfahren"),
        ("nPczCjzI2devNBz1zQrb", "Brian – ruhig & tröstend (gratis)"),
        ("JBFqnCBsd6RMkjVDRZzb", "George – warmer Erzähler (gratis)"),
        ("pqHfZKP75CvOlQylNhV4", "Bill – weise & reif (gratis)"),
        ("onwK4e9ZLuTAKqWW03F9", "Daniel – ruhiger Sprecher (gratis)"),
        ("cjVigY5qzO86Huf0OWal", "Eric – vertrauensvoll (gratis)"),
        ("pNInz6obpgDQGcFmaJgB", "Adam – kraftvoll (gratis)")
    ]
    static let en: [(id: String, name: String)] = [
        ("AyUH0Pu6NRwQV6bOdfNx", "Connery – deep storyteller"),
        ("UII4xWDUviYCKDpBl5jC", "Ryan – Voice of God"),
        ("lq54vpRoRcv3t1yuipSo", "Mattstead – warm & encouraging"),
        ("d3qrd1ge6zWDvUxIeXiH", "Final Boss – very dark"),
        ("nPczCjzI2devNBz1zQrb", "Brian – deep & comforting (free)"),
        ("JBFqnCBsd6RMkjVDRZzb", "George – warm storyteller (free)"),
        ("pqHfZKP75CvOlQylNhV4", "Bill – wise & mature (free)"),
        ("onwK4e9ZLuTAKqWW03F9", "Daniel – steady broadcaster (free)"),
        ("cjVigY5qzO86Huf0OWal", "Eric – trustworthy (free)"),
        ("pNInz6obpgDQGcFmaJgB", "Adam – firm (free)")
    ]
    /// Standardstimme von ElevenLabs – funktioniert auch im kostenlosen Tarif
    static let freeVoice = "nPczCjzI2devNBz1zQrb"

    /// Irgendein Stimmen-Schlüssel (Azure zuerst, sonst ElevenLabs)
    static var key: String? { AzureSpeech.key ?? elKey }

    /// v2.6: ElevenLabs entfernt – nur noch Azure Speech (sonst iPhone-Stimme)
    static var elKey: String? { nil }


    /// "auto" = Sprache der App, "de" oder "en" = immer diese Stimme
    static var active: String { UserDefaults.standard.string(forKey: "voice.active") ?? "auto" }

    static func voice(en: Bool) -> String {
        let useEn = active == "auto" ? en : active == "en"
        return UserDefaults.standard.string(forKey: useEn ? "voice.en" : "voice.de") ?? (useEn ? Eleven.en[0].id : Eleven.de[0].id)
    }

    /// Markdown, Links und Adressen entfernen, damit nur Text vorgelesen wird.
    static func clean(_ t: String) -> String {
        var s = t
        if let r = try? NSRegularExpression(pattern: "\\[([^\\]]+)\\]\\([^)]+\\)") {
            s = r.stringByReplacingMatches(in: s, range: NSRange(s.startIndex..., in: s), withTemplate: "$1")
        }
        if let r = try? NSRegularExpression(pattern: "https?://\\S+") {
            s = r.stringByReplacingMatches(in: s, range: NSRange(s.startIndex..., in: s), withTemplate: "")
        }
        for c in ["*", "_", "#", ">", "`"] { s = s.replacingOccurrences(of: c, with: "") }
        return s.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// In Stücke zu höchstens `max` Zeichen teilen (an Satzenden).
    static func chunks(_ t: String, max: Int = 1600) -> [String] {
        var out: [String] = []
        var cur = ""
        var sentence = ""
        for ch in t {
            sentence.append(ch)
            if ".!?;:\n".contains(ch) {
                if cur.count + sentence.count > max, !cur.isEmpty { out.append(cur); cur = "" }
                cur += sentence; sentence = ""
            }
        }
        cur += sentence
        if !cur.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { out.append(cur) }
        // erstes Stück kurz halten, damit die Stimme schneller startet
        if let first = out.first, first.count > 220 {
            let head = first.prefix(220)
            if let cut = head.lastIndex(where: { ".!?;:,".contains($0) }), head.distance(from: head.startIndex, to: cut) > 40 {
                let a = String(first[...cut]), b = String(first[first.index(after: cut)...])
                out[0] = a
                if !b.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { out.insert(b, at: 1) }
            }
        }
        return out
    }

    /// Versucht die gewählte Stimme; geht sie nicht (z. B. Gratis-Tarif), dann Brian.
    static var freeIds: Set<String> { Set(de.dropFirst(2).map { $0.id }) }
    static var useFree = false
    /// Azure zuerst; klappt das nicht, ElevenLabs (falls ein Schlüssel da ist).
    static func tts(_ text: String, voice: String, key: String, en: Bool) async throws -> Data {
        if AzureSpeech.key != nil {
            do { return try await AzureSpeech.tts(text, en: en) }
            catch { guard let ek = elKey else { throw error }; return try await elevenTTS(text, voice: voice, key: ek, en: en) }
        }
        return try await elevenTTS(text, voice: voice, key: key, en: en)
    }

    static func elevenTTS(_ text: String, voice: String, key: String, en: Bool) async throws -> Data {
        if useFree && !freeIds.contains(voice) { return try await ttsOnce(text, voice: freeVoice, key: key, en: en) }
        do { return try await ttsOnce(text, voice: voice, key: key, en: en) }
        catch {
            guard !freeIds.contains(voice) else { throw error }
            useFree = true
            if let d = try? await ttsOnce(text, voice: freeVoice, key: key, en: en) {
                lastFallback = error.localizedDescription
                return d
            }
            throw error
        }
    }
    static var lastFallback: String?

    static func ttsOnce(_ text: String, voice: String, key: String, en: Bool) async throws -> Data {
        var req = URLRequest(url: URL(string: "https://api.elevenlabs.io/v1/text-to-speech/\(voice)?output_format=mp3_44100_128")!)
        req.httpMethod = "POST"
        req.timeoutInterval = 60
        req.setValue(key, forHTTPHeaderField: "xi-api-key")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("audio/mpeg", forHTTPHeaderField: "Accept")
        let body: [String: Any] = ["text": text, "model_id": "eleven_flash_v2_5", "voice_settings": ["stability": 0.55, "similarity_boost": 0.8]]
        var b = body
        if active == "auto" { b["language_code"] = en ? "en" : "de" }
        req.httpBody = try JSONSerialization.data(withJSONObject: b)
        let (data, resp) = try await URLSession.shared.data(for: req)
        let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
        guard code == 200 else {
            var msg = "HTTP \(code)"
            if let j = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let d = j["detail"] as? [String: Any], let m = d["message"] as? String { msg = m }
            else if let t = String(data: data, encoding: .utf8), !t.isEmpty { msg += ": " + String(t.prefix(200)) }
            throw ElevenError(message: msg)
        }
        return data
    }

    static func stt(_ file: URL, key: String, en: Bool) async throws -> String {
        if AzureSpeech.key != nil {
            do { return try await AzureSpeech.stt(file, en: en) }
            catch { guard let ek = elKey else { throw error }; return try await elevenSTT(file, key: ek, en: en) }
        }
        return try await elevenSTT(file, key: key, en: en)
    }

    static func elevenSTT(_ file: URL, key: String, en: Bool) async throws -> String {
        let boundary = "jbv-\(UUID().uuidString)"
        var req = URLRequest(url: URL(string: "https://api.elevenlabs.io/v1/speech-to-text")!)
        req.httpMethod = "POST"
        req.timeoutInterval = 60
        req.setValue(key, forHTTPHeaderField: "xi-api-key")
        req.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        var body = Data()
        func field(_ name: String, _ value: String) {
            body.append("--\(boundary)\r\nContent-Disposition: form-data; name=\"\(name)\"\r\n\r\n\(value)\r\n".data(using: .utf8)!)
        }
        field("model_id", "scribe_v1")
        field("language_code", en ? "en" : "de")
        body.append("--\(boundary)\r\nContent-Disposition: form-data; name=\"file\"; filename=\"frage.wav\"\r\nContent-Type: audio/wav\r\n\r\n".data(using: .utf8)!)
        body.append(try Data(contentsOf: file))
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
        req.httpBody = body
        let (data, resp) = try await URLSession.shared.data(for: req)
        guard (resp as? HTTPURLResponse)?.statusCode == 200,
              let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else { throw URLError(.badServerResponse) }
        var text = (json["text"] as? String) ?? ""
        if let r = try? NSRegularExpression(pattern: "\\([^)]*\\)") {
            text = r.stringByReplacingMatches(in: text, range: NSRange(text.startIndex..., in: text), withTemplate: "")
        }
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

// MARK: - Sprechen statt Tippen

final class VoiceInput: NSObject, ObservableObject {
    static let shared = VoiceInput()
    @Published var recording = false
    @Published var working = false
    private var rec: AVAudioRecorder?
    private var file: URL { FileManager.default.temporaryDirectory.appendingPathComponent("frage.wav") }

    var available: Bool { Eleven.key != nil }

    func toggle(en: Bool, done: @escaping (String) -> Void) {
        if recording { finish(en: en, done: done); return }
        AVAudioApplication.requestRecordPermission { ok in
            DispatchQueue.main.async { if ok { self.start() } }
        }
    }

    private func start() {
        Speaker.shared.stop()
        let s = AVAudioSession.sharedInstance()
        try? s.setCategory(.playAndRecord, mode: .spokenAudio, options: [.defaultToSpeaker, .allowBluetooth])
        try? s.setActive(true)
        let settings = wavRecordSettings
        rec = try? AVAudioRecorder(url: file, settings: settings)
        if rec?.record() == true { recording = true }
    }

    private func finish(en: Bool, done: @escaping (String) -> Void) {
        rec?.stop(); rec = nil; recording = false
        guard let key = Eleven.key else { return }
        working = true
        let url = file
        Task {
            let text = try? await Eleven.stt(url, key: key, en: en)
            await MainActor.run {
                self.working = false
                if let text, !text.isEmpty { done(text) }
            }
        }
    }
}

// MARK: - Schwebender KI-Knopf mit dem Kopf von Jesus

struct JesusHead: View {
    var size: CGFloat = 64
    /// Ausschnitt aus Heinrich Hofmanns „Christus in Gethsemane“ (gemeinfrei)
    static let head: UIImage? = {
        guard let ui = UIImage(named: "photo_hofmann_gethsemane"), let cg = ui.cgImage else { return nil }
        let w = CGFloat(cg.width), h = CGFloat(cg.height)
        let r = CGRect(x: w * 0.375, y: h * 0.2452, width: w * 0.177, height: w * 0.177).integral
        guard let c = cg.cropping(to: r) else { return nil }
        return UIImage(cgImage: c)
    }()

    var body: some View {
        ZStack {
            Circle().fill(Theme.card)
            if let img = JesusHead.head {
                Image(uiImage: img).resizable().scaledToFill()
            } else {
                CrossIcon(size: size * 0.5).foregroundStyle(Theme.gold)
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .overlay(Circle().stroke(Theme.gold, lineWidth: 3))
        .shadow(color: .black.opacity(0.45), radius: 12, y: 6)
    }
}

struct KIFab: View {
    @Binding var open: Bool
    @AppStorage("ki.icon") private var on = true
    @AppStorage("ki.fabX") private var fx = 0.86
    @AppStorage("ki.fabY") private var fy = 0.72
    @AppStorage("ki.fabSize") private var fabSize = 1.0
    @AppStorage("lang") private var lang = "de"
    @State private var drag: CGSize = .zero
    @State private var dragging = false

    var body: some View {
        GeometryReader { g in
            let base = CGPoint(x: fx * g.size.width, y: fy * g.size.height)
            let cur = CGPoint(x: base.x + drag.width, y: base.y + drag.height)
            let hot = cur.y > g.size.height - 120 && abs(cur.x - g.size.width / 2) < 130
            ZStack {
                if dragging {
                    Label(lang == "de" ? "Hierher ziehen zum Ausblenden" : "Drag here to hide", systemImage: "xmark.circle.fill")
                        .font(.app(size: 14, weight: .semibold)).foregroundStyle(.white)
                        .padding(.horizontal, 18).padding(.vertical, 12)
                        .background(hot ? Color.red : Color.black.opacity(0.6), in: Capsule())
                        .position(x: g.size.width / 2, y: g.size.height - 70)
                }
                JesusHead(size: 64 * CGFloat(fabSize))
                    .scaleEffect(dragging ? 1.08 : 1)
                    .position(cur)
                    .onTapGesture { open = true }
                    .gesture(DragGesture(minimumDistance: 6)
                        .onChanged { v in dragging = true; drag = v.translation }
                        .onEnded { v in
                            let p = CGPoint(x: base.x + v.translation.width, y: base.y + v.translation.height)
                            if p.y > g.size.height - 120 && abs(p.x - g.size.width / 2) < 130 {
                                withAnimation { on = false }
                            } else {
                                fx = min(0.92, max(0.08, p.x / g.size.width))
                                fy = min(0.88, max(0.1, p.y / g.size.height))
                            }
                            drag = .zero; dragging = false
                        })
                    .accessibilityLabel(lang == "de" ? "Bibel-KI öffnen" : "Open Bible AI")
            }
        }
    }
}

// MARK: - Einstellungen: Bibel-KI & Stimme

struct VoiceSettingsView: View {
    @AppStorage("lang") private var lang = "de"
    @AppStorage("ki.icon") private var kiIcon = true
    @AppStorage("ki.autoRead") private var autoRead = false
    @AppStorage("voice.de") private var voiceDe = Eleven.de[0].id
    @AppStorage("voice.en") private var voiceEn = Eleven.en[0].id
    @AppStorage("voice.active") private var voiceActive = "auto"
    @AppStorage("az.de") private var azDe = AzureSpeech.de[0].id
    @AppStorage("az.en") private var azEn = AzureSpeech.en[0].id
    @AppStorage("voice.vol") private var vol = 1.0
    @AppStorage("voice.rate") private var rate = 1.0
    @State private var talk = false
    @ObservedObject private var speaker = Speaker.shared

    var body: some View {
        let t = Loc(lang)
        let az = AzureSpeech.key != nil
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(t("Bibel-KI & Stimme", "Bible AI & voice")).font(.app(size: 28, weight: .bold)).foregroundStyle(Theme.text)
                VStack(spacing: 0) {
                    Toggle(t("KI-Icon (schwebender Knopf)", "AI icon (floating button)"), isOn: $kiIcon).tint(Theme.gold).padding(.vertical, 8)
                    Text(t("Die Bibel-KI findest du auch ganz oben unter „Mehr“.", "The Bible AI is also at the very top of “More”."))
                        .font(.app(size: 12)).foregroundStyle(Theme.muted).frame(maxWidth: .infinity, alignment: .leading)
                    Divider().overlay(Theme.line).padding(.vertical, 6)
                    Toggle(t("Antworten automatisch vorlesen", "Read answers aloud automatically"), isOn: $autoRead).tint(Theme.gold).padding(.vertical, 8)
                }
                .font(.app(size: 15)).foregroundStyle(Theme.text)
                .padding(16).card(radius: 18)

                VStack(alignment: .leading, spacing: 10) {
                    Button { talk = true } label: {
                        Label(t("Gespräch starten", "Start a conversation"), systemImage: "waveform").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .fullScreenCover(isPresented: $talk) { TalkView(model: ChatModel.shared) }
                    Text(t("Sprache der Stimme", "Voice language")).font(.app(size: 13, weight: .semibold)).foregroundStyle(Theme.muted)
                    Picker("", selection: $voiceActive) {
                        Text(t("Automatisch", "Automatic")).tag("auto")
                        Text(t("Deutsch", "German")).tag("de")
                        Text(t("Englisch", "English")).tag("en")
                    }.pickerStyle(.segmented)
                    HStack {
                        Text(t("Deutsche Stimme", "German voice")).font(.app(size: 13, weight: .semibold)).foregroundStyle(Theme.muted)
                        Spacer(minLength: 8)
                        Picker("", selection: $azDe) { ForEach(AzureSpeech.de, id: \.id) { v in Text(t(v.name, v.name.components(separatedBy: " – ")[0])).tag(v.id) } }.pickerStyle(.menu).labelsHidden().tint(Theme.gold)
                    }
                    HStack {
                        Text(t("Englische Stimme (US)", "English voice (US)")).font(.app(size: 13, weight: .semibold)).foregroundStyle(Theme.muted)
                        Spacer(minLength: 8)
                        Picker("", selection: $azEn) { ForEach(AzureSpeech.en, id: \.id) { Text($0.name).tag($0.id) } }.pickerStyle(.menu).labelsHidden().tint(Theme.gold)
                    }
                    Text(az ? t("Stimmen von Microsoft Azure", "Voices by Microsoft Azure") : t("Kein Stimmen-Schlüssel – es spricht die iPhone-Stimme.", "No voice key – the iPhone voice is used."))
                        .font(.app(size: 12)).foregroundStyle(Theme.muted)
                    HStack { Text(t("Lautstärke", "Volume")).font(.app(size: 13, weight: .semibold)).foregroundStyle(Theme.muted); Spacer(); Text("\(Int((vol * 100).rounded())) %").font(.app(size: 13)).foregroundStyle(Theme.muted) }
                    Slider(value: $vol, in: 0.1...1, step: 0.05).tint(Theme.gold)
                    HStack { Text(t("Sprechtempo", "Speaking speed")).font(.app(size: 13, weight: .semibold)).foregroundStyle(Theme.muted); Spacer(); Text("\(Int((rate * 100).rounded())) %").font(.app(size: 13)).foregroundStyle(Theme.muted) }
                    Slider(value: $rate, in: 0.75...1.25, step: 0.05).tint(Theme.gold)
                    Button {
                        if speaker.speaking { speaker.stop() }
                        else { speaker.speak(lang == "de" ? "Der Herr ist mein Hirte, mir wird nichts mangeln." : "The Lord is my shepherd; I shall not want.", en: lang != "de") }
                    } label: {
                        Label(speaker.speaking ? t("Stopp", "Stop") : t("Stimme testen", "Test voice"), systemImage: speaker.speaking ? "stop.fill" : "speaker.wave.2.fill")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    if speaker.lastError == nil, let fb = Eleven.lastFallback {
                        Text(t("Gewählte Stimme geht nicht – Brian liest vor. Grund: ", "Chosen voice unavailable – Brian is reading. Reason: ") + fb)
                            .font(.app(size: 12)).foregroundStyle(.orange)
                    }
                    if let err = speaker.lastError {
                        Text(t("Stimmen-Fehler (iPhone-Stimme wurde benutzt): ", "Voice error (iPhone voice used): ") + err)
                            .font(.app(size: 12)).foregroundStyle(.red)
                    }
                }
                .padding(16).card(radius: 18)

                if Eleven.key == nil {
                    Text(t("Hinweis: In dieser Version ist kein ElevenLabs-Schlüssel eingebaut – es wird die iPhone-Stimme benutzt und Sprechen ist aus.",
                           "Note: no ElevenLabs key is built into this version – the iPhone voice is used and speaking is off."))
                        .font(.app(size: 12)).foregroundStyle(Theme.muted)
                }
            }
            .padding(20)
            .tabBarSpace()
        }
        .background(AppBackground())
    }
}

// MARK: - Propheten-Quiz: 100 Fragen über Jesus

struct ProphetQuestion: Decodable, Identifiable {
    let id: Int
    let q: String
    let q_en: String
    let o: [String]
    let o_en: [String]
    let r: String
    let r_en: String
    /// 1 = gehört zu Jesus und den Propheten (steht in einer anderen Sammlung)
    var p: Int? = nil

    static func load(_ file: String) -> [ProphetQuestion] {
        guard let url = Bundle.main.url(forResource: file, withExtension: "json"), let data = try? Data(contentsOf: url) else { return [] }
        return (try? JSONDecoder().decode([ProphetQuestion].self, from: data)) ?? []
    }
}

enum ProphetQuiz {
    /// Das größte Quiz der App: eigene Fragen und alle passenden aus den anderen Sammlungen
    static let all: [ProphetQuestion] = ProphetQuestion.load("prophet_quiz") + ["daily_quiz", "quiz_hard"].flatMap { ProphetQuestion.load($0).filter { $0.p == 1 } }
    static let badges: [(min: Int, icon: String, de: String, en: String)] = [
        (90, "🏆", "Prophet in Gold", "Gold prophet"), (75, "🥈", "Prophet in Silber", "Silver prophet"), (50, "🥉", "Prophet in Bronze", "Bronze prophet")
    ]
    static func badge(_ n: Int) -> (min: Int, icon: String, de: String, en: String)? { badges.first { n >= $0.min } }
    /// Senfkörner je Runde nach richtigen Antworten (einmal am Tag)
    static let rewards: [(min: Int, seeds: Int)] = [(90, 50), (80, 40), (70, 30), (60, 20), (50, 10), (40, 5)]
    static func seeds(_ n: Int) -> Int { rewards.first { n >= $0.min }?.seeds ?? 0 }
}

struct ProphetQuizView: View {
    @AppStorage("lang") private var lang = "de"
    @AppStorage("pq.best") private var best = 0
    @AppStorage("pq.badges") private var badgesRaw = ""
    @State private var order: [Int] = []
    @State private var index = 0
    @State private var score = 0
    @State private var picked: Int? = nil
    @State private var sel: Int? = nil
    @State private var optOrder: [Int] = [0, 1, 2, 3]
    @State private var running = false
    @State private var finished = false
    @State private var passage: BiblePassage? = nil
    @State private var confirmReset = false
    @State private var earned = 0

    private var en: Bool { lang != "de" }

    var body: some View {
        let t = Loc(lang)
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if finished { result(t) }
                else if running, index < order.count { question(t) }
                else { intro(t) }
            }
            .padding(20)
            .tabBarSpace()
        }
        .background(AppBackground())
        .navigationTitle(t("Propheten-Quiz", "Prophet quiz"))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $passage) { p in PassageSheet(passage: p) }
    }

    private func intro(_ t: Loc) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("📜 " + t("Propheten-Quiz", "Prophet quiz")).font(.app(size: 28, weight: .bold)).foregroundStyle(Theme.text)
            Text(t("Das größte Quiz der App: \(ProphetQuiz.all.count) Fragen über Jesus und die Propheten, je Runde 100 davon. Jederzeit spielbar.", "The biggest quiz in the app: \(ProphetQuiz.all.count) questions about Jesus and the prophets, 100 per round. Play any time."))
                .font(.app(size: 15)).foregroundStyle(Theme.muted)
            VStack(spacing: 12) {
                HStack { Text(t("Bestes Ergebnis", "Best score")); Spacer(); Text("\(best) / 100 \(ProphetQuiz.badge(best)?.icon ?? "")").foregroundStyle(Theme.gold).bold() }
                HStack(spacing: 18) {
                    ForEach(ProphetQuiz.badges.reversed(), id: \.min) { b in
                        VStack { Text(b.icon).font(.system(size: 32)); Text((en ? b.en : b.de) + "\n" + t("ab", "from") + " \(b.min)").font(.app(size: 11)).multilineTextAlignment(.center) }
                            .opacity(badgesRaw.split(separator: ",").contains(Substring(String(b.min))) ? 1 : 0.3)
                    }
                }
            }
            .font(.app(size: 15)).foregroundStyle(Theme.text).padding(16).card(radius: 18)
            VStack(alignment: .leading, spacing: 6) {
                Text(t("Senfkörner je Runde (einmal am Tag)", "Mustard seeds per round (once a day)")).font(.app(size: 13, weight: .semibold)).foregroundStyle(Theme.text)
                HStack(spacing: 6) {
                    ForEach(ProphetQuiz.rewards, id: \.min) { r in
                        VStack(spacing: 2) {
                            Text("\(r.min)+").font(.app(size: 12, weight: .bold)).foregroundStyle(Theme.muted)
                            Text("+\(r.seeds)").font(.app(size: 14, weight: .bold)).foregroundStyle(Theme.gold)
                        }
                        .frame(maxWidth: .infinity).padding(.vertical, 8).background(Theme.gold.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
            .padding(14).card(radius: 18)
            Text(t("Abzeichen: Bronze ab 50, Silber ab 75, Gold ab 90 richtigen Antworten.", "Badges: bronze from 50, silver from 75, gold from 90 correct answers."))
                .font(.app(size: 12)).foregroundStyle(Theme.muted)
            Button(t("Quiz starten", "Start quiz")) { start() }.buttonStyle(PrimaryButtonStyle())
            if best > 0 || !badgesRaw.isEmpty {
                Button(role: .destructive) { confirmReset = true } label: {
                    Label(t("Fortschritt löschen und neu anfangen", "Delete progress and start over"), systemImage: "arrow.counterclockwise")
                        .font(.app(size: 14, weight: .semibold)).frame(maxWidth: .infinity)
                }
                .foregroundStyle(Theme.rose)
                .confirmationDialog(t("Bestes Ergebnis und Abzeichen löschen?", "Delete best score and badges?"), isPresented: $confirmReset, titleVisibility: .visible) {
                    Button(t("Löschen und neu anfangen", "Delete and start over"), role: .destructive) { best = 0; badgesRaw = ""; start() }
                    Button(t("Abbrechen", "Cancel"), role: .cancel) {}
                }
            }
        }
    }

    private func question(_ t: Loc) -> some View {
        let q = ProphetQuiz.all[order[index]]
        let opts = en ? q.o_en : q.o
        return VStack(alignment: .leading, spacing: 14) {
            HStack { Text(t("Frage", "Question") + " \(index + 1) / 100").foregroundStyle(Theme.muted); Spacer(); Text("\(score) ✓").foregroundStyle(Theme.gold).bold() }
                .font(.app(size: 13, weight: .semibold))
            ProgressView(value: Double(index), total: 100).tint(Theme.gold)
            Text(en ? q.q_en : q.q).font(.app(size: 21, weight: .bold)).foregroundStyle(Theme.text).fixedSize(horizontal: false, vertical: true)
            ForEach(optOrder, id: \.self) { k in
                Button {
                    guard picked == nil else { return }
                    sel = k
                } label: {
                    HStack {
                        Text(opts[k]).font(.app(size: 16, weight: .semibold)).multilineTextAlignment(.leading)
                        Spacer()
                        if picked != nil && k == 0 { Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.sage) }
                        if picked == k && k != 0 { Image(systemName: "xmark.circle.fill").foregroundStyle(Theme.rose) }
                    }
                    .foregroundStyle(Theme.text).padding(14)
                    .background(picked != nil && k == 0 ? Theme.sage.opacity(0.18) : picked == k ? Theme.rose.opacity(0.18) : .clear, in: RoundedRectangle(cornerRadius: 16))
                    .card(radius: 16)
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(sel == k ? Theme.lav : .clear, lineWidth: 2))
                }
                .buttonStyle(.plain)
            }
            if let s = sel, picked == nil {
                ConfirmButton { picked = s; sel = nil; if s == 0 { score += 1 } }
            }
            if picked != nil {
                Button { passage = BiblePassage.find(in: q.r, en: false) } label: {
                    Label(t("Nachlesen: ", "Read: ") + (en ? q.r_en : q.r), systemImage: "book")
                }
                .font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.gold)
                Button(index + 1 < order.count ? t("Weiter", "Next") : t("Ergebnis", "Result")) { next() }.buttonStyle(PrimaryButtonStyle())
            }
        }
    }

    private func result(_ t: Loc) -> some View {
        let b = ProphetQuiz.badge(score)
        return VStack(spacing: 16) {
            Text(b?.icon ?? "🙏").font(.system(size: 64))
            Text("\(score) / 100").font(.app(size: 32, weight: .bold)).foregroundStyle(Theme.text)
            Text(b.map { en ? $0.en : $0.de } ?? t("Noch kein Abzeichen – ab 50 richtigen gibt es Bronze.", "No badge yet – 50 correct earns bronze."))
                .font(.app(size: 16)).foregroundStyle(Theme.muted).multilineTextAlignment(.center)
            if earned > 0 {
                Text("+\(earned) " + t("Senfkörner", "mustard seeds")).font(.app(size: 18, weight: .bold)).foregroundStyle(Theme.sage)
            } else if ProphetQuiz.seeds(score) > 0 {
                Text(t("Senfkörner gibt es einmal am Tag – morgen wieder.", "Seeds are given once a day – again tomorrow.")).font(.app(size: 13)).foregroundStyle(Theme.muted).multilineTextAlignment(.center)
            }
            Button(t("Nochmal spielen", "Play again")) { start() }.buttonStyle(PrimaryButtonStyle())
        }
        .frame(maxWidth: .infinity)
        .padding(20).card(radius: 20)
    }

    private func start() {
        sel = nil
        order = Array(Array(ProphetQuiz.all.indices).shuffled().prefix(100))
        index = 0; score = 0; picked = nil; optOrder = [0, 1, 2, 3].shuffled()
        finished = false; running = !order.isEmpty
    }

    private func next() {
        if index + 1 < order.count {
            index += 1; picked = nil; optOrder = [0, 1, 2, 3].shuffled()
        } else {
            running = false; finished = true
            if score > best { best = score }
            let pts = ProphetQuiz.seeds(score)
            earned = pts > 0 && GameStore.shared.award(pts, once: "pq.\(DayKey.of(Date()))", counter: "quiz") ? pts : 0
            if let b = ProphetQuiz.badge(score) {
                var got = Set(badgesRaw.split(separator: ",").map(String.init)); got.insert(String(b.min))
                badgesRaw = got.sorted().joined(separator: ",")
            }
        }
    }
}


// MARK: - Gespräch: freihändig – hört zu, merkt Sprechpausen, antwortet

final class HandsFree: NSObject, ObservableObject {
    @Published var listening = false      // Mikro offen, wartet auf Sprache
    @Published var hearing = false        // es wird gerade gesprochen
    @Published var working = false        // Sprache wird erkannt
    private var rec: AVAudioRecorder?
    private var timer: Timer?
    private var spoke = false
    private var lastVoice = Date()
    private var started = Date()
    private var file: URL { FileManager.default.temporaryDirectory.appendingPathComponent("gespraech.wav") }
    var onText: ((String) -> Void)?
    var en = false

    func start() {
        stop()
        let s = AVAudioSession.sharedInstance()
        try? s.setCategory(.playAndRecord, mode: .spokenAudio, options: [.defaultToSpeaker, .allowBluetooth])
        try? s.setActive(true)
        let settings = wavRecordSettings
        rec = try? AVAudioRecorder(url: file, settings: settings)
        rec?.isMeteringEnabled = true
        guard rec?.record() == true else { return }
        spoke = false; started = Date(); lastVoice = Date()
        listening = true; hearing = false
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in self?.tick() }
    }

    private func tick() {
        guard let r = rec else { return }
        r.updateMeters()
        let p = r.averagePower(forChannel: 0)
        if p > -38 { spoke = true; lastVoice = Date(); hearing = true }
        else if spoke && Date().timeIntervalSince(lastVoice) > 0.9 { finish() }
        else if !spoke && Date().timeIntervalSince(started) > 30 { start() }   // lange Stille: neu anfangen, nichts senden
        if p <= -38 { hearing = false }
    }

    /// Aufnahme beenden und auswerten (auch per Antippen)
    func finish() {
        guard rec != nil else { return }
        let had = spoke
        timer?.invalidate(); timer = nil
        rec?.stop(); rec = nil
        listening = false; hearing = false
        guard had, let key = Eleven.key else { return }
        working = true
        let f = file, e = en
        Task {
            let text = (try? await Eleven.stt(f, key: key, en: e)) ?? ""
            await MainActor.run {
                self.working = false
                let t = text.replacingOccurrences(of: "\\([^)]*\\)", with: "", options: .regularExpression).trimmingCharacters(in: .whitespacesAndNewlines)
                if t.isEmpty { self.start() } else { self.onText?(t) }
            }
        }
    }

    func stop() {
        timer?.invalidate(); timer = nil
        rec?.stop(); rec = nil
        listening = false; hearing = false
    }
}

struct TalkView: View {
    @ObservedObject var model: ChatModel
    @Environment(\.dismiss) private var dismiss
    @AppStorage("lang") private var lang = "de"
    @AppStorage("faith") private var faithRaw = "christ"
    @StateObject private var ear = HandsFree()
    @ObservedObject private var speaker = Speaker.shared
    @State private var muted = false
    @State private var waiting = false
    @State private var typing = false
    @State private var typed = ""
    @State private var showLog = false
    @State private var started = Date()
    @State private var linkPassage: BiblePassage? = nil
    @FocusState private var fieldFocus: Bool
    /// Begrüßung nur einmal pro App-Sitzung
    static var greeted = false

    private var de: Bool { lang == "de" }
    private var active: Bool { ear.hearing || (speaker.speaking && !speaker.paused) }
    private var state: String {
        if speaker.speaking && (speaker.paused || !speaker.loading || waiting) { return speaker.paused ? (de ? "Pausiert" : "Paused") : (de ? "Antwortet …" : "Answering …") }
        if ear.working || waiting || speaker.loading { return de ? "Denkt nach …" : "Thinking …" }
        if muted { return de ? "Mikrofon stumm" : "Microphone muted" }
        if ear.hearing { return de ? "Ich höre dich …" : "Listening to you …" }
        if ear.listening { return de ? "Sprich einfach" : "Just speak" }
        return de ? "Verbinde …" : "Connecting …"
    }
    /// Live-Untertitel: letzte Frage und Antwort
    private var lastUser: String? { model.messages.last(where: { $0.role == .user })?.text }
    private var lastAnswer: String? { model.messages.last(where: { $0.role == .model })?.text }

    var body: some View {
        ZStack {
            // Ruhiger Anruf-Hintergrund
            LinearGradient(colors: [Color(red: 0.07, green: 0.08, blue: 0.13), Color(red: 0.12, green: 0.10, blue: 0.16), Color(red: 0.05, green: 0.06, blue: 0.10)],
                           startPoint: .top, endPoint: .bottom).ignoresSafeArea()
            RadialGradient(colors: [Theme.gold.opacity(active ? 0.28 : 0.14), .clear], center: .center, startRadius: 10, endRadius: 360)
                .ignoresSafeArea().animation(.easeInOut(duration: 0.8), value: active)

            VStack(spacing: 0) {
                // Kopfzeile: Verlauf · Titel + Dauer · Minimieren
                HStack {
                    callIcon("text.bubble", de ? "Verlauf" : "Transcript") { showLog = true }
                    Spacer()
                    VStack(spacing: 2) {
                        Text(de ? "Bibel-KI" : "Bible AI").font(.app(size: 17, weight: .semibold)).foregroundStyle(.white)
                        TimelineView(.periodic(from: .now, by: 1)) { ctx in
                            Text(duration(ctx.date)).font(.system(size: 13, weight: .medium).monospacedDigit()).foregroundStyle(.white.opacity(0.6))
                        }
                    }
                    Spacer()
                    callIcon("chevron.down", de ? "Minimieren" : "Minimize") { close() }
                }
                .padding(.horizontal, 20).padding(.top, 8)

                Spacer(minLength: 20)

                // Avatar mit Wellen
                ZStack {
                    ForEach(0..<3) { i in
                        Circle().stroke(Theme.gold.opacity(0.22 - Double(i) * 0.06), lineWidth: 2)
                            .frame(width: 170 + CGFloat(i) * 46, height: 170 + CGFloat(i) * 46)
                            .scaleEffect(active ? 1.08 : 0.96)
                            .animation(.easeInOut(duration: 1.1 + Double(i) * 0.25).repeatForever(autoreverses: true), value: active)
                    }
                    Circle().fill(LinearGradient(colors: [Theme.gold, Theme.gold.opacity(0.55)], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 150, height: 150)
                        .shadow(color: Theme.gold.opacity(0.5), radius: active ? 40 : 18)
                    Image(systemName: "book.closed.fill").font(.system(size: 54, weight: .regular)).foregroundStyle(Theme.onGold)
                    CrossIcon(size: 26).foregroundStyle(Theme.gold).offset(y: -2)
                }
                .onTapGesture { tap() }
                .accessibilityLabel(de ? "Sprechen oder unterbrechen" : "Speak or interrupt")

                Text(state).font(.app(size: 16, weight: .medium)).foregroundStyle(.white.opacity(0.85))
                    .padding(.top, 34).contentTransition(.opacity).animation(.easeInOut, value: state)

                // Live-Untertitel
                VStack(spacing: 10) {
                    if let u = lastUser {
                        Text("„\(u)“").font(.app(size: 14)).foregroundStyle(.white.opacity(0.55)).lineLimit(2).multilineTextAlignment(.center)
                    }
                    if let a = lastAnswer {
                        ScrollView {
                            Text(LocalizedStringKey(a)).font(.app(size: 17, design: .serif)).foregroundStyle(.white.opacity(0.95))
                                .tint(Theme.gold).multilineTextAlignment(.center).frame(maxWidth: .infinity)
                                .environment(\.openURL, OpenURLAction { url in
                                    if let p = BiblePassage.from(url: url, en: !de) { linkPassage = p; return .handled }
                                    return .systemAction
                                })
                        }
                        .frame(maxHeight: 170)
                    }
                }
                .padding(.horizontal, 28).padding(.top, 18)

                Spacer(minLength: 16)

                if typing {
                    HStack(spacing: 8) {
                        TextField(de ? "Frage tippen …" : "Type a question …", text: $typed)
                            .focused($fieldFocus).submitLabel(.send).onSubmit { sendTyped() }
                            .padding(.horizontal, 16).frame(height: 48)
                            .background(.white.opacity(0.12), in: Capsule()).foregroundStyle(.white)
                        Button { sendTyped() } label: {
                            Image(systemName: "arrow.up").font(.system(size: 18, weight: .bold)).foregroundStyle(Theme.onGold)
                                .frame(width: 48, height: 48).background(Theme.gold, in: Circle())
                        }
                    }
                    .padding(.horizontal, 20).padding(.bottom, 14)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                // Anruf-Knöpfe
                HStack(alignment: .top, spacing: 0) {
                    control(muted ? "mic.slash.fill" : "mic.fill", de ? (muted ? "Stumm" : "Mikro") : (muted ? "Muted" : "Mic"), on: muted) {
                        muted.toggle()
                        if muted { ear.stop() } else if !speaker.speaking && !waiting { ear.start() }
                    }
                    control(speaker.paused ? "play.fill" : "pause.fill", de ? "Pause" : "Pause", on: speaker.paused, enabled: speaker.speaking) { speaker.toggle() }
                    control("keyboard", de ? "Tippen" : "Type", on: typing) {
                        withAnimation(.snappy) { typing.toggle() }
                        if typing { ear.stop(); fieldFocus = true } else { listenAgain() }
                    }
                    VStack(spacing: 8) {
                        Button { close() } label: {
                            Image(systemName: "phone.down.fill").font(.system(size: 24, weight: .semibold)).foregroundStyle(.white)
                                .frame(width: 68, height: 68).background(Color.red, in: Circle())
                        }
                        .accessibilityLabel(de ? "Gespräch beenden" : "End conversation")
                        Text(de ? "Beenden" : "End").font(.app(size: 12)).foregroundStyle(.white.opacity(0.7))
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(.horizontal, 12).padding(.bottom, 14)
            }
        }
        .preferredColorScheme(.dark)
        .sheet(item: $linkPassage) { p in PassageSheet(passage: p) }
        .sheet(isPresented: $showLog) { TalkLog(model: model, de: de) }
        .onAppear { started = Date(); start() }
        .onDisappear { model.onPartial = nil; ear.stop(); speaker.stop() }
        .onChange(of: model.streaming) { _, running in
            guard !running, waiting else { return }
            waiting = false
            model.onPartial = nil
            if let last = model.messages.last, last.role == .model { speaker.endLive(last.text) } else { speaker.stop() }
            if !speaker.speaking { listenAgain() }
        }
        .onChange(of: speaker.speaking) { _, sp in if !sp && !waiting { listenAgain() } }
    }

    private func duration(_ now: Date) -> String {
        let s = max(0, Int(now.timeIntervalSince(started)))
        return String(format: "%d:%02d", s / 60, s % 60)
    }

    private func callIcon(_ icon: String, _ label: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon).font(.system(size: 17, weight: .semibold)).foregroundStyle(.white)
                .frame(width: 42, height: 42).background(.white.opacity(0.12), in: Circle())
        }
        .accessibilityLabel(label)
    }

    private func control(_ icon: String, _ label: String, on: Bool, enabled: Bool = true, _ action: @escaping () -> Void) -> some View {
        VStack(spacing: 8) {
            Button(action: action) {
                Image(systemName: icon).font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(on ? Color.black : .white)
                    .frame(width: 64, height: 64)
                    .background(on ? Color.white : Color.white.opacity(0.14), in: Circle())
            }
            .disabled(!enabled).opacity(enabled ? 1 : 0.4)
            .accessibilityLabel(label)
            Text(label).font(.app(size: 12)).foregroundStyle(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
    }

    private func start() {
        ear.en = !de
        ear.onText = { send($0) }
        if !Self.greeted {
            Self.greeted = true
            let g = de ? "Friede sei mit dir. Ich bin die Bibel-KI. Was liegt dir heute auf dem Herzen?"
                       : "Peace be with you. I am the Bible AI. What is on your heart today?"
            model.messages.append(ChatMessage(role: .model, text: g))
            speaker.speak(g, en: !de)
        } else { ear.start() }
    }
    private func send(_ text: String) {
        guard !model.streaming else { listenAgain(); return }
        waiting = true
        // schon beim ersten fertigen Satz mitsprechen
        speaker.beginLive(en: !de)
        model.onPartial = { speaker.feedLive($0) }
        model.send(text, faith: FaithMode(rawValue: faithRaw) ?? .christ, lang: lang)
    }
    private func sendTyped() {
        let q = typed.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return }
        typed = ""; ear.stop(); speaker.stop(); send(q)
        withAnimation(.snappy) { typing = false }
    }
    private func listenAgain() {
        guard !muted, !waiting, !typing else { return }
        ear.start()
    }
    private func tap() {
        if speaker.speaking || speaker.loading { speaker.stop(); listenAgain(); return }
        if ear.listening { ear.finish(); return }
        if !muted && !waiting && !ear.working { ear.start() }
    }
    private func close() { ear.stop(); speaker.stop(); dismiss() }
}

/// Verlauf des Gesprächs (gleich wie im Chat)
struct TalkLog: View {
    @ObservedObject var model: ChatModel
    let de: Bool
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 12) {
                    ForEach(model.messages) { m in
                        HStack {
                            if m.role == .user { Spacer(minLength: 40) }
                            Text(LocalizedStringKey(m.text)).font(.app(size: 15, design: m.role == .model ? .serif : .default))
                                .foregroundStyle(m.role == .user ? Theme.onGold : Theme.text).tint(Theme.gold)
                                .padding(12)
                                .background(m.role == .user ? Theme.gold : Theme.card, in: RoundedRectangle(cornerRadius: 18))
                            if m.role != .user { Spacer(minLength: 40) }
                        }
                    }
                }
                .padding(16)
            }
            .background(AppBackground())
            .navigationTitle(de ? "Verlauf" : "Transcript").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button(de ? "Fertig" : "Done") { dismiss() } } }
        }
        .presentationDetents([.medium, .large])
    }
}
