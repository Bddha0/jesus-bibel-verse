import SwiftUI
import UIKit
import CryptoKit

// MARK: - Die 20 Stufen

struct Rank: Identifiable, Hashable {
    let level: Int
    let de: String
    let en: String
    let descDe: String
    let descEn: String
    let xp: Int
    var id: Int { level }
    func name(_ en: Bool) -> String { en ? self.en : de }
    func desc(_ en: Bool) -> String { en ? descEn : descDe }
}

enum Ranks {
    static let christ: [Rank] = [
        Rank(level: 1, de: "Suchender", en: "Seeker", descDe: "Du fängst an, Gott zu suchen.", descEn: "You begin to seek God.", xp: 0),
        Rank(level: 2, de: "Hörender", en: "Listener", descDe: "Du hörst auf sein Wort.", descEn: "You listen to his word.", xp: 80),
        Rank(level: 3, de: "Fischer", en: "Fisherman", descDe: "Wie Petrus am See Genezareth.", descEn: "Like Peter at the Sea of Galilee.", xp: 180),
        Rank(level: 4, de: "Hirte", en: "Shepherd", descDe: "Wie David bei den Schafen.", descEn: "Like David with the sheep.", xp: 320),
        Rank(level: 5, de: "Schüler", en: "Student", descDe: "Du lernst vom Meister.", descEn: "You learn from the Master.", xp: 500),
        Rank(level: 6, de: "Jünger", en: "Disciple", descDe: "Du folgst Jesus nach.", descEn: "You follow Jesus.", xp: 720),
        Rank(level: 7, de: "Diener", en: "Servant", descDe: "Wer groß sein will, der diene.", descEn: "Whoever would be great must serve.", xp: 980),
        Rank(level: 8, de: "Türhüter", en: "Doorkeeper", descDe: "Wie die Hüter am Tempel.", descEn: "Like the keepers of the temple.", xp: 1280),
        Rank(level: 9, de: "Sänger", en: "Singer", descDe: "Wie die Leviten mit ihren Psalmen.", descEn: "Like the Levites with their psalms.", xp: 1620),
        Rank(level: 10, de: "Schreiber", en: "Scribe", descDe: "Wie Esra, der Schriftkundige.", descEn: "Like Ezra, the scribe.", xp: 2000),
        Rank(level: 11, de: "Schriftgelehrter", en: "Scholar", descDe: "Du kennst die Schrift.", descEn: "You know the scriptures.", xp: 2500),
        Rank(level: 12, de: "Diakon", en: "Deacon", descDe: "Wie Stephanus, voll Glaube.", descEn: "Like Stephen, full of faith.", xp: 3100),
        Rank(level: 13, de: "Lehrer", en: "Teacher", descDe: "Du gibst weiter, was du weißt.", descEn: "You pass on what you know.", xp: 3800),
        Rank(level: 14, de: "Ältester", en: "Elder", descDe: "Du trägst Verantwortung.", descEn: "You carry responsibility.", xp: 4600),
        Rank(level: 15, de: "Richter", en: "Judge", descDe: "Wie Debora, weise und mutig.", descEn: "Like Deborah, wise and brave.", xp: 5500),
        Rank(level: 16, de: "Priester", en: "Priest", descDe: "Du betest für andere.", descEn: "You pray for others.", xp: 6600),
        Rank(level: 17, de: "Evangelist", en: "Evangelist", descDe: "Du erzählst die gute Nachricht.", descEn: "You share the good news.", xp: 7900),
        Rank(level: 18, de: "Apostel", en: "Apostle", descDe: "Gesandt wie Paulus.", descEn: "Sent like Paul.", xp: 9400),
        Rank(level: 19, de: "Hüter des Glaubens", en: "Keeper of the Faith", descDe: "Treu über lange Zeit.", descEn: "Faithful for a long time.", xp: 11200),
        Rank(level: 20, de: "Prophet", en: "Prophet", descDe: "Wie Jesaja und Elia.", descEn: "Like Isaiah and Elijah.", xp: 13500)
    ]


