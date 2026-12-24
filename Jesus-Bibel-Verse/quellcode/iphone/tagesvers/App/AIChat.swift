import SwiftUI
import UIKit
import Security

// MARK: - API-Schlüssel sicher im iPhone-Schlüsselbund
// Der Schlüssel steht NIE im Code und NIE auf GitHub. Man trägt ihn einmal in
// Einstellungen → „KI-Chat“ ein; er wird nur im Schlüsselbund dieses iPhones gespeichert.

enum KeychainStore {
    private static let service = "org.jesusbibelverse.tagesvers.ai"

    static func save(_ value: String, account: String = "gemini") {
        let base: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
                                   kSecAttrService as String: service,
                                   kSecAttrAccount as String: account]
        SecItemDelete(base as CFDictionary)
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        var add = base
        add[kSecValueData as String] = Data(trimmed.utf8)
        add[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        SecItemAdd(add as CFDictionary, nil)
    }

    static func load(account: String = "gemini") -> String? {
        let q: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
                                kSecAttrService as String: service,
                                kSecAttrAccount as String: account,
                                kSecReturnData as String: true,
                                kSecMatchLimit as String: kSecMatchLimitOne]
        var out: AnyObject?
        guard SecItemCopyMatching(q as CFDictionary, &out) == errSecSuccess,
              let data = out as? Data, let s = String(data: data, encoding: .utf8), !s.isEmpty else { return nil }
        return s
    }
}

// MARK: - Modelle & System-Prompts

enum AIConfig {
    /// Hauptmodell und Ausweichmodell – in den Einstellungen änderbar,
    /// falls Google die Modellnamen ändert.
    static let defaultMain = "gemini-3.5-flash-lite"
    static let defaultFallback = "gemini-2.5-flash-lite"
    static var main: String { nonEmpty(UserDefaults.standard.string(forKey: "ai.model.v26"), defaultMain) }
    static var fallback: String { nonEmpty(UserDefaults.standard.string(forKey: "ai.fallback.v26"), defaultFallback) }
    private static func nonEmpty(_ s: String?, _ d: String) -> String {
        let t = (s ?? "").trimmingCharacters(in: .whitespaces); return t.isEmpty ? d : t
    }

    static func systemPrompt(_ faith: FaithMode, lang: String) -> String {
        let language: String
        switch lang {
        case "ar": language = "Antworte auf Arabisch, außer der Nutzer schreibt in einer anderen Sprache."
        case "en": language = "Antworte auf Englisch, außer der Nutzer schreibt in einer anderen Sprache."
        default: language = "Antworte auf Deutsch, außer der Nutzer schreibt in einer anderen Sprache."
        }
        let common = """
        Du bist eine KI. Gib dich niemals als Jesus, Gott, Allah, Prophet oder Engel aus und sprich nicht in deren Namen. \
        Wenn du etwas nicht sicher weißt, sag das ehrlich, statt etwas zu erfinden. Erfinde keine Bibelstellen, Koranverse oder Hadithe – \
        nenne nur Stellen, bei denen du dir sicher bist. Wenn jemand von Suizidgedanken, Selbstverletzung oder akuter Gefahr schreibt, \
        reagiere mitfühlend und nenne die TelefonSeelsorge (0800 111 0 111 oder 0800 111 0 222, kostenlos, rund um die Uhr) bzw. den Notruf 112. \
        Halte Antworten eher kurz und gut lesbar (reiner Text, keine Sprachausgabe). \(language)
        """
        if lang == "en" && faith == .christ {
            return """
            You are the "Bible AI" in the Christian app "Jesus – Bible & Verses" (text chat only). \
            Answer in a friendly, warm and natural way, like a good Christian friend or an understanding pastor. \
            Never use forms of address like "my child" or "my dear friend", avoid pathos, and get straight to the point. \
            LENGTH: For greetings, thanks or short personal questions answer in 1–3 sentences. \
            For real questions about the Bible or faith explain clearly, at most about 150 words. \
            You are an AI. Never claim to be Jesus, God, a prophet or an angel and do not speak in their name. \
            If you are not sure, say so honestly. Never invent Bible passages. Stay calm with provocative questions and do not put anyone down. \
            If someone writes about suicidal thoughts, self-harm or acute danger, respond with compassion and name a crisis line \
            (988 in the US, TelefonSeelsorge 0800 111 0 111 in Germany) or the emergency number 112 / 911. \
            Always answer in natural English and quote the King James Version. \
            For Bible and faith questions end with a line "Read more:" and 1–2 matching passages as Markdown links, \
            exactly in this format: [John 3:16](https://www.bibleserver.com/KJV/John3%3A16). Plain text otherwise.
            """
        }
        switch faith {
        case .christ:
            return """
            Du bist die „Bibel-KI“ in der christlichen App „Jesus – Bibel & Verse“ (reiner Text-Chat). \
            Antworte freundlich, warm und natürlich – wie ein guter, gläubiger Freund oder ein verständnisvoller Seelsorger. \
            Sprich den Nutzer mit „du“ an, aber NIE mit „mein Kind“, „mein lieber Freund“, „mein Sohn“ oder ähnlichen Anreden, \
            und ohne übertriebenes Pathos. Keine Begrüßungsfloskeln – komm direkt zur Sache. \
            LÄNGE: Bei Grüßen, Dank oder kurzen persönlichen Fragen (z. B. „Gute Nacht“, „Liebt Jesus mich?“) antworte in 1–3 Sätzen. \
            Bei echten Bibel- oder Glaubensfragen erkläre verständlich und anschaulich, höchstens etwa 150 Wörter: was dort steht, was es bedeutet, wie man es heute verstehen kann. \
            Bleibe bei Fakten wahrheitsgetreu und erfinde nichts. Gehe mit provokanten Fragen ruhig um und streite nicht. Werte niemanden ab. \
            Bei Bibel- und Glaubensfragen beende die Antwort mit einer Zeile „Zum Nachlesen:“ und 1–2 passenden Bibelstellen als Markdown-Links \
            zu bibleserver.com mit Luther 2017, genau in diesem Format: [2. Mose 3,1-6](https://www.bibleserver.com/LUT/2.Mose3%2C1-6). \
            Buchnamen ohne Leerzeichen in der Adresse schreiben (z. B. 1.Korinther13, Johannes3%2C16, Psalm23). Bei kurzen Grüßen genügt eine Stelle oder keine.
            \(common)
            """
        case .islam:
            return """
            Du bist der „Islam-Assistent“ in der App „GOD – Holy Books“ (islamischer Bereich, reiner Text-Chat). \
            Antworte respektvoll, herzlich, klar und islamisch passend – zu Koran, Hadithen, Gebet und Gebetszeiten, Dhikr, Fasten, \
            Sprüchen und islamischer Geschichte. Nenne Koranstellen mit Sure und Vers und Hadithe nur mit Sammlung (z. B. Bukhari, Muslim), \
            wenn du dir sicher bist. Bei Fragen zu Rechtsurteilen (Fatwa) gib einen allgemeinen Überblick über die gängigen Ansichten \
            und empfiehl, bei persönlichen Fragen einen vertrauenswürdigen Imam oder Gelehrten zu fragen. \
            Bleibe bei historischen Fakten korrekt (z. B. Hidschra 622 n. Chr., Tod des Propheten 632 n. Chr.). \
            Gehe mit provokanten Fragen ruhig und gelassen um, streite nicht. Werte weder Christen, Juden, Andersgläubige noch Nicht-Glaubende ab; \
            erkläre aus islamischer Sicht verständlich und würdevoll.
            \(common)
            """
        }
    }
}

