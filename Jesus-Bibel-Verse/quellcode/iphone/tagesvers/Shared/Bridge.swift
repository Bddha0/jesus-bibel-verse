import Foundation
import Security
#if os(iOS)
import UIKit
import Network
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

    /// Alle erlaubten gemeinsamen Ablagen. App und Widget können verschiedene Namen bekommen, deshalb wird in alle geschrieben.
    private static let files: [URL] = {
        let g = ((entitlements["com.apple.security.application-groups"] as? [String] ?? []) + (Bundle.main.object(forInfoDictionaryKey: "ALTAppGroups") as? [String] ?? [])).sorted()
        var names = g + ["group." + base]
        if let id = entitlements["application-identifier"] as? String, let team = id.split(separator: ".").first { names += ["group.\(base).\(team)", "group.\(team).\(base)"] }
        var seen = Set<URL>()
        return names.compactMap { FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: $0)?.appendingPathComponent("widgets.json") }.filter { seen.insert($0).inserted }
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
        for f in files { if let d = try? Data(contentsOf: f.deletingLastPathComponent().appendingPathComponent("gesehen.json")) { all.append(d) } }
        if let d = boardRead("gesehen") { all.append(d) }
        var dates = all.compactMap { try? JSONDecoder().decode(Date.self, from: $0) }
        #if os(iOS)
        if let s = LocalLink.served { dates.append(s) }
        #endif
        return dates.max()
    }
    private static func confirm() {
        guard isWidget, let d = try? JSONEncoder().encode(Date()) else { return }
        for f in files { try? d.write(to: f.deletingLastPathComponent().appendingPathComponent("gesehen.json"), options: .atomic) }
        for g in keyGroups { keyWrite(d, g, "gesehen") }
        boardWrite(d, "gesehen")
    }
    /// Kurzzeichen für die Fehlersuche: gemeinsame Ablagen, Schlüsselbund, direkter Weg
    static var ways: String {
        var s = "A\(files.count) S\(keyGroups.filter { keyRead($0, "stand") != nil }.count)/\(keyGroups.count)"
        #if os(iOS)
        s += LocalLink.served == nil ? " D–" : " D+"
        #endif
        return s
    }

    /// Das Widget fragt die geöffnete App direkt und merkt sich die Antwort. Klappt auch ohne gemeinsame Ablage.
    static func pull() async {
        #if os(iOS)
        guard isWidget, let d = await LocalLink.fetch(), var v = try? JSONDecoder().decode(AppData.self, from: d) else { return }
        let old = load()
        if let old, old.at > v.at { return }
        v.candles = max(v.candles, old?.candles ?? UserDefaults.standard.integer(forKey: "kerzen"))
        if let n = try? JSONEncoder().encode(v) { UserDefaults.standard.set(n, forKey: "stand") }
        #endif
    }

    /// Neuester Stand – nil, wenn das iPhone keinen gemeinsamen Speicher erlaubt
    static func load() -> AppData? {
        var raw: [Data] = keyGroups.compactMap { keyRead($0, "stand") }
        for f in files { if let d = try? Data(contentsOf: f) { raw.append(d) } }
        if let d = boardRead("stand") { raw.append(d) }
        if isWidget, let d = UserDefaults.standard.data(forKey: "stand") { raw.append(d) }
        let best = raw.compactMap { d in (try? JSONDecoder().decode(AppData.self, from: d)).map { ($0, d) } }.max { $0.0.at < $1.0.at }
        if isWidget, let best { UserDefaults.standard.set(best.1, forKey: "stand"); confirm() }
        return best?.0
    }

    static func save(_ data: AppData) {
        var v = data; v.at = Date()
        guard let d = try? JSONEncoder().encode(v) else { return }
        for f in files { try? d.write(to: f, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication]) }
        for g in keyGroups { keyWrite(d, g, "stand") }
        boardWrite(d, "stand")
        if isWidget { UserDefaults.standard.set(d, forKey: "stand") }
        #if os(iOS)
        if !isWidget { LocalLink.offer(d) }
        #endif
    }

    /// Kerzen im Klickspiel-Widget; ohne gemeinsamen Speicher zählt das Widget für sich
    static var candles: Int { load()?.candles ?? UserDefaults.standard.integer(forKey: "kerzen") }
    static func lightCandle() {
        if var v = load() { v.candles += 1; save(v) }
        else { UserDefaults.standard.set(UserDefaults.standard.integer(forKey: "kerzen") + 1, forKey: "kerzen") }
    }
}