    /// „Der Weg zu Muhammad“ – Stufen nach islamischen Tugenden. Bewusst kein „Prophet“ als höchste Stufe.
    static let islam: [Rank] = [
        Rank(level: 1, de: "Suchender", en: "Seeker", descDe: "Du machst dich auf den Weg.", descEn: "You set out on the path.", xp: 0),
        Rank(level: 2, de: "Lernender", en: "Learner", descDe: "Talib – du suchst Wissen.", descEn: "Talib – you seek knowledge.", xp: 80),
        Rank(level: 3, de: "Betender", en: "One who prays", descDe: "Musalli – das Gebet trägt deinen Tag.", descEn: "Musalli – prayer carries your day.", xp: 180),
        Rank(level: 4, de: "Gedenkender", en: "Rememberer", descDe: "Dhakir – du gedenkst Allahs.", descEn: "Dhakir – you remember Allah.", xp: 320),
        Rank(level: 5, de: "Dankbarer", en: "Grateful one", descDe: "Shakir – Dankbarkeit in allem.", descEn: "Shakir – gratitude in all things.", xp: 500),
        Rank(level: 6, de: "Geduldiger", en: "Patient one", descDe: "Sabir – Geduld ist Licht.", descEn: "Sabir – patience is light.", xp: 720),
        Rank(level: 7, de: "Aufrichtiger", en: "Sincere one", descDe: "Mukhlis – mit reiner Absicht.", descEn: "Mukhlis – with a pure intention.", xp: 980),
        Rank(level: 8, de: "Koranleser", en: "Quran reader", descDe: "Qari – du liest das Wort.", descEn: "Qari – you read the Word.", xp: 1280),
        Rank(level: 9, de: "Gütiger", en: "Kind one", descDe: "Rahim im Kleinen – Güte zu allen.", descEn: "Kindness to everyone.", xp: 1620),
        Rank(level: 10, de: "Gläubiger", en: "Believer", descDe: "Mu'min – fester Glaube.", descEn: "Mu'min – firm faith.", xp: 2000),
        Rank(level: 11, de: "Gottesbewusster", en: "God-conscious", descDe: "Muttaqi – achtsam vor Allah.", descEn: "Muttaqi – mindful of Allah.", xp: 2500),
        Rank(level: 12, de: "Wohltäter", en: "Doer of good", descDe: "Muhsin – du tust das Schöne.", descEn: "Muhsin – you do what is beautiful.", xp: 3100),
        Rank(level: 13, de: "Gefährte des Wissens", en: "Companion of knowledge", descDe: "Du lernst die Sunna.", descEn: "You learn the Sunnah.", xp: 3800),
        Rank(level: 14, de: "Lehrender", en: "Teacher", descDe: "Mu'allim – du gibst weiter.", descEn: "Mu'allim – you pass it on.", xp: 4600),
        Rank(level: 15, de: "Gerechter", en: "Just one", descDe: "'Adil – gerecht und ehrlich.", descEn: "'Adil – just and honest.", xp: 5500),
        Rank(level: 16, de: "Hüter des Gebets", en: "Keeper of prayer", descDe: "Treu in allen fünf Gebeten.", descEn: "Faithful in all five prayers.", xp: 6600),
        Rank(level: 17, de: "Weiser", en: "Wise one", descDe: "Hakim – Weisheit mit Demut.", descEn: "Hakim – wisdom with humility.", xp: 7900),
        Rank(level: 18, de: "Vertrauender", en: "Trusting one", descDe: "Mutawakkil – du vertraust auf Allah.", descEn: "Mutawakkil – you rely on Allah.", xp: 9400),
        Rank(level: 19, de: "Standhafter", en: "Steadfast one", descDe: "Treu über lange Zeit.", descEn: "Faithful for a long time.", xp: 11200),
        Rank(level: 20, de: "Auf dem geraden Weg", en: "On the straight path", descDe: "Mustaqim – du folgst der Sunna mit ganzem Herzen.", descEn: "Mustaqim – you follow the Sunnah wholeheartedly.", xp: 13500)
    ]