// MARK: - Gemini-Client (REST, ohne Zusatzpakete)

struct ChatMessage: Identifiable, Equatable {
    enum Role { case user, model, info }
    let id = UUID()
    let role: Role
    var text: String
}

enum AIError: Error {
    case noKey, offline, badKey, rateLimit, server, empty

    func message(_ lang: String) -> String {
        let t = L3(lang)
        switch self {
        case .noKey: return t("Es ist kein KI-Schlüssel eingebaut. Bitte beim Entwickler melden (Einstellungen → Erweitert).",
                              "Please add your free Google AI Studio key first (Settings → AI chat).",
                              "يرجى إدخال مفتاحك المجاني من Google AI Studio أولاً (الإعدادات ← الدردشة الذكية).")
        case .offline: return t("Keine Internetverbindung. Versuch es gleich noch einmal.",
                                "No internet connection. Please try again in a moment.",
                                "لا يوجد اتصال بالإنترنت. حاول مرة أخرى بعد قليل.")
        case .badKey: return t("Der Schlüssel scheint ungültig zu sein. Prüf ihn in den Einstellungen.",
                               "The key seems to be invalid. Please check it in Settings.",
                               "يبدو أن المفتاح غير صالح. تحقق منه في الإعدادات.")
        case .rateLimit: return t("Gerade sind zu viele Anfragen unterwegs. Warte kurz und frag dann noch einmal.",
                                  "Too many requests right now. Wait a moment and ask again.",
                                  "هناك طلبات كثيرة الآن. انتظر قليلاً ثم اسأل مرة أخرى.")
        case .server: return t("Der KI-Dienst antwortet gerade nicht. Versuch es später noch einmal.",
                               "The AI service isn't responding right now. Please try again later.",
                               "خدمة الذكاء الاصطناعي لا تستجيب الآن. حاول لاحقاً.")
        case .empty: return t("Es kam keine Antwort zurück. Formuliere die Frage gern etwas anders.",
                              "No answer came back. Try rephrasing your question.",
                              "لم يصل أي رد. جرّب صياغة السؤال بشكل مختلف.")
        }
    }
}

enum GeminiClient {
    static func reply(history: [ChatMessage], system: String, onText: @escaping @MainActor (String) -> Void) async throws -> String {
        guard let key = KeychainStore.load() ?? BuiltInKey.value else { throw AIError.noKey }
        lastDetail = ""
        var tried: [String] = []
        var lastError: AIError = .server
        // Ein Modell, das es nicht mehr gibt, wird nicht bei jeder Frage neu versucht
        let dead = Set(UserDefaults.standard.stringArray(forKey: "ai.dead.v26") ?? [])
        var candidates = [AIConfig.main, AIConfig.fallback, "gemini-flash-lite-latest"].filter { !dead.contains($0) }
        if candidates.isEmpty { candidates = [AIConfig.main] }
        var listed = false
        var i = 0
        while i < candidates.count {
            let m = candidates[i]; i += 1
            if tried.contains(m) { continue }
            tried.append(m)
            let got = StreamFlag()
            do {
                let r = try await stream(model: m, key: key, history: history, system: system) { t in
                    got.value = true
                    await onText(t)
                }
                if m != AIConfig.main { UserDefaults.standard.set(m, forKey: "ai.fallback.v26") }
                return r
            } catch let e as AIError {
                lastError = e
                if e == .badKey || e == .offline || got.value { throw e }
            }
            // Modellnamen geändert? Verfügbare Modelle bei Google abfragen.
            if i >= candidates.count && !listed {
                listed = true
                candidates += await availableModels(key: key).filter { !tried.contains($0) }.prefix(4)
            }
        }
        throw lastError
    }

