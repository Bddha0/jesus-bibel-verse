import Foundation
import AVFoundation
import UserNotifications
import SwiftUI

// MARK: - Bibel (Luther 1912 / King James, im App-Paket gespeichert)

final class BibleStore: ObservableObject {
    @Published private(set) var loaded: [String: [[[String]]]] = [:]
    private var loading: Set<String> = []

    private struct File: Decodable { let books: [[[String]]] }

    func books(_ lang: String) -> [[[String]]]? { loaded[lang] }

    func load(_ lang: String) {
        guard loaded[lang] == nil, !loading.contains(lang) else { return }
        loading.insert(lang)
        DispatchQueue.global(qos: .userInitiated).async {
            var result: [[[String]]] = []
            if let url = Bundle.main.url(forResource: "bible_\(lang)", withExtension: "json"),
               let data = try? Data(contentsOf: url),
               let file = try? JSONDecoder().decode(File.self, from: data) {
                result = file.books
            }
            DispatchQueue.main.async {
                self.loaded[lang] = result
                self.loading.remove(lang)
            }
        }
    }

    func chapter(_ lang: String, book: Int, chapter: Int) -> [String] {
        guard let b = loaded[lang], book >= 1, book <= b.count,
              chapter >= 1, chapter <= b[book - 1].count else { return [] }
        return b[book - 1][chapter - 1]
    }

    func chapterCount(_ lang: String, book: Int) -> Int {
        guard let b = loaded[lang], book >= 1, book <= b.count else { return 1 }
        return max(1, b[book - 1].count)
    }

    /// Einfache Volltextsuche (max. 60 Treffer).
    func search(_ lang: String, _ query: String) -> [SearchHit] {
        let raw = query.trimmingCharacters(in: .whitespaces)
        guard raw.count >= 2, let b = loaded[lang] else { return [] }
        // 1) Bibelstelle, z. B. „Johannes 3,16“, „Joh 3“, „1. Mose 1:1“, „Psalm 23“
        if let ref = Self.parseReference(raw, en: lang == "en"),
           ref.book - 1 < b.count, ref.chapter - 1 < b[ref.book - 1].count {
            let verses = b[ref.book - 1][ref.chapter - 1]
            if let v = ref.verse, v - 1 < verses.count {
                return [SearchHit(book: ref.book, chapter: ref.chapter, verse: v, text: verses[v - 1])]
            }
            return verses.enumerated().map { SearchHit(book: ref.book, chapter: ref.chapter, verse: $0.offset + 1, text: $0.element) }
        }
        // 2) Wörter – alle müssen vorkommen, ohne Groß/Klein und Umlaut-Unterschiede
        let words = Self.fold(raw).split(separator: " ").map(String.init).filter { $0.count >= 2 }
        guard !words.isEmpty else { return [] }
        var hits: [SearchHit] = []
        outer: for (bi, chapters) in b.enumerated() {
            for (ci, verses) in chapters.enumerated() {
                for (vi, text) in verses.enumerated() {
                    let f = Self.fold(text)
                    if words.allSatisfy({ f.contains($0) }) {
                        hits.append(SearchHit(book: bi + 1, chapter: ci + 1, verse: vi + 1, text: text))
                        if hits.count >= 200 { break outer }
                    }
                }
            }
        }
        return hits
    }

    static func fold(_ s: String) -> String {
        s.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "de_DE"))
            .replacingOccurrences(of: "ß", with: "ss")
    }

    /// Erkennt Bibelstellen wie „Johannes 3,16“ oder „1. Mose 1“.
    static func parseReference(_ q: String, en: Bool) -> (book: Int, chapter: Int, verse: Int?)? {
        let pattern = #"^\s*([1-5]?\.?\s?[A-Za-zÄÖÜäöüß\.\s]+?)\s*(\d+)\s*(?:[,:]\s*(\d+))?\s*$"#
        guard let re = try? NSRegularExpression(pattern: pattern),
              let m = re.firstMatch(in: q, range: NSRange(q.startIndex..., in: q)),
              let r1 = Range(m.range(at: 1), in: q), let r2 = Range(m.range(at: 2), in: q),
              let chapter = Int(q[r2]) else { return nil }
        let name = fold(String(q[r1])).replacingOccurrences(of: " ", with: "").replacingOccurrences(of: ".", with: "")
        guard name.count >= 2 else { return nil }
        var verse: Int? = nil
        if m.range(at: 3).location != NSNotFound, let r3 = Range(m.range(at: 3), in: q) { verse = Int(q[r3]) }
        for i in 1...66 {
            for e in [false, true] {
                let bn = fold(BookNames.name(i, en: e)).replacingOccurrences(of: " ", with: "").replacingOccurrences(of: ".", with: "")
                if bn == name || (name.count >= 3 && bn.hasPrefix(name)) { return (i, chapter, verse) }
            }
        }
        return nil
    }
}

