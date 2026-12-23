import Foundation
import AVFoundation

/// Wird beim Bauen auf GitHub aus den Secrets AZURE_SPEECH_KEY / AZURE_SPEECH_REGION ersetzt.
enum AzureKey {
    static var value: String? { nil }
    static var region: String? { nil }
}

/// Microsoft Azure Speech (kostenloser Tarif F0): Vorlesen und Spracherkennung.
enum AzureSpeech {
    static let de: [(id: String, name: String)] = [
        ("de-DE-ConradNeural", "Conrad – ruhig & klar"),
        ("de-DE-KillianNeural", "Killian – warm"),
        ("de-DE-FlorianMultilingualNeural", "Florian – natürlich"),
        ("de-DE-KatjaNeural", "Katja – freundlich"),
        ("de-DE-AmalaNeural", "Amala – sanft")
    ]
    static let en: [(id: String, name: String)] = [
        ("en-US-AndrewNeural", "Andrew – warm & confident"),
        ("en-US-BrianNeural", "Brian – calm"),
        ("en-US-GuyNeural", "Guy – clear"),
        ("en-US-ChristopherNeural", "Christopher – deep"),
        ("en-US-DavisNeural", "Davis – relaxed"),
        ("en-US-JennyNeural", "Jenny – friendly")
    ]

    static var key: String? {
        let own = (UserDefaults.standard.string(forKey: "ownAzKey") ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if !own.isEmpty { return own }
        if let k = AzureKey.value, !k.isEmpty { return k }
        return nil
    }
    static var region: String {
        let own = (UserDefaults.standard.string(forKey: "ownAzRegion") ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if !own.isEmpty { return own }
        return AzureKey.region ?? "germanywestcentral"
    }

    static func voice(en: Bool) -> String {
        let active = UserDefaults.standard.string(forKey: "voice.active") ?? "auto"
        let useEn = active == "auto" ? en : active == "en"
        return UserDefaults.standard.string(forKey: useEn ? "az.en" : "az.de") ?? (useEn ? Self.en[0].id : Self.de[0].id)
    }

    static func tts(_ text: String, en: Bool) async throws -> Data {
        guard let key else { throw URLError(.userAuthenticationRequired) }
        let v = voice(en: en)
        let rate = Int(((UserDefaults.standard.object(forKey: "voice.rate") as? Double ?? 1) - 1) * 100)
        let esc = text.replacingOccurrences(of: "&", with: "&amp;").replacingOccurrences(of: "<", with: "&lt;").replacingOccurrences(of: ">", with: "&gt;")
        let ssml = "<speak version=\"1.0\" xmlns=\"http://www.w3.org/2001/10/synthesis\" xml:lang=\"\(v.prefix(5))\"><voice name=\"\(v)\"><prosody rate=\"\(rate >= 0 ? "+" : "")\(rate)%\">\(esc)</prosody></voice></speak>"
        var req = URLRequest(url: URL(string: "https://\(region).tts.speech.microsoft.com/cognitiveservices/v1")!)
        req.httpMethod = "POST"
        req.timeoutInterval = 30
        req.setValue(key, forHTTPHeaderField: "Ocp-Apim-Subscription-Key")
        req.setValue("application/ssml+xml", forHTTPHeaderField: "Content-Type")
        req.setValue("audio-24khz-48kbitrate-mono-mp3", forHTTPHeaderField: "X-Microsoft-OutputFormat")
        req.httpBody = ssml.data(using: .utf8)
        let (data, resp) = try await URLSession.shared.data(for: req)
        let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
        guard code == 200 else { throw ElevenError(message: "Azure \(code)") }
        return data
    }

    /// Erwartet eine WAV-Datei (16 kHz, mono, 16 Bit).
    static func stt(_ file: URL, en: Bool) async throws -> String {
        guard let key else { throw URLError(.userAuthenticationRequired) }
        let lang = en ? "en-US" : "de-DE"
        var req = URLRequest(url: URL(string: "https://\(region).stt.speech.microsoft.com/speech/recognition/conversation/cognitiveservices/v1?language=\(lang)&format=simple")!)
        req.httpMethod = "POST"
        req.timeoutInterval = 30
        req.setValue(key, forHTTPHeaderField: "Ocp-Apim-Subscription-Key")
        req.setValue("audio/wav; codecs=audio/pcm; samplerate=16000", forHTTPHeaderField: "Content-Type")
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        req.httpBody = try Data(contentsOf: file)
        let (data, resp) = try await URLSession.shared.data(for: req)
        let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
        guard code == 200, let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else { throw ElevenError(message: "Azure \(code)") }
        return ((json["DisplayText"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Prüft den Schlüssel, ohne Guthaben zu verbrauchen (Stimmenliste abrufen).
    static func test(key: String, region: String) async -> Int {
        var req = URLRequest(url: URL(string: "https://\(region).tts.speech.microsoft.com/cognitiveservices/voices/list")!)
        req.setValue(key, forHTTPHeaderField: "Ocp-Apim-Subscription-Key")
        return ((try? await URLSession.shared.data(for: req))?.1 as? HTTPURLResponse)?.statusCode ?? 0
    }
}

/// Aufnahme-Einstellungen: WAV 16 kHz mono – versteht Azure und ElevenLabs.
let wavRecordSettings: [String: Any] = [
    AVFormatIDKey: Int(kAudioFormatLinearPCM), AVSampleRateKey: 16000, AVNumberOfChannelsKey: 1,
    AVLinearPCMBitDepthKey: 16, AVLinearPCMIsFloatKey: false, AVLinearPCMIsBigEndianKey: false
]