    static func list(_ faith: FaithMode) -> [Rank] { faith == .islam ? islam : christ }
    static var all: [Rank] { list(FaithMode.current) }

    static func level(for xp: Int, faith: FaithMode = FaithMode.current) -> Int {
        var lvl = 1
        for r in list(faith) where xp >= r.xp { lvl = r.level }
        return lvl
    }

    static func rank(_ level: Int, faith: FaithMode = FaithMode.current) -> Rank {
        let l = list(faith)
        return l[max(0, min(l.count - 1, level - 1))]
    }
}

// MARK: - Belohnungen

enum RewardKind: String { case icon, theme, wallpaper, font }

struct Reward: Identifiable, Hashable {
    let id: String
    let kind: RewardKind
    let de: String
    let en: String
    let level: Int      // ab dieser Stufe automatisch frei
    let price: Int      // oder vorher für Senfkörner kaufen (0 = nicht kaufbar)
    func name(_ en: Bool) -> String { en ? self.en : de }
}

enum Rewards {
    static let icons: [Reward] = [
        Reward(id: "icon.klassik", kind: .icon, de: "Kreuz", en: "Cross", level: 1, price: 0),
        Reward(id: "icon.morgenrot", kind: .icon, de: "Jesus · Morgenrot", en: "Jesus · Dawn", level: 3, price: 150),
        Reward(id: "icon.salbei", kind: .icon, de: "Jesus · Salbei", en: "Jesus · Sage", level: 7, price: 400),
        Reward(id: "icon.lavendel", kind: .icon, de: "Jesus · Lavendel", en: "Jesus · Lavender", level: 9, price: 600),
        Reward(id: "icon.gold", kind: .icon, de: "Jesus · Gold", en: "Jesus · Gold", level: 12, price: 800),
        Reward(id: "icon.nacht", kind: .icon, de: "Jesus · Nacht", en: "Jesus · Night", level: 20, price: 0),
        Reward(id: "icon.ozean", kind: .icon, de: "Kreuz · Ozean", en: "Cross · Ocean", level: 4, price: 250),
        Reward(id: "icon.bordeaux", kind: .icon, de: "Kreuz · Bordeaux", en: "Cross · Bordeaux", level: 6, price: 350),
        Reward(id: "icon.purpur", kind: .icon, de: "Kreuz · Purpur", en: "Cross · Purple", level: 8, price: 450),
        Reward(id: "icon.smaragd", kind: .icon, de: "Kreuz · Smaragd", en: "Cross · Emerald", level: 10, price: 550),
        Reward(id: "icon.hell", kind: .icon, de: "Kreuz · Hell", en: "Cross · Light", level: 5, price: 300),
        Reward(id: "icon.schwarz", kind: .icon, de: "Kreuz · Schwarz & Gold", en: "Cross · Black & gold", level: 14, price: 900),
        Reward(id: "icon.fisch", kind: .icon, de: "Fisch (Ichthys)", en: "Fish (Ichthys)", level: 2, price: 80),
        Reward(id: "icon.taube", kind: .icon, de: "Taube", en: "Dove", level: 3, price: 120),
        Reward(id: "icon.kerze", kind: .icon, de: "Kerze", en: "Candle", level: 4, price: 160),
        Reward(id: "icon.herz", kind: .icon, de: "Herz & Kreuz", en: "Heart & cross", level: 5, price: 200),
        Reward(id: "icon.graphit", kind: .icon, de: "Kreuz · Graphit", en: "Cross · Graphite", level: 6, price: 240),
        Reward(id: "icon.stein", kind: .icon, de: "Kreuz · Stein", en: "Cross · Stone", level: 7, price: 280),
        Reward(id: "icon.anker", kind: .icon, de: "Anker der Hoffnung", en: "Anchor of hope", level: 8, price: 320),
        Reward(id: "icon.bibel", kind: .icon, de: "Offene Bibel", en: "Open Bible", level: 9, price: 380),
        Reward(id: "icon.strahlen", kind: .icon, de: "Kreuz im Licht", en: "Cross in light", level: 11, price: 450),
        Reward(id: "icon.alphaomega", kind: .icon, de: "Alpha & Omega", en: "Alpha & Omega", level: 13, price: 550),
        Reward(id: "icon.chirho", kind: .icon, de: "Christusmonogramm", en: "Chi-Rho", level: 15, price: 700),
        Reward(id: "icon.krone", kind: .icon, de: "Krone des Lebens", en: "Crown of life", level: 17, price: 900)
    ]
    static let themes: [Reward] = [
        Reward(id: "theme.gold", kind: .theme, de: "Gold", en: "Gold", level: 1, price: 0),
        Reward(id: "theme.salbei", kind: .theme, de: "Salbei", en: "Sage", level: 4, price: 200),
        Reward(id: "theme.lavendel", kind: .theme, de: "Lavendel", en: "Lavender", level: 6, price: 300),
        Reward(id: "theme.rose", kind: .theme, de: "Rosé", en: "Rosé", level: 8, price: 400),
        Reward(id: "theme.himmel", kind: .theme, de: "Himmel", en: "Sky", level: 12, price: 600),
        Reward(id: "theme.glut", kind: .theme, de: "Glut", en: "Ember", level: 15, price: 800),
        Reward(id: "theme.purpur", kind: .theme, de: "Purpur", en: "Purple", level: 3, price: 150),
        Reward(id: "theme.tuerkis", kind: .theme, de: "Türkis (See Genezareth)", en: "Turquoise", level: 5, price: 250),
        Reward(id: "theme.oliv", kind: .theme, de: "Ölberg", en: "Olive", level: 7, price: 350),
        Reward(id: "theme.bordeaux", kind: .theme, de: "Bordeaux (Abendmahl)", en: "Burgundy", level: 9, price: 450),
        Reward(id: "theme.mitternacht", kind: .theme, de: "Mitternacht", en: "Midnight", level: 11, price: 550),
        Reward(id: "theme.koralle", kind: .theme, de: "Koralle", en: "Coral", level: 13, price: 650),
        Reward(id: "theme.silber", kind: .theme, de: "Silber", en: "Silver", level: 2, price: 100),
        Reward(id: "theme.wueste", kind: .theme, de: "Wüste", en: "Desert", level: 10, price: 500)
    ]
    static let fonts: [Reward] = [
        Reward(id: "font.serif", kind: .font, de: "Klassisch", en: "Classic", level: 1, price: 0),
        Reward(id: "font.modern", kind: .font, de: "Modern", en: "Modern", level: 2, price: 50),
        Reward(id: "font.rund", kind: .font, de: "Weich", en: "Soft", level: 5, price: 150),
        Reward(id: "font.schreib", kind: .font, de: "Schreibmaschine", en: "Typewriter", level: 11, price: 400)
    ]