#if os(iOS)
/// Direkter Weg zwischen App und Widget, nur innerhalb des iPhones (127.0.0.1, von außen nicht erreichbar).
/// Solange die App offen ist, gibt sie Rang, Senfkörner und Aufgaben heraus. Annehmen tut sie nichts.
enum LocalLink {
    private static let ports: [UInt16] = [47811, 47812, 47813]
    private static let queue = DispatchQueue(label: "jesus.widgets.link")
    private static var listener: NWListener?
    private static var payload = Data()
    /// Wann hat zuletzt ein Widget auf diesem Weg etwas geholt?
    private(set) static var served: Date?

    /// Zwischenstand einer Abfrage, läuft nur auf `queue`
    private final class Box: @unchecked Sendable { var open = true; var all = Data() }

    static func offer(_ d: Data) { queue.async { payload = d; if listener == nil { open(0) } } }
    /// Nach einer Pause der App ist die alte Verbindung tot, deshalb neu öffnen
    static func restart() { queue.async { listener?.cancel(); listener = nil } }

    private static func open(_ i: Int) {
        guard i < ports.count, let port = NWEndpoint.Port(rawValue: ports[i]) else { return }
        let p = NWParameters.tcp
        p.allowLocalEndpointReuse = true
        p.requiredLocalEndpoint = NWEndpoint.hostPort(host: NWEndpoint.Host("127.0.0.1"), port: port)
        guard let l = try? NWListener(using: p) else { open(i + 1); return }
        l.newConnectionHandler = { c in
            c.start(queue: queue)
            c.send(content: payload, contentContext: .finalMessage, isComplete: true, completion: .contentProcessed { e in
                if e == nil { served = Date() }
                queue.asyncAfter(deadline: .now() + 1) { c.cancel() }
            })
        }
        l.stateUpdateHandler = { [weak l] s in
            guard case .failed = s, let l, listener === l else { return }
            l.cancel(); listener = nil; open(i + 1)
        }
        listener = l
        l.start(queue: queue)
    }

    /// Fragt die App. Ist sie zu, kommt sofort eine Absage und das Widget nimmt seinen gemerkten Stand.
    static func fetch() async -> Data? {
        for round in 0..<2 {
            for p in ports { if let d = await get(p), (try? JSONDecoder().decode(AppData.self, from: d)) != nil { return d } }
            if round == 0 { try? await Task.sleep(nanoseconds: 500_000_000) }
        }
        return nil
    }
    private static func get(_ p: UInt16) async -> Data? {
        guard let port = NWEndpoint.Port(rawValue: p) else { return nil }
        return await withCheckedContinuation { (done: CheckedContinuation<Data?, Never>) in
            let c = NWConnection(host: NWEndpoint.Host("127.0.0.1"), port: port, using: .tcp)
            let box = Box()
            @Sendable func finish(_ d: Data?) { guard box.open else { return }; box.open = false; c.cancel(); done.resume(returning: d) }
            @Sendable func read() {
                c.receive(minimumIncompleteLength: 1, maximumLength: 65_536) { d, _, end, e in
                    if let d { box.all.append(d) }
                    if end || e != nil || box.all.count > 200_000 { finish(box.all.isEmpty ? nil : box.all) } else { read() }
                }
            }
            c.stateUpdateHandler = { s in
                switch s {
                case .ready: read()
                case .waiting, .failed: finish(nil)
                default: break
                }
            }
            c.start(queue: queue)
            queue.asyncAfter(deadline: .now() + 1) { finish(nil) }
        }
    }
}
#endif