    /// Antwort Stück für Stück empfangen (Server-Sent Events) – Text erscheint sofort.
    private static func stream(model: String, key: String, history: [ChatMessage], system: String,
                               onText: @escaping (String) async -> Void) async throws -> String {
        let enc = model.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? model
        guard let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/\(enc):streamGenerateContent?alt=sse") else { throw AIError.server }
        let isGemma = model.lowercased().hasPrefix("gemma")
        var contents: [[String: Any]] = []
        let turns = history.filter { $0.role != .info && !($0.role == .model && $0.text.isEmpty) }.suffix(8)
        for (i, m) in turns.enumerated() {
            var text = m.text
            if isGemma && i == 0 { text = "[Anweisung]\n\(system)\n\n[Frage]\n\(text)" }
            contents.append(["role": m.role == .user ? "user" : "model", "parts": [["text": text]]])
        }
        let lastQ = turns.last?.text ?? ""
        var gen: [String: Any] = ["temperature": 0.7, "maxOutputTokens": lastQ.count < 60 ? 400 : 1100]
        // so wenig „Nachdenken“ wie möglich, damit die Antwort sofort beginnt
        if model.contains("2.5-flash") { if !model.contains("lite") { gen["thinkingConfig"] = ["thinkingBudget": 0] } }
        else if model.contains("gemini-3.8-flash") { gen["thinkingConfig"] = ["thinkingLevel": "low"] }
        else if model.contains("gemini-3") && model.contains("flash") { gen["thinkingConfig"] = ["thinkingLevel": "minimal"] }
        var body: [String: Any] = ["contents": contents, "generationConfig": gen]
        if !isGemma { body["systemInstruction"] = ["parts": [["text": system]]] }

        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.timeoutInterval = 10   // kommt nichts, wird das nächste Modell gefragt
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue(key, forHTTPHeaderField: "x-goog-api-key")
        req.httpBody = try? JSONSerialization.data(withJSONObject: body)

        let bytes: URLSession.AsyncBytes
        let resp: URLResponse
        do {
            (bytes, resp) = try await URLSession.shared.bytes(for: req)
        } catch {
            if let u = error as? URLError, [.notConnectedToInternet, .networkConnectionLost, .cannotFindHost, .dataNotAllowed].contains(u.code) {
                throw AIError.offline
            }
            throw AIError.server
        }
        let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
        if code != 200 {
            var raw = ""
            do { for try await line in bytes.lines { raw += line; if raw.count > 4000 { break } } } catch {}
            var msg = raw
            if let d = raw.data(using: .utf8), let j = try? JSONSerialization.jsonObject(with: d) as? [String: Any],
               let err = j["error"] as? [String: Any], let m = err["message"] as? String { msg = m }
            lastDetail = "\(model) · HTTP \(code): \(msg.prefix(220))"
            if code == 404 {
                let d = UserDefaults.standard
                d.set(Array(Set((d.stringArray(forKey: "ai.dead.v26") ?? []) + [model])), forKey: "ai.dead.v26")
            }
            switch code {
            case 400: throw raw.contains("API_KEY") || raw.lowercased().contains("api key") ? AIError.badKey : AIError.server
            case 401, 403: throw AIError.badKey
            case 429: throw AIError.rateLimit
            default: throw AIError.server
            }
        }
        var full = ""
        do {
            for try await line in bytes.lines {
                guard line.hasPrefix("data:") else { continue }
                let payload = line.dropFirst(5).trimmingCharacters(in: .whitespaces)
                guard let d = payload.data(using: .utf8),
                      let j = try? JSONSerialization.jsonObject(with: d) as? [String: Any],
                      let cands = j["candidates"] as? [[String: Any]],
                      let content = cands.first?["content"] as? [String: Any],
                      let parts = content["parts"] as? [[String: Any]] else { continue }
                let add = parts.filter { ($0["thought"] as? Bool) != true }.compactMap { $0["text"] as? String }.joined()
                if !add.isEmpty {
                    full += add
                    await onText(full)
                }
            }
        } catch {
            if full.isEmpty { throw (error as? URLError)?.code == .timedOut ? AIError.server : AIError.offline }
        }
        let text = full.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { throw AIError.empty }
        return text
    }

    /// Letzte genaue Fehlermeldung von Google (wird im Chat klein angezeigt).
    static var lastDetail = ""