    static func iconName(_ id: String) -> String? {
        switch id {
        case "icon.morgenrot": return "AppIcon-Morgenrot"
        case "icon.salbei": return "AppIcon-Salbei"
        case "icon.lavendel": return "AppIcon-Lavendel"
        case "icon.gold": return "AppIcon-Gold"
        case "icon.nacht": return "AppIcon-Nacht"
        case "icon.ozean": return "AppIcon-Ozean"
        case "icon.bordeaux": return "AppIcon-Bordeaux"
        case "icon.purpur": return "AppIcon-Purpur"
        case "icon.smaragd": return "AppIcon-Smaragd"
        case "icon.hell": return "AppIcon-Hell"
        case "icon.schwarz": return "AppIcon-Schwarz"
        case "icon.fisch": return "AppIcon-Fisch"
        case "icon.taube": return "AppIcon-Taube"
        case "icon.kerze": return "AppIcon-Kerze"
        case "icon.herz": return "AppIcon-Herz"
        case "icon.graphit": return "AppIcon-Graphit"
        case "icon.stein": return "AppIcon-Stein"
        case "icon.anker": return "AppIcon-Anker"
        case "icon.bibel": return "AppIcon-Bibel"
        case "icon.strahlen": return "AppIcon-Strahlen"
        case "icon.alphaomega": return "AppIcon-AlphaOmega"
        case "icon.chirho": return "AppIcon-ChiRho"
        case "icon.krone": return "AppIcon-Krone"
        default: return nil
        }
    }

