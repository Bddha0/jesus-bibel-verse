import Foundation
import Security
#if os(iOS)
import UIKit
#endif

/// Was die Widgets von der App wissen müssen
struct AppData: Codable {
    var at = Date()
    var level = 1
    var xp = 0
    var progress = 0.0
    var streak = 0
    var streakDay = ""
    var candles = 0
    var doneDay = ""
    var done: [Int] = []
}

/// Brücke zwischen App und Widgets. Beim Installieren mit Sideloadly bekommt die gemeinsame Ablage einen
/// eigenen Namen – deshalb wird er aus dem Installationsprofil gelesen. Zweiter Weg: der Schlüsselbund.
enum Bridge {
    static let base = "org.jesusbibelverse.tagesvers"

    static func day(_ d: Date) -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: d)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    private static let entitlements: [String: Any] = {
        guard let u = Bundle.main.url(forResource: "embedded", withExtension: "mobileprovision"), let d = try? Data(contentsOf: u),
              let a = d.range(of: Data("<?xml".utf8)), let b = d.range(of: Data("</plist>".utf8), in: a.lowerBound..<d.endIndex),
              let p = try? PropertyListSerialization.propertyList(from: d.subdata(in: a.lowerBound..<b.upperBound), format: nil) as? [String: Any] else { return [:] }
        return p["Entitlements"] as? [String: Any] ?? [:]
    }()

    private static let file: URL? = {
        let g = ((entitlements["com.apple.security.application-groups"] as? [String] ?? []) + (Bundle.main.object(forInfoDictionaryKey: "ALTAppGroups") as? [String] ?? [])).sorted()
        for n in g.filter({ $0.contains(base) }) + g + ["group." + base] {
            if let u = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: n) { return u.appendingPathComponent("widgets.json") }
        }
        return nil
    }()

    /// Mögliche gemeinsame Fächer im Schlüsselbund. Welches erlaubt ist, hängt vom Installationsprofil ab – es werden alle versucht.
    private static let keyGroups: [String] = {
        let own = (entitlements["keychain-access-groups"] as? [String] ?? [])
        var out = own.filter { !$0.hasSuffix("*") }
        var team = own.first { $0.hasSuffix("*") }.map { String($0.dropLast()) }
        if team == nil, let id = entitlements["application-identifier"] as? String, let dot = id.firstIndex(of: ".") { team = String(id[...dot]) }
        if let team {
            var app = Bundle.main.bundleIdentifier ?? base
            if app.hasSuffix(".widget") { app = String(app.dropLast(7)) }
            out += [team + base + ".widgets", team + app, team + app + ".widget"]
        }
        var seen = Set<String>()
        return out.filter { seen.insert($0).inserted }
    }()
    private static func query(_ group: String, _ account: String) -> [String: Any] {
        [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: "jesus.widgets", kSecAttrAccount as String: account, kSecAttrAccessGroup as String: group]
    }
    private static func keyRead(_ group: String, _ account: String) -> Data? {
        var q = query(group, account); q[kSecReturnData as String] = true
        var out: AnyObject?
        return SecItemCopyMatching(q as CFDictionary, &out) == errSecSuccess ? out as? Data : nil
    }
    @discardableResult
    private static func keyWrite(_ d: Data, _ group: String, _ account: String) -> Bool {
        let q = query(group, account), set: [String: Any] = [kSecValueData as String: d, kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock]
        let s = SecItemUpdate(q as CFDictionary, set as CFDictionary)
        if s == errSecItemNotFound { return SecItemAdd(q.merging(set) { a, _ in a } as CFDictionary, nil) == errSecSuccess }
        return s == errSecSuccess
    }

    static let isWidget = Bundle.main.bundleURL.pathExtension == "appex"

    #if os(iOS)
    /// Dritter Weg: eine benannte Ablage, die nur Teile derselben App sehen. Das Widget merkt sich, was es dort gelesen hat.
    private static func board(_ part: String) -> UIPasteboard? { UIPasteboard(name: UIPasteboard.Name(base + ".widgets." + part), create: true) }
    #endif
    private static func boardRead(_ part: String) -> Data? {
        #if os(iOS)
        return board(part)?.data(forPasteboardType: "public.json")
        #else
        return nil
        #endif
    }
    private static func boardWrite(_ d: Data, _ part: String) {
        #if os(iOS)
        board(part)?.setData(d, forPasteboardType: "public.json")
        #endif
    }

    /// Wann hat zuletzt ein Widget den Stand der App bekommen? (nil = noch nie)
    static var lastSeen: Date? {
        var all: [Data] = keyGroups.compactMap { keyRead($0, "gesehen") }
        if let f = file, let d = try? Data(contentsOf: f.deletingLastPathComponent().appendingPathComponent("gesehen.json")) { all.append(d) }
        if let d = boardRead("gesehen") { all.append(d) }
        return all.compactMap { try? JSONDecoder().decode(Date.self, from: $0) }.max()
    }
    private static func confirm() {
        guard isWidget, let d = try? JSONEncoder().encode(Date()) else { return }
        if let f = file { try? d.write(to: f.deletingLastPathComponent().appendingPathComponent("gesehen.json"), options: .atomic) }
        for g in keyGroups { keyWrite(d, g, "gesehen") }
        boardWrite(d, "gesehen")
    }
    /// Kurzzeichen für die Fehlersuche: gemeinsame Ablage, Schlüsselbund
    static var ways: String { "A\(file == nil ? "–" : "+") S\(keyGroups.filter { keyRead($0, "stand") != nil }.count)/\(keyGroups.count)" }

    /// Neuester Stand – nil, wenn das iPhone keinen gemeinsamen Speicher erlaubt
    static func load() -> AppData? {
        var raw: [Data] = keyGroups.compactMap { keyRead($0, "stand") }
        if let f = file, let d = try? Data(contentsOf: f) { raw.append(d) }
        if let d = boardRead("stand") { raw.append(d) }
        if isWidget, let d = UserDefaults.standard.data(forKey: "stand") { raw.append(d) }
        let best = raw.compactMap { d in (try? JSONDecoder().decode(AppData.self, from: d)).map { ($0, d) } }.max { $0.0.at < $1.0.at }
        if isWidget, let best { UserDefaults.standard.set(best.1, forKey: "stand"); confirm() }
        return best?.0
    }

    static func save(_ data: AppData) {
        var v = data; v.at = Date()
        guard let d = try? JSONEncoder().encode(v) else { return }
        if let f = file { try? d.write(to: f, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication]) }
        for g in keyGroups { keyWrite(d, g, "stand") }
        boardWrite(d, "stand")
        if isWidget { UserDefaults.standard.set(d, forKey: "stand") }
    }

    /// Kerzen im Klickspiel-Widget; ohne gemeinsamen Speicher zählt das Widget für sich
    static var candles: Int { load()?.candles ?? UserDefaults.standard.integer(forKey: "kerzen") }
    static func lightCandle() {
        if var v = load() { v.candles += 1; save(v) }
        else { UserDefaults.standard.set(UserDefaults.standard.integer(forKey: "kerzen") + 1, forKey: "kerzen") }
    }
}