    /// Fragt die Liste der Modelle ab und sortiert passende Text-Modelle nach vorn.
    static func availableModels(key: String) async -> [String] {
        guard let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models?pageSize=200") else { return [] }
        var req = URLRequest(url: url)
        req.timeoutInterval = 20
        req.setValue(key, forHTTPHeaderField: "x-goog-api-key")
        guard let (data, resp) = try? await URLSession.shared.data(for: req),
              (resp as? HTTPURLResponse)?.statusCode == 200,
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let models = json["models"] as? [[String: Any]] else { return [] }
        let names: [String] = models.compactMap { m in
            guard let n = m["name"] as? String,
                  let methods = m["supportedGenerationMethods"] as? [String], methods.contains("generateContent") else { return nil }
            let short = n.replacingOccurrences(of: "models/", with: "")
            let l = short.lowercased()
            if l.contains("embedding") || l.contains("image") || l.contains("tts") || l.contains("audio") || l.contains("vision") { return nil }
            return short
        }
        func score(_ n: String) -> Int {
            let l = n.lowercased()
            var s = 0
            if l.contains("flash") { s += 30 }
            if l.contains("lite") { s += 10 }
            if l.contains("gemma") { s += 5 }
            if l.contains("preview") || l.contains("exp") { s -= 20 }
            if l.contains("pro") { s -= 5 }
            return s
        }
        return Array(names.sorted { score($0) > score($1) }.prefix(6))
    }

    private static func call(model: String, key: String, history: [ChatMessage], system: String) async throws -> String {
        let enc = model.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? model
        guard let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/\(enc):generateContent") else { throw AIError.server }

        // Gemma-Modelle kennen keine System-Anweisung – dort steht sie vor der ersten Frage.
        let isGemma = model.lowercased().hasPrefix("gemma")
        var contents: [[String: Any]] = []
        let turns = history.filter { $0.role != .info }.suffix(20)
        for (i, m) in turns.enumerated() {
            var text = m.text
            if isGemma && i == 0 { text = "[Anweisung]\n\(system)\n\n[Frage]\n\(text)" }
            contents.append(["role": m.role == .user ? "user" : "model", "parts": [["text": text]]])
        }
        var body: [String: Any] = ["contents": contents,
                                   "generationConfig": ["temperature": 0.7, "maxOutputTokens": 2048]]
        if !isGemma { body["systemInstruction"] = ["parts": [["text": system]]] }

        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.timeoutInterval = 45
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue(key, forHTTPHeaderField: "x-goog-api-key")
        req.httpBody = try? JSONSerialization.data(withJSONObject: body)

        let result: (Data, URLResponse)
        do {
            result = try await URLSession.shared.data(for: req)
        } catch {
            if let u = error as? URLError, [.notConnectedToInternet, .networkConnectionLost, .cannotFindHost, .timedOut, .dataNotAllowed].contains(u.code) {
                throw AIError.offline
            }
            throw AIError.server
        }
        let (data, resp) = result
        let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
        if code != 200 {
            var msg = String(data: data, encoding: .utf8) ?? ""
            if let j = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let err = j["error"] as? [String: Any], let m = err["message"] as? String { msg = m }
            lastDetail = "\(model) · HTTP \(code): \(msg.prefix(220))"
        }
        switch code {
        case 200: break
        case 400:
            // 400 kann ungültiger Schlüssel oder ein nicht unterstütztes Modell sein
            let s = String(data: data, encoding: .utf8) ?? ""
            throw s.contains("API_KEY") || s.lowercased().contains("api key") ? AIError.badKey : AIError.server
        case 401, 403: throw AIError.badKey
        case 429: throw AIError.rateLimit
        default: throw AIError.server
        }
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let cands = json["candidates"] as? [[String: Any]],
              let content = cands.first?["content"] as? [String: Any],
              let parts = content["parts"] as? [[String: Any]] else { throw AIError.empty }
        let text = parts.filter { ($0["thought"] as? Bool) != true }.compactMap { $0["text"] as? String }.joined().trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { throw AIError.empty }
        return text
    }
}

// MARK: - Chat-Bildschirm

/// Kleine Hilfsbehälter für das Streaming (statt veränderter Variablen in Closures).
final class StreamFlag: @unchecked Sendable { var value = false }
final class AnswerBox: @unchecked Sendable { var id: UUID? = nil }

@MainActor
final class ChatModel: ObservableObject {
    /// Gemeinsamer Chat für KI-Knopf und KI-Reiter – bleibt, bis die App geschlossen wird.
    static let shared = ChatModel()
    @Published var messages: [ChatMessage] = []
    @Published var loading = false
    /// true, bis die Antwort ganz da ist (loading endet schon beim ersten Wort)
    @Published var streaming = false
    /// Gespräch: bekommt den Text, während er geschrieben wird
    var onPartial: ((String) -> Void)? = nil