    static func iconColors(_ id: String) -> (Color, Color, Color) {
        switch id {
        case "icon.morgenrot": return (Color(hex: 0xF3B28A), Color(hex: 0x8C4A6E), Color(hex: 0xFFF4EA))
        case "icon.salbei": return (Color(hex: 0xB9D3C4), Color(hex: 0x4E6F62), Color(hex: 0x14201C))
        case "icon.lavendel": return (Color(hex: 0xD4C8F2), Color(hex: 0x5D4C94), Color.white)
        case "icon.gold": return (Color(hex: 0xE9C88E), Color(hex: 0xA87630), Color(hex: 0x2A1F10))
        case "icon.nacht": return (Color(hex: 0x2A2F45), Color(hex: 0x05070D), Color(hex: 0xE6BE85))
        case "icon.ozean": return (Color(hex: 0x5BA8D6), Color(hex: 0x123A5C), Color(hex: 0xFFFFFF))
        case "icon.bordeaux": return (Color(hex: 0x9C2F4A), Color(hex: 0x3A0E1A), Color(hex: 0xF6DCB0))
        case "icon.purpur": return (Color(hex: 0x8E5CD6), Color(hex: 0x2E165C), Color(hex: 0xF6DCB0))
        case "icon.smaragd": return (Color(hex: 0x3FA87E), Color(hex: 0x0E3A2A), Color(hex: 0xFFF6E0))
        case "icon.hell": return (Color(hex: 0xFBF7EE), Color(hex: 0xE6DBC6), Color(hex: 0x9A6B24))
        case "icon.schwarz": return (Color(hex: 0x1A1A1A), Color(hex: 0x000000), Color(hex: 0xD4AF37))
        default: return (Color(hex: 0x2A3554), Color(hex: 0x141824), Color(hex: 0xF4DDB3))
        }
    }
}

// MARK: - Spielstand

/// Senfkörner = Punkte zum Freischalten. Erfahrung (XP) = steigt immer, bestimmt die Stufe.
final class GameStore: ObservableObject {
    /// Getrennte Spielstände: christlich („g.“) und islamisch („i.“).
    static let christ = GameStore(faith: .christ)
    static let islam = GameStore(faith: .islam)
    static var shared: GameStore { FaithMode.current == .islam ? islam : christ }

    let faith: FaithMode
    private let p: String

    /// Freischalt-Code – nur als Prüfsumme gespeichert, damit er im öffentlichen Code nicht lesbar ist.
    static let unlockHash = "28bdf0be9e071937cf6f654fd831233c80ab7d9de8737c93ec56b496d87f9039"

    private let d = UserDefaults.standard
    @Published private(set) var xp: Int
    @Published private(set) var seeds: Int
    @Published private(set) var unlockedAll: Bool
    @Published private(set) var owned: Set<String>
    @Published var levelUp: Rank? = nil
    @Published var lastGain: Int = 0

    private var awarded: Set<String>

    @Published private(set) var finalPassed: Bool

    private init(faith: FaithMode) {
        self.faith = faith
        let p = faith == .islam ? "i." : "g."
        self.p = p
        let d = UserDefaults.standard
        xp = d.integer(forKey: p + "xp")
        seeds = d.integer(forKey: p + "seeds")
        unlockedAll = d.bool(forKey: p + "all")
        owned = Set(d.stringArray(forKey: p + "owned") ?? [])
        awarded = Set(d.stringArray(forKey: p + "awarded") ?? [])
        finalPassed = d.bool(forKey: p + "final")
    }