struct SearchHit: Identifiable {
    let book: Int
    let chapter: Int
    let verse: Int
    let text: String
    var id: String { "\(book)-\(chapter)-\(verse)" }
}

// MARK: - Vorlesen

final class Speaker: NSObject, ObservableObject, AVSpeechSynthesizerDelegate, AVAudioPlayerDelegate {
    static let shared = Speaker()
    private let synth = AVSpeechSynthesizer()
    private var player: AVAudioPlayer?
    private var queue: [String] = []
    private var en = false
    private var token = UUID()
    @Published var speaking = false
    @Published var paused = false
    @Published var loading = false
    @Published var lastError: String?

    override init() {
        super.init()
        synth.delegate = self
    }

    /// Liest mit der gewählten ElevenLabs-Stimme vor (US-Englisch / Deutsch);
    /// ohne Schlüssel oder bei Fehler mit der iPhone-Stimme.
    func speak(_ text: String, en: Bool) {
        stop()
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)
        try? AVAudioSession.sharedInstance().setActive(true)
        self.en = en
        speaking = true
        paused = false
        let clean = Eleven.clean(text)
        guard Eleven.key != nil else { system(clean); return }
        queue = Eleven.chunks(clean)
        token = UUID()
        playNext(token)
    }

    private func system(_ text: String) {
        let u = AVSpeechUtterance(string: text)
        u.voice = AVSpeechSynthesisVoice(language: en ? "en-US" : "de-DE")
        u.rate = 0.46
        synth.speak(u)
    }

    private func playNext(_ tok: UUID) {
        guard tok == token else { return }
        guard !queue.isEmpty, let key = Eleven.key else { speaking = false; loading = false; return }
        let part = queue.removeFirst()
        let voice = Eleven.voice(en: en)
        let lang = en
        loading = true
        Task {
            var data: Data?
            var err: String?
            do { data = try await Eleven.tts(part, voice: voice, key: key, en: lang) } catch { err = error.localizedDescription }
            await MainActor.run {
                self.lastError = err
                guard tok == self.token else { return }
                self.loading = false
                if let data, let p = try? AVAudioPlayer(data: data) {
                    self.player = p
                    let d = UserDefaults.standard
                    p.volume = Float(d.object(forKey: "voice.vol") as? Double ?? 1)
                    if AzureSpeech.key == nil { p.enableRate = true; p.rate = Float(d.object(forKey: "voice.rate") as? Double ?? 1) }
                    p.delegate = self
                    p.play()
                } else {
                    // Fallback: Rest mit der iPhone-Stimme
                    self.system(([part] + self.queue).joined(separator: " "))
                    self.queue = []
                }
            }
        }
    }

    func toggle() {
        if let p = player {
            if p.isPlaying { p.pause(); paused = true } else { p.play(); paused = false }
            return
        }
        if synth.isPaused { synth.continueSpeaking(); paused = false }
        else if synth.isSpeaking { synth.pauseSpeaking(at: .word); paused = true }
    }

    func stop() {
        token = UUID()
        queue = []
        player?.stop(); player = nil
        synth.stopSpeaking(at: .immediate)
        speaking = false
        paused = false
        loading = false
    }

    func audioPlayerDidFinishPlaying(_ p: AVAudioPlayer, successfully flag: Bool) {
        DispatchQueue.main.async {
            self.player = nil
            if self.queue.isEmpty { self.speaking = false; self.paused = false } else { self.playNext(self.token) }
        }
    }

    func speechSynthesizer(_ s: AVSpeechSynthesizer, didFinish u: AVSpeechUtterance) {
        DispatchQueue.main.async { if self.player == nil { self.speaking = false; self.paused = false } }
    }
}

// MARK: - Tägliche Erinnerung

enum Reminder {
    static func schedule(hour: Int, minute: Int, en: Bool) {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
            guard granted else { return }
            center.removeAllPendingNotificationRequests()
            let cal = Calendar.current
            for offset in 0..<30 {
                guard let day = cal.date(byAdding: .day, value: offset, to: Date()) else { continue }
                var comps = cal.dateComponents([.year, .month, .day], from: day)
                comps.hour = hour
                comps.minute = minute
                guard let fire = cal.date(from: comps), fire > Date() else { continue }
                let verse = VerseStore.verse(for: fire)
                let content = UNMutableNotificationContent()
                content.title = en ? "Verse of the day" : "Vers des Tages"
                content.body = "\(verse.kern(en)) – \(verse.reference(en))"
                content.sound = .default
                let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
                center.add(UNNotificationRequest(identifier: "vers-\(offset)", content: content, trigger: trigger))
            }
        }
    }

    static func cancel() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