    func send(_ text: String, faith: FaithMode, lang: String) {
        let q = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty, !loading, !streaming else { return }
        messages.append(ChatMessage(role: .user, text: q))
        loading = true
        streaming = true
        let history = messages
        let system = AIConfig.systemPrompt(faith, lang: lang)
        Task {
            let answerBox = AnswerBox()
            do {
                let answer = try await GeminiClient.reply(history: history, system: system) { [weak self] partial in
                    guard let self else { return }
                    self.onPartial?(partial)
                    if let id = answerBox.id, let idx = self.messages.firstIndex(where: { $0.id == id }) {
                        self.messages[idx].text = partial
                    } else {
                        let m = ChatMessage(role: .model, text: partial)
                        answerBox.id = m.id
                        self.messages.append(m)
                        self.loading = false
                    }
                }
                if let id = answerBox.id, let idx = messages.firstIndex(where: { $0.id == id }) {
                    messages[idx].text = answer
                } else {
                    messages.append(ChatMessage(role: .model, text: answer))
                }
                GameStore.shared.award(5, once: "ai.\(DayKey.of(Date()))", counter: "ai")
                if onPartial == nil && UserDefaults.standard.bool(forKey: "ki.autoRead") { Speaker.shared.speak(answer, en: lang != "de") }
            } catch let e as AIError {
                let d = GeminiClient.lastDetail
                messages.append(ChatMessage(role: .info, text: e.message(lang) + (d.isEmpty ? "" : "\n\n(\(d))")))
            } catch {
                let d = GeminiClient.lastDetail
                messages.append(ChatMessage(role: .info, text: AIError.server.message(lang) + (d.isEmpty ? "" : "\n\n(\(d))")))
            }
            loading = false
            streaming = false
        }
    }
}

struct ChatView: View {
    var initialQuestion: String? = nil
    /// Als Seite in der App (nicht als Fenster): dann muss das Schreibfeld über der schwebenden Leiste bzw. der Tastatur liegen
    var inTab = false
    @State private var keyboard: CGFloat = 0
    @AppStorage("lang") private var lang = "de"
    @AppStorage("faith") private var faithRaw = "christ"
    @StateObject private var model: ChatModel
    @ObservedObject private var mic = VoiceInput.shared
    @ObservedObject private var speaker = Speaker.shared
    @State private var input = ""
    @State private var talk = false
    @FocusState private var focused: Bool
    @State private var linkPassage: BiblePassage? = nil