    /// Stufe 20 gibt es erst nach bestandenem Abschlusstest.
    var level: Int {
        var l = Ranks.level(for: xp, faith: faith)
        // Rang bleibt erhalten, auch wenn durch Quiz-Fehler Senfkörner abgezogen werden
        let best = d.integer(forKey: p + "maxLvl")
        if l > best { d.set(l, forKey: p + "maxLvl") } else { l = max(l, best) }
        return (l >= 20 && !finalPassed && !unlockedAll) ? 19 : l
    }
    /// Genug Punkte gesammelt – der Abschlusstest wartet.
    var finalReady: Bool { !finalPassed && !unlockedAll && Ranks.level(for: xp, faith: faith) >= 20 }
    var rank: Rank { Ranks.rank(level, faith: faith) }
    var nextRank: Rank? { level < 20 ? Ranks.rank(level + 1, faith: faith) : nil }
    var progress: Double {
        guard let n = nextRank else { return 1 }
        let span = Double(n.xp - rank.xp)
        return span > 0 ? min(1, Double(xp - rank.xp) / span) : 1
    }

    // Zähler für Statistik & Abzeichen
    func count(_ key: String) -> Int { d.integer(forKey: p + "c.\(key)") }
    func bump(_ key: String, by n: Int = 1) { d.set(count(key) + n, forKey: p + "c.\(key)") }

    func hasAwarded(_ key: String) -> Bool { awarded.contains(key) }

    /// Punkte vergeben. `once` verhindert doppelte Punkte für dieselbe Sache.
    @discardableResult
    /// Spiele: 1–2 Senfkörner je gewonnenem Spiel (je nach Schwierigkeit), höchstens 10 am Tag.
    @discardableResult
    func win(_ points: Int = 1) -> Bool {
        let day = DayKey.of(Date())
        let today = awarded.filter { $0.hasPrefix("gwin.\(day).") }
        let sum = today.reduce(0) { $0 + (Int($1.split(separator: ".").last ?? "") ?? 2) }
        let pts = min(max(points, 1), 2, 10 - sum)
        guard pts > 0 else { bump("game"); return false }
        return award(pts, once: "gwin.\(day).\(today.count + 1).\(pts)", counter: "game")
    }

    func award(_ amount: Int, once key: String? = nil, counter: String? = nil) -> Bool {
        if let key {
            if awarded.contains(key) { return false }
            awarded.insert(key)
            if awarded.count > 4000 { awarded = Set(awarded.suffix(2000)) }
            d.set(Array(awarded), forKey: p + "awarded")
        }
        if let counter { bump(counter) }
        let before = level
        xp = max(0, xp + amount)
        seeds = max(0, seeds + amount)
        d.set(xp, forKey: p + "xp")
        d.set(seeds, forKey: p + "seeds")
        lastGain = amount
        if level > before {
            levelUp = rank
        }
        markActiveToday()
        return true
    }

    func markActiveToday() {
        var days = Set(d.stringArray(forKey: p + "days") ?? [])
        let k = DayKey.of(Date())
        if !days.contains(k) {
            days.insert(k)
            d.set(Array(days), forKey: p + "days")
        }
    }

    var activeDays: Set<String> { Set(d.stringArray(forKey: p + "days") ?? []) }

    var streak: Int {
        let days = activeDays
        let cal = Calendar.current
        var day = Date()
        if !days.contains(DayKey.of(day)) { day = cal.date(byAdding: .day, value: -1, to: day) ?? day }
        var n = 0
        while days.contains(DayKey.of(day)) && n < 3650 {
            n += 1
            day = cal.date(byAdding: .day, value: -1, to: day) ?? day
        }
        return n
    }

    // MARK: Freischalten

    func isUnlocked(_ r: Reward) -> Bool {
        unlockedAll || owned.contains(r.id) || level >= r.level
    }

    func isUnlocked(level needed: Int) -> Bool { unlockedAll || level >= needed }

    func buy(_ r: Reward) -> Bool {
        guard !isUnlocked(r), r.price > 0, seeds >= r.price else { return false }
        seeds -= r.price
        owned.insert(r.id)
        d.set(seeds, forKey: p + "seeds")
        d.set(Array(owned), forKey: p + "owned")
        return true
    }

