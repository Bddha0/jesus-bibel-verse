import Foundation
import Security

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

    private static let keyGroups: [String] = (entitlements["keychain-access-groups"] as? [String] ?? []).map { $0.hasSuffix("*") ? String($0.dropLast()) + base + ".widgets" : $0 }
    private static func query(_ group: String) -> [String: Any] {
        [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: "jesus.widgets", kSecAttrAccount as String: "stand", kSecAttrAccessGroup as String: group]
    }

    /// Neuester Stand – nil, wenn das iPhone keinen gemeinsamen Speicher erlaubt
    static func load() -> AppData? {
        var all: [AppData] = []
        if let f = file, let d = try? Data(contentsOf: f), let v = try? JSONDecoder().decode(AppData.self, from: d) { all.append(v) }
        for g in keyGroups {
            var q = query(g); q[kSecReturnData as String] = true
            var out: AnyObject?
            if SecItemCopyMatching(q as CFDictionary, &out) == errSecSuccess, let d = out as? Data, let v = try? JSONDecoder().decode(AppData.self, from: d) { all.append(v) }
        }
        return all.max { $0.at < $1.at }
    }

    static func save(_ data: AppData) {
        var v = data; v.at = Date()
        guard let d = try? JSONEncoder().encode(v) else { return }
        if let f = file { try? d.write(to: f, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication]) }
        for g in keyGroups {
            let q = query(g), set: [String: Any] = [kSecValueData as String: d, kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock]
            if SecItemUpdate(q as CFDictionary, set as CFDictionary) == errSecItemNotFound { _ = SecItemAdd(q.merging(set) { a, _ in a } as CFDictionary, nil) }
        }
    }

    /// Kerzen im Klickspiel-Widget; ohne gemeinsamen Speicher zählt das Widget für sich
    static var candles: Int { load()?.candles ?? UserDefaults.standard.integer(forKey: "kerzen") }
    static func lightCandle() {
        if var v = load() { v.candles += 1; save(v) }
        else { UserDefaults.standard.set(UserDefaults.standard.integer(forKey: "kerzen") + 1, forKey: "kerzen") }
    }
}