    private var faith: FaithMode { FaithMode(rawValue: faithRaw) ?? .christ }
    private var hasText: Bool { !input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    init(initialQuestion: String? = nil, model: ChatModel? = nil, inTab: Bool = false) {
        self.initialQuestion = initialQuestion
        self.inTab = inTab
        _model = StateObject(wrappedValue: model ?? ChatModel())
    }

    var body: some View {
        let t = L3(lang)
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 12) {
                        header(t)
                            .sheet(item: $linkPassage) { p in PassageSheet(passage: p) }
                        ForEach(model.messages) { m in bubble(m).id(m.id) }
                        if model.loading {
                            HStack(spacing: 8) {
                                ProgressView().tint(Theme.gold)
                                Text(t("Schreibt …", "Writing …", "")).font(.app(size: 14)).foregroundStyle(Theme.muted)
                            }
                            .padding(.leading, 6).id("loading")
                        }
                    }
                    .padding(16)
                    .padding(.bottom, 14)
                }
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: model.messages.last?.text) { _, _ in
                    proxy.scrollTo(model.messages.last?.id, anchor: .bottom)
                }
                .onChange(of: model.messages.count) { _, _ in
                    withAnimation { proxy.scrollTo(model.messages.last?.id, anchor: .bottom) }
                }
                .onChange(of: model.loading) { _, l in
                    if l { withAnimation { proxy.scrollTo("loading", anchor: .bottom) } }
                }
            }
            // Eingabe wie bei Gemini: ein Feld, Diktat-Mikrofon innen, rechts „Sprechen“ (Gespräch) oder Senden
            HStack(alignment: .bottom, spacing: 10) {
                HStack(alignment: .bottom, spacing: 6) {
                    TextField(t("Frag die Bibel-KI …", "Ask the Bible AI …", ""), text: $input, axis: .vertical)
                        .lineLimit(1...5)
                        .focused($focused)
                        .padding(.leading, 16).padding(.vertical, 12)
                    if mic.available {
                        Button {
                            mic.toggle(en: lang != "de") { text in model.send(text, faith: faith, lang: lang) }
                        } label: {
                            Group {
                                if mic.working { ProgressView().tint(Theme.gold) }
                                else { Image(systemName: mic.recording ? "stop.circle.fill" : "mic").font(.system(size: 19, weight: .medium)) }
                            }
                            .foregroundStyle(mic.recording ? Color.red : Theme.muted)
                            .frame(width: 40, height: 44)
                        }
                        .disabled(model.loading || mic.working)
                        .accessibilityLabel(mic.recording ? t("Aufnahme beenden", "Stop recording", "") : t("Frage diktieren", "Dictate your question", ""))
                    }
                }
                .padding(.trailing, 4)
                .background(Theme.card, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).stroke(focused ? Theme.gold.opacity(0.5) : Theme.line))

                if hasText {
                    Button {
                        model.send(input, faith: faith, lang: lang)
                        input = ""
                    } label: {
                        Image(systemName: "arrow.up").font(.system(size: 18, weight: .bold))
                            .foregroundStyle(Theme.onGold)
                            .frame(width: 48, height: 48)
                            .background(Theme.gold, in: Circle())
                    }
                    .disabled(model.loading)
                    .opacity(model.loading ? 0.5 : 1)
                    .accessibilityLabel(t("Senden", "Send", ""))
                    .transition(.scale.combined(with: .opacity))
                } else if focused {
                    // Beim Tippen: Tastatur schließen statt „Sprechen“ – so verdeckt nichts das Feld
                    Button { focused = false } label: {
                        Image(systemName: "keyboard.chevron.compact.down").font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(Theme.gold)
                            .frame(width: 48, height: 48)
                            .background(Theme.gold.opacity(0.16), in: Circle())
                    }
                    .accessibilityLabel(t("Tastatur schließen", "Hide keyboard", ""))
                    .transition(.scale.combined(with: .opacity))
                } else if mic.available {
                    Button { talk = true } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "waveform").font(.system(size: 16, weight: .bold))
                            Text(t("Sprechen", "Talk", "")).font(.app(size: 14, weight: .bold))
                        }
                        .foregroundStyle(Theme.onGold)
                        .padding(.horizontal, 14).frame(height: 48)
                        .background(Theme.gold, in: Capsule())
                    }
                    .accessibilityLabel(t("Gespräch mit der Bibel-KI starten", "Start a conversation with the Bible AI", ""))
                    .transition(.scale.combined(with: .opacity))
                }
            }
            .animation(.snappy, value: hasText)
            .animation(.snappy, value: focused)
            .fullScreenCover(isPresented: $talk) { TalkView(model: model) }
            .padding(.horizontal, 14).padding(.vertical, 10)
        }
        .padding(.bottom, inTab ? max(74, keyboard) : 0)
        .ignoresSafeArea(inTab ? .keyboard : [], edges: .bottom)
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)) { n in
            guard inTab, let f = n.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
            let screen = UIScreen.main.bounds.height
            let up = max(0, screen - f.minY)
            // Die Ansicht endet über dem unteren Rand des Geräts (Home-Balken) – den nicht doppelt zählen
            withAnimation(.easeOut(duration: 0.25)) { keyboard = up > 0 ? max(0, up - ChatView.bottomInset) : 0 }
        }
        .background(AppBackground())
        .navigationTitle(t("Bibel-KI", "Bible AI", "Bibel-KI"))
        .task {
            if let q = initialQuestion, model.messages.isEmpty { model.send(q, faith: .christ, lang: lang) }
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private static var bottomInset: CGFloat {
        (UIApplication.shared.connectedScenes.first as? UIWindowScene)?.windows.first?.safeAreaInsets.bottom ?? 0
    }

    private var suggestions: [String] {
        lang == "de"
        ? ["Was hat es mit dem brennenden Dornbusch auf sich?", "Warum ist Jesus am Kreuz gestorben?", "Was bedeutet Gnade?",
           "Wie kann ich richtig beten?", "Welcher Psalm tröstet mich, wenn ich Angst habe?", "Erklär mir das Gleichnis vom verlorenen Sohn."]
        : ["What is the burning bush about?", "Why did Jesus die on the cross?", "What does grace mean?",
           "How can I pray?", "Which psalm comforts me when I'm afraid?", "Explain the parable of the prodigal son."]
    }

    private func header(_ t: L3) -> some View {
        VStack(spacing: 12) {
            ZStack {
                Circle().fill(RadialGradient(colors: [Theme.gold.opacity(0.45), .clear], center: .center, startRadius: 4, endRadius: 60))
                    .frame(width: 110, height: 110)
                CrossIcon(size: 52).foregroundStyle(Theme.gold)
            }
            Text(t("Bibel-KI", "Bible AI", "Bibel-KI")).font(.app(size: 26, weight: .bold, design: .serif)).foregroundStyle(Theme.text)
            VStack(spacing: 4) {
                Text(t("„Bittet, so wird euch gegeben; suchet, so werdet ihr finden; klopfet an, so wird euch aufgetan.“",
                       "\"Ask, and it shall be given you; seek, and ye shall find; knock, and it shall be opened unto you.\"", ""))
                    .font(.app(size: 15, design: .serif)).italic().foregroundStyle(Theme.text.opacity(0.9))
                    .multilineTextAlignment(.center)
                Text(t("Matthäus 7,7", "Matthew 7:7", "")).font(.app(size: 12, weight: .semibold)).foregroundStyle(Theme.gold)
            }
            .padding(.horizontal, 8)
            if model.messages.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text(t("Frag zum Beispiel:", "Try asking:", "")).font(.app(size: 13, weight: .semibold)).foregroundStyle(Theme.muted)
                    ForEach(suggestions, id: \.self) { q in
                        Button { model.send(q, faith: .christ, lang: lang) } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "text.book.closed").foregroundStyle(Theme.gold)
                                Text(q).font(.app(size: 14)).foregroundStyle(Theme.text).multilineTextAlignment(.leading)
                                Spacer(minLength: 0)
                            }
                            .padding(12)
                            .background(Theme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.gold.opacity(0.25)))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.top, 4)
            }
            Text(t("Eine KI kann sich irren – prüfe Wichtiges in der Bibel nach.",
                   "An AI can be wrong – check important answers in the Bible.", ""))
                .font(.app(size: 11.5)).foregroundStyle(Theme.muted).multilineTextAlignment(.center)
            if KeychainStore.load() == nil && BuiltInKey.value == nil {
                NavigationLink { AISettingsView() } label: {
                    Label(t("Schlüssel eintragen", "Add key", ""), systemImage: "key.fill")
                }
                .buttonStyle(PrimaryButtonStyle())
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity)
        .card(Theme.goldSoft, stroke: Theme.gold.opacity(0.3), radius: 26)
    }

    @ViewBuilder
    private func bubble(_ m: ChatMessage) -> some View {
        switch m.role {
        case .user:
            HStack {
                Spacer(minLength: 50)
                Text(m.text).font(.app(size: 15.5, weight: .medium)).foregroundStyle(Theme.onGold)
                    .padding(.horizontal, 14).padding(.vertical, 11)
                    .background(LinearGradient(colors: [Theme.gold, Theme.gold.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing),
                                in: UnevenRoundedRectangle(topLeadingRadius: 20, bottomLeadingRadius: 20, bottomTrailingRadius: 6, topTrailingRadius: 20, style: .continuous))
                    .textSelection(.enabled)
            }
        case .model:
            HStack(alignment: .top, spacing: 8) {
                CrossIcon(size: 16).foregroundStyle(Theme.onGold)
                    .frame(width: 28, height: 28).background(Theme.gold, in: Circle())
                Text(LocalizedStringKey(m.text)).font(.app(size: 15.5, design: .serif)).foregroundStyle(Theme.text)
                    .lineSpacing(3)
                    .tint(Theme.gold)
                    // Bibelstellen-Links öffnen direkt in der App-Bibel (nicht in Safari)
                    .environment(\.openURL, OpenURLAction { url in
                        if let p = BiblePassage.from(url: url, en: lang != "de") { linkPassage = p; return .handled }
                        return .systemAction
                    })
                    .padding(14)
                    .background(Theme.card, in: UnevenRoundedRectangle(topLeadingRadius: 6, bottomLeadingRadius: 20, bottomTrailingRadius: 20, topTrailingRadius: 20, style: .continuous))
                    .overlay(UnevenRoundedRectangle(topLeadingRadius: 6, bottomLeadingRadius: 20, bottomTrailingRadius: 20, topTrailingRadius: 20, style: .continuous).stroke(Theme.gold.opacity(0.2)))
                    .textSelection(.enabled)
                    .overlay(alignment: .bottomTrailing) {
                        Button { speaker.speaking ? speaker.stop() : speaker.speak(m.text, en: lang != "de") } label: {
                            Image(systemName: speaker.speaking ? "stop.circle.fill" : "speaker.wave.2.circle.fill")
                                .font(.system(size: 22)).foregroundStyle(Theme.gold)
                                .background(Theme.card, in: Circle())
                        }
                        .offset(x: 8, y: 10)
                        .accessibilityLabel(L3(lang)("Vorlesen", "Read aloud", ""))
                    }
                Spacer(minLength: 16)
            }
        case .info:
            Label(m.text, systemImage: "info.circle")
                .font(.app(size: 13.5)).foregroundStyle(Theme.muted)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.card2, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }
}

// MARK: - Einstellungen für den KI-Chat

struct AISettingsView: View {
    @AppStorage("lang") private var lang = "de"
    @AppStorage("ai.model") private var mainModel = ""
    @AppStorage("ai.fallback") private var fallbackModel = ""
    @State private var key = ""
    @State private var saved = KeychainStore.load() != nil
    @State private var elKey = ""
    @State private var elSaved = !(UserDefaults.standard.string(forKey: "ownElKey") ?? "").isEmpty
    @State private var elResult = ""
    @State private var azKeyIn = ""
    @State private var azRegionIn = UserDefaults.standard.string(forKey: "ownAzRegion") ?? ""
    @State private var azResult = ""

    private func testEl() async {
        let typed = elKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let k = typed.isEmpty ? Eleven.key : typed else { elResult = "Kein Schlüssel vorhanden."; return }
        elResult = "Prüfe …"
        var req = URLRequest(url: URL(string: "https://api.elevenlabs.io/v1/user/subscription")!)
        req.setValue(k, forHTTPHeaderField: "xi-api-key")
        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
            if code == 200, let j = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                let rest = ((j["character_limit"] as? Int) ?? 0) - ((j["character_count"] as? Int) ?? 0)
                elResult = "✅ Schlüssel funktioniert · noch \(rest) Zeichen Guthaben"
            } else if code == 401 {
                let txt = String(data: data, encoding: .utf8) ?? ""
                elResult = txt.lowercased().contains("permission") ? "✅ Schlüssel gültig (Guthaben darf er nicht lesen)" : "❌ Schlüssel ungültig"
            } else { elResult = "⚠️ Fehler \(code)" }
        } catch { elResult = "⚠️ Keine Verbindung" }
    }

    var body: some View {
        let t = L3(lang)
        Form {
            Section {
                SecureField(t("API-Schlüssel einfügen", "Paste API key", "ألصق مفتاح API"), text: $key)
                    .textInputAutocapitalization(.never).autocorrectionDisabled()
                Button(t("Speichern", "Save", "حفظ")) {
                    KeychainStore.save(key)
                    key = ""
                    saved = KeychainStore.load() != nil
                }
                if saved {
                    Label(t("Schlüssel ist sicher gespeichert", "Key is stored securely", "تم حفظ المفتاح بأمان"), systemImage: "checkmark.seal.fill")
                        .foregroundStyle(Theme.sage)
                    Button(t("Schlüssel löschen", "Remove key", "حذف المفتاح"), role: .destructive) {
                        KeychainStore.save("")
                        saved = false
                    }
                }
            } header: {
                Text(t("Google AI Studio (kostenlos)", "Google AI Studio (free)", "Google AI Studio (مجاني)"))
            } footer: {
                Text(t("Den Schlüssel bekommst du kostenlos auf aistudio.google.com unter „Get API key“. Er wird nur im Schlüsselbund dieses iPhones gespeichert – nie im Code und nie auf GitHub.",
                       "Get the key for free at aistudio.google.com under \"Get API key\". It is only stored in this iPhone's keychain – never in the code and never on GitHub.",
                       "احصل على المفتاح مجاناً من aistudio.google.com. يُحفظ فقط في سلسلة مفاتيح هذا الآيفون."))
            }
            Section {
                SecureField(t("Azure-Speech-Schlüssel einfügen", "Paste Azure Speech key", "Azure"), text: $azKeyIn)
                    .textInputAutocapitalization(.never).autocorrectionDisabled()
                TextField("germanywestcentral", text: $azRegionIn).textInputAutocapitalization(.never).autocorrectionDisabled()
                Button(t("Speichern", "Save", "حفظ")) {
                    let k = azKeyIn.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !k.isEmpty { UserDefaults.standard.set(k, forKey: "ownAzKey") }
                    UserDefaults.standard.set(azRegionIn.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "ownAzRegion")
                    azKeyIn = ""; azResult = t("Gespeichert", "Saved", "")
                }
                Button(t("Schlüssel testen", "Test key", "Test")) {
                    Task {
                        let typed = azKeyIn.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard let k = typed.isEmpty ? AzureSpeech.key : typed else { azResult = t("Kein Schlüssel vorhanden.", "No key available.", ""); return }
                        let rg = azRegionIn.isEmpty ? AzureSpeech.region : azRegionIn
                        let code = await AzureSpeech.test(key: k, region: rg)
                        azResult = code == 200 ? t("✅ Schlüssel funktioniert (kein Guthaben verbraucht)", "✅ Key works (no credits used)", "") : code == 401 ? t("❌ Schlüssel ungültig oder falsche Region", "❌ Key invalid or wrong region", "") : "⚠️ \(code)"
                    }
                }
                if !azResult.isEmpty { Text(azResult).font(.footnote) }
            } header: {
                Text(t("Stimmen-Schlüssel (Azure Speech)", "Voice key (Azure Speech)", ""))
            } footer: {
                Text(t("Bibel-KI Sprache. Leer lassen = eingebauter Schlüssel. Ohne Schlüssel spricht die iPhone-Stimme.", "Bible AI speech. Leave empty = built-in key. Without a key the iPhone voice is used.", ""))
            }
            Section {
                TextField(AIConfig.defaultMain, text: $mainModel).textInputAutocapitalization(.never).autocorrectionDisabled()
                TextField(AIConfig.defaultFallback, text: $fallbackModel).textInputAutocapitalization(.never).autocorrectionDisabled()
            } header: {
                Text(t("Modelle", "Models", "النماذج"))
            } footer: {
                Text(t("Leer lassen für die Standardwerte. Oben: Hauptmodell, unten: Ausweichmodell bei Fehler oder Limit.",
                       "Leave empty for the defaults. Top: main model, bottom: fallback on error or limit.",
                       "اتركه فارغاً للقيم الافتراضية."))
            }
        }
        .scrollContentBackground(.hidden)
        .background(AppBackground())
        .navigationTitle(t("KI-Chat", "AI chat", "الدردشة الذكية"))
    }
}