    func redeem(_ code: String) -> Bool {
        let c = code.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        let hash = SHA256.hash(data: Data(c.utf8)).map { String(format: "%02x", $0) }.joined()
        guard hash == GameStore.unlockHash else { return false }
        for store in [GameStore.christ, GameStore.islam] { store.setUnlockedAll() }
        return true
    }

    fileprivate func setUnlockedAll() {
        unlockedAll = true
        d.set(true, forKey: p + "all")
    }

    /// Abschlusstest für Stufe 20 bestanden.
    func passFinal() {
        guard !finalPassed else { return }
        finalPassed = true
        d.set(true, forKey: p + "final")
        seeds += 300
        d.set(seeds, forKey: p + "seeds")
        bump("final")
        levelUp = rank
    }

    /// Setzt Fortschritt, Statistik, Senfkörner und Freischaltungen komplett zurück.
    func resetAll() {
        let extra = faith == .islam ? "iwk." : "wk."
        for key in d.dictionaryRepresentation().keys where key.hasPrefix(p) || key.hasPrefix(extra) {
            d.removeObject(forKey: key)
        }
        d.removeObject(forKey: faith == .islam ? "islamDone" : "doneTasks")
        finalPassed = false
        xp = 0
        seeds = 0
        unlockedAll = false
        owned = []
        awarded = []
        levelUp = nil
        lastGain = 0
    }

    // MARK: Abzeichen

    struct Badge: Identifiable {
        let id: String
        let de: String
        let en: String
        let icon: String
        let done: Bool
        func name(_ en: Bool) -> String { en ? self.en : de }
    }

    var badges: [Badge] {
        [
            Badge(id: "streak7", de: "7 Tage am Stück", en: "7-day streak", icon: "flame", done: streak >= 7 || count("best7") > 0),
            Badge(id: "read10", de: "10 Kapitel gelesen", en: "10 chapters read", icon: "book", done: count("read") >= 10),
            Badge(id: "read100", de: "100 Kapitel gelesen", en: "100 chapters read", icon: "books.vertical", done: count("read") >= 100),
            Badge(id: "pray20", de: "20-mal gebetet", en: "Prayed 20 times", icon: "hands.and.sparkles", done: count("pray") >= 20),
            Badge(id: "task30", de: "30 Aufgaben", en: "30 tasks", icon: "checkmark.seal", done: count("task") >= 30),
            Badge(id: "still5", de: "5-mal Stille Zeit", en: "5 quiet times", icon: "leaf", done: count("still") >= 5),
            Badge(id: "plan7", de: "7 Tage Leseplan", en: "7 plan days", icon: "calendar", done: count("plan") >= 7),
            Badge(id: "journal", de: "Gebet erhört", en: "Prayer answered", icon: "heart.text.square", done: count("answered") >= 1),
            Badge(id: "lvl10", de: "Schreiber erreicht", en: "Became a scribe", icon: "pencil.and.scroll", done: level >= 10),
            Badge(id: "quiz", de: "10 Quizze gemeistert", en: "10 quizzes mastered", icon: "questionmark.bubble", done: count("quiz") >= 10),
            Badge(id: "lvl20", de: Ranks.rank(20, faith: faith).de, en: Ranks.rank(20, faith: faith).en, icon: "crown", done: level >= 20)
        ]
    }

    func checkStreakBadge() {
        if streak >= 7 && count("best7") == 0 { bump("best7") }
    }
}

// MARK: - Schrift für den Bibeltext

enum BibleFont: String, CaseIterable {
    case serif, modern, rund, schreib
    var rewardID: String { "font.\(rawValue)" }
    var design: Font.Design {
        switch self {
        case .serif: return .serif
        case .modern: return .default
        case .rund: return .rounded
        case .schreib: return .monospaced
        }
    }
    static var current: BibleFont {
        BibleFont(rawValue: UserDefaults.standard.string(forKey: "bibleFont") ?? "serif") ?? .serif
    }
}