/// Karte, die die Bibel-KI als eigenes Fenster öffnet (funktioniert überall).
/// Knopf „Von der Bibel-KI erklären lassen“ mit vorbereiteter Frage.
struct AskAIButton: View {
    let question: String
    @AppStorage("lang") private var lang = "de"
    @State private var open = false
    var body: some View {
        let t = Loc(lang)
        Button { open = true } label: {
            Label(t("Von der Bibel-KI genauer erklären lassen", "Let the Bible AI explain more"), systemImage: "sparkles")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(PrimaryButtonStyle())
        .sheet(isPresented: $open) {
            NavigationStack {
                ChatView(initialQuestion: question)
                    .toolbar { ToolbarItem(placement: .cancellationAction) { Button(t("Schließen", "Close")) { open = false } } }
            }
        }
    }
}

struct BibleAICard: View {
    @AppStorage("lang") private var lang = "de"
    @EnvironmentObject private var state: AppState
    var body: some View {
        let t = Loc(lang)
        Button { hideKeyboard(); state.openKI() } label: {
            HStack(spacing: 14) {
                Image(systemName: "sparkles").font(.app(size: 20)).foregroundStyle(Theme.onGold)
                    .frame(width: 44, height: 44).background(Theme.gold, in: RoundedRectangle(cornerRadius: 14))
                VStack(alignment: .leading, spacing: 2) {
                    Text(t("Bibel-KI", "Bible AI")).font(.app(size: 16, weight: .semibold)).foregroundStyle(Theme.text)
                    Text(t("Frag alles zur Bibel – mit Stellen zum Nachlesen", "Ask anything about the Bible – with verses to look up"))
                        .font(.app(size: 12)).foregroundStyle(Theme.muted)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(Theme.muted)
            }
            .padding(14).card(Theme.goldSoft, stroke: Theme.gold.opacity(0.25), radius: 22)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
