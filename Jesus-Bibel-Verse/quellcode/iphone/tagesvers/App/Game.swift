import SwiftUI
import UIKit
import CryptoKit

// MARK: - Die 40 Stufen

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
        Rank(level: 2, de: "Fragender", en: "Questioner", descDe: "Du traust dich zu fragen.", descEn: "You dare to ask.", xp: 30),
        Rank(level: 3, de: "Hörender", en: "Listener", descDe: "Du hörst auf sein Wort.", descEn: "You listen to his word.", xp: 110),
        Rank(level: 4, de: "Geheilter", en: "Healed One", descDe: "Jesus hat dir die Augen geöffnet.", descEn: "Jesus has opened your eyes.", xp: 240),
        Rank(level: 5, de: "Fischer", en: "Fisherman", descDe: "Wie Petrus am See Genezareth.", descEn: "Like Peter at the Sea of Galilee.", xp: 420),
        Rank(level: 6, de: "Sämann", en: "Sower", descDe: "Du streust guten Samen.", descEn: "You scatter good seed.", xp: 660),
        Rank(level: 7, de: "Hirte", en: "Shepherd", descDe: "Wie David bei den Schafen.", descEn: "Like David with the sheep.", xp: 950),
        Rank(level: 8, de: "Pilger", en: "Pilgrim", descDe: "Du brichst auf im Vertrauen.", descEn: "You set out in trust.", xp: 1300),
        Rank(level: 9, de: "Schüler", en: "Student", descDe: "Du lernst vom Meister.", descEn: "You learn from the Master.", xp: 1700),
        Rank(level: 10, de: "Beter", en: "Prayerful One", descDe: "Du bringst alles vor Gott.", descEn: "You bring everything to God.", xp: 2150),
        Rank(level: 11, de: "Jünger", en: "Disciple", descDe: "Du folgst Jesus nach.", descEn: "You follow Jesus.", xp: 2650),
        Rank(level: 12, de: "Gastgeber", en: "Host", descDe: "Deine Tür steht offen.", descEn: "Your door is open.", xp: 3200),
        Rank(level: 13, de: "Diener", en: "Servant", descDe: "Wer groß sein will, der diene.", descEn: "Whoever would be great must serve.", xp: 3800),
        Rank(level: 14, de: "Helfer", en: "Helper", descDe: "Du siehst hin und hilfst.", descEn: "You notice and you help.", xp: 4450),
        Rank(level: 15, de: "Türhüter", en: "Doorkeeper", descDe: "Wie die Hüter am Tempel.", descEn: "Like the keepers of the temple.", xp: 5200),
        Rank(level: 16, de: "Lichtträger", en: "Light Bearer", descDe: "Dein Licht leuchtet für andere.", descEn: "Your light shines for others.", xp: 5900),
        Rank(level: 17, de: "Sänger", en: "Singer", descDe: "Wie die Leviten mit ihren Psalmen.", descEn: "Like the Levites with their psalms.", xp: 6700),
        Rank(level: 18, de: "Baumeister", en: "Builder", descDe: "Du baust mit an Gottes Haus.", descEn: "You help build God’s house.", xp: 7600),
        Rank(level: 19, de: "Schreiber", en: "Scribe", descDe: "Wie Esra, der Schriftkundige.", descEn: "Like Ezra, the scribe.", xp: 8500),
        Rank(level: 20, de: "Bote", en: "Messenger", descDe: "Du bringst die beste Nachricht.", descEn: "You bring the best news.", xp: 9500),
        Rank(level: 21, de: "Schriftgelehrter", en: "Scholar", descDe: "Du kennst die Schrift.", descEn: "You know the scriptures.", xp: 10500),
        Rank(level: 22, de: "Wächter", en: "Watchman", descDe: "Du bleibst wach.", descEn: "You stay awake.", xp: 11600),
        Rank(level: 23, de: "Diakon", en: "Deacon", descDe: "Wie Stephanus, voll Glaube.", descEn: "Like Stephen, full of faith.", xp: 12700),
        Rank(level: 24, de: "Tröster", en: "Comforter", descDe: "Du machst anderen Mut.", descEn: "You encourage others.", xp: 13900),
        Rank(level: 25, de: "Lehrer", en: "Teacher", descDe: "Du gibst weiter, was du weißt.", descEn: "You pass on what you know.", xp: 15100),
        Rank(level: 26, de: "Friedensstifter", en: "Peacemaker", descDe: "Du baust Brücken.", descEn: "You build bridges.", xp: 16400),
        Rank(level: 27, de: "Ältester", en: "Elder", descDe: "Du trägst Verantwortung.", descEn: "You carry responsibility.", xp: 17800),
        Rank(level: 28, de: "Kämpfer des Glaubens", en: "Fighter of Faith", descDe: "Stark durch Gottes Kraft.", descEn: "Strong in God’s power.", xp: 19200),
        Rank(level: 29, de: "Richter", en: "Judge", descDe: "Wie Debora, weise und mutig.", descEn: "Like Deborah, wise and brave.", xp: 20600),
        Rank(level: 30, de: "Weiser", en: "Wise One", descDe: "Du bittest um ein hörendes Herz.", descEn: "You ask for an understanding heart.", xp: 22100),
        Rank(level: 31, de: "Priester", en: "Priest", descDe: "Du betest für andere.", descEn: "You pray for others.", xp: 23700),
        Rank(level: 32, de: "Fürsprecher", en: "Advocate", descDe: "Du trittst für andere ein.", descEn: "You stand up for others.", xp: 25300),
        Rank(level: 33, de: "Evangelist", en: "Evangelist", descDe: "Du erzählst die gute Nachricht.", descEn: "You share the good news.", xp: 26900),
        Rank(level: 34, de: "Bekenner", en: "Confessor", descDe: "Du stehst zu Jesus.", descEn: "You stand by Jesus.", xp: 28600),
        Rank(level: 35, de: "Apostel", en: "Apostle", descDe: "Gesandt wie Paulus.", descEn: "Sent like Paul.", xp: 30400),
        Rank(level: 36, de: "Zeuge", en: "Witness", descDe: "Dein Leben zeigt auf Jesus.", descEn: "Your life points to Jesus.", xp: 32200),
        Rank(level: 37, de: "Hüter des Glaubens", en: "Keeper of the Faith", descDe: "Treu über lange Zeit.", descEn: "Faithful for a long time.", xp: 34100),
        Rank(level: 38, de: "Säule der Gemeinde", en: "Pillar of the Church", descDe: "Andere können sich an dich lehnen.", descEn: "Others can lean on you.", xp: 36000),
        Rank(level: 39, de: "Freund Gottes", en: "Friend of God", descDe: "Du lebst in Gottes Nähe.", descEn: "You live close to God.", xp: 38000),
        Rank(level: 40, de: "Prophet", en: "Prophet", descDe: "Wie Jesaja und Elia.", descEn: "Like Isaiah and Elijah.", xp: 40000)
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
        Reward(id: "icon.morgenrot", kind: .icon, de: "Jesus · Morgenrot", en: "Jesus · Dawn", level: 5, price: 150),
        Reward(id: "icon.salbei", kind: .icon, de: "Jesus · Salbei", en: "Jesus · Sage", level: 13, price: 400),
        Reward(id: "icon.lavendel", kind: .icon, de: "Jesus · Lavendel", en: "Jesus · Lavender", level: 17, price: 600),
        Reward(id: "icon.gold", kind: .icon, de: "Jesus · Gold", en: "Jesus · Gold", level: 23, price: 800),
        Reward(id: "icon.nacht", kind: .icon, de: "Jesus · Nacht", en: "Jesus · Night", level: 40, price: 0),
        Reward(id: "icon.ozean", kind: .icon, de: "Kreuz · Ozean", en: "Cross · Ocean", level: 7, price: 250),
        Reward(id: "icon.bordeaux", kind: .icon, de: "Kreuz · Bordeaux", en: "Cross · Bordeaux", level: 11, price: 350),
        Reward(id: "icon.purpur", kind: .icon, de: "Kreuz · Purpur", en: "Cross · Purple", level: 15, price: 450),
        Reward(id: "icon.smaragd", kind: .icon, de: "Kreuz · Smaragd", en: "Cross · Emerald", level: 19, price: 550),
        Reward(id: "icon.hell", kind: .icon, de: "Kreuz · Hell", en: "Cross · Light", level: 9, price: 300),
        Reward(id: "icon.schwarz", kind: .icon, de: "Kreuz · Schwarz & Gold", en: "Cross · Black & gold", level: 27, price: 900),
        Reward(id: "icon.fisch", kind: .icon, de: "Fisch (Ichthys)", en: "Fish (Ichthys)", level: 3, price: 80),
        Reward(id: "icon.taube", kind: .icon, de: "Taube", en: "Dove", level: 5, price: 120),
        Reward(id: "icon.kerze", kind: .icon, de: "Kerze", en: "Candle", level: 7, price: 160),
        Reward(id: "icon.herz", kind: .icon, de: "Herz & Kreuz", en: "Heart & cross", level: 9, price: 200),
        Reward(id: "icon.graphit", kind: .icon, de: "Kreuz · Graphit", en: "Cross · Graphite", level: 11, price: 240),
        Reward(id: "icon.stein", kind: .icon, de: "Kreuz · Stein", en: "Cross · Stone", level: 13, price: 280),
        Reward(id: "icon.anker", kind: .icon, de: "Anker der Hoffnung", en: "Anchor of hope", level: 15, price: 320),
        Reward(id: "icon.bibel", kind: .icon, de: "Offene Bibel", en: "Open Bible", level: 17, price: 380),
        Reward(id: "icon.strahlen", kind: .icon, de: "Kreuz im Licht", en: "Cross in light", level: 21, price: 450),
        Reward(id: "icon.alphaomega", kind: .icon, de: "Alpha & Omega", en: "Alpha & Omega", level: 25, price: 550),
        Reward(id: "icon.chirho", kind: .icon, de: "Christusmonogramm", en: "Chi-Rho", level: 29, price: 700),
        Reward(id: "icon.krone", kind: .icon, de: "Krone des Lebens", en: "Crown of life", level: 33, price: 900)
    ]
    static let themes: [Reward] = [
        Reward(id: "theme.gold", kind: .theme, de: "Gold", en: "Gold", level: 1, price: 0),
        Reward(id: "theme.salbei", kind: .theme, de: "Salbei", en: "Sage", level: 7, price: 200),
        Reward(id: "theme.lavendel", kind: .theme, de: "Lavendel", en: "Lavender", level: 11, price: 300),
        Reward(id: "theme.rose", kind: .theme, de: "Rosé", en: "Rosé", level: 15, price: 400),
        Reward(id: "theme.himmel", kind: .theme, de: "Himmel", en: "Sky", level: 23, price: 600),
        Reward(id: "theme.glut", kind: .theme, de: "Glut", en: "Ember", level: 29, price: 800),
        Reward(id: "theme.purpur", kind: .theme, de: "Purpur", en: "Purple", level: 5, price: 150),
        Reward(id: "theme.tuerkis", kind: .theme, de: "Türkis (See Genezareth)", en: "Turquoise", level: 9, price: 250),
        Reward(id: "theme.oliv", kind: .theme, de: "Ölberg", en: "Olive", level: 13, price: 350),
        Reward(id: "theme.bordeaux", kind: .theme, de: "Bordeaux (Abendmahl)", en: "Burgundy", level: 17, price: 450),
        Reward(id: "theme.mitternacht", kind: .theme, de: "Mitternacht", en: "Midnight", level: 21, price: 550),
        Reward(id: "theme.koralle", kind: .theme, de: "Koralle", en: "Coral", level: 25, price: 650),
        Reward(id: "theme.silber", kind: .theme, de: "Silber", en: "Silver", level: 3, price: 100),
        Reward(id: "theme.wueste", kind: .theme, de: "Wüste", en: "Desert", level: 19, price: 500)
    ]
    static let fonts: [Reward] = [
        Reward(id: "font.serif", kind: .font, de: "Klassisch", en: "Classic", level: 1, price: 0),
        Reward(id: "font.modern", kind: .font, de: "Modern", en: "Modern", level: 3, price: 50),
        Reward(id: "font.rund", kind: .font, de: "Weich", en: "Soft", level: 9, price: 150),
        Reward(id: "font.schreib", kind: .font, de: "Schreibmaschine", en: "Typewriter", level: 21, price: 400)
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
        lift()
    }

    /// v3.5: Senfkörner gehören zum Rang. Seit den 40 Rängen (v2.8) konnte der Rang höher sein als die gezählten
    /// Senfkörner – dann bewegte sich der Balken nie. Deshalb zählt mindestens der Startwert des erreichten Rangs.
    private func lift() {
        let least = rank.xp
        if xp < least { xp = least; d.set(xp, forKey: p + "xp") }
    }

    /// Stufe 40 gibt es erst nach bestandenem Abschlusstest.
    var level: Int {
        var l = Ranks.level(for: xp, faith: faith)
        // Rang bleibt erhalten, auch wenn durch Quiz-Fehler Senfkörner abgezogen werden
        // v2.8: aus 20 Stufen wurden 40 – die erreichte Stufe bleibt gleich, nur die Nummer ändert sich
        if !d.bool(forKey: p + "r40") {
            let limits = [0, 80, 180, 320, 500, 720, 980, 1280, 1620, 2000, 2500, 3100, 3800, 4600, 5500, 6600, 7900, 9400, 11200, 13500]
            let old = max(d.integer(forKey: p + "maxLvl"), faith == .christ ? limits.filter { xp >= $0 }.count : 0)
            if old > 0 && faith == .christ { d.set(old >= 20 ? 40 : 2 * old - 1, forKey: p + "maxLvl") }
            d.set(true, forKey: p + "r40")
        }
        let best = d.integer(forKey: p + "maxLvl")
        if l > best { d.set(l, forKey: p + "maxLvl") } else { l = max(l, best) }
        return (l >= 40 && !finalPassed && !unlockedAll) ? 39 : l
    }
    /// Genug Punkte gesammelt – der Abschlusstest wartet.
    var finalReady: Bool { !finalPassed && !unlockedAll && Ranks.level(for: xp, faith: faith) >= 40 }
    var rank: Rank { Ranks.rank(level, faith: faith) }
    var nextRank: Rank? { level < (faith == .islam ? 20 : 40) ? Ranks.rank(level + 1, faith: faith) : nil }
    var progress: Double {
        guard let n = nextRank else { return 1 }
        let span = Double(n.xp - rank.xp)
        return span > 0 ? min(1, max(0, Double(xp - rank.xp) / span)) : 1
    }

    // Zähler für Statistik & Abzeichen
    func count(_ key: String) -> Int { d.integer(forKey: p + "c.\(key)") }
    func bump(_ key: String, by n: Int = 1) { d.set(count(key) + n, forKey: p + "c.\(key)") }

    func hasAwarded(_ key: String) -> Bool { awarded.contains(key) }

    /// Senfkorn-Garten: 1 Senfkorn je Ernte, eigener Topf mit höchstens 30 am Tag
    static let gardenLimit = 30
    var gardenPointsToday: Int {
        let start = "gart.\(DayKey.of(Date()))."
        return awarded.filter { $0.hasPrefix(start) }.count
    }
    @discardableResult
    func winGarden() -> Bool {
        let n = gardenPointsToday
        guard n < Self.gardenLimit else { bump("game"); return false }
        return award(1, once: "gart.\(DayKey.of(Date())).\(n + 1)", counter: "game")
    }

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

    /// Höchstens so viele Senfkörner am Tag . Allein die drei Tagesaufgaben bringen 200, damit sind 40.000 in gut einem halben Jahr zu schaffen.
    static let dayLimit = 2500
    var todaySeeds: Int { d.integer(forKey: p + "day.\(DayKey.of(Date()))") }

    /// v3.1: Höchstens so viele Gebete am Tag zählen – beten und lesen kann man weiter, nur ohne Senfkörner.
    static let prayerLimit = 10
    /// Heute gezählte Gebete (Amen, Gebets-Aufgabe und erhörte Anliegen im Tagebuch)
    var prayersToday: Int {
        let day = DayKey.of(Date())
        let a = "pray.\(day).", b = "ansd.\(day)."
        return awarded.filter { $0.hasPrefix(a) || $0.hasPrefix(b) }.count
    }
    var prayersFull: Bool { prayersToday >= Self.prayerLimit }

    /// Punkte vergeben. `once` verhindert doppelte Punkte für dieselbe Sache.
    @discardableResult
    func award(_ wanted: Int, once key: String? = nil, counter: String? = nil) -> Bool {
        if let key {
            if awarded.contains(key) { return false }
            if key.hasPrefix("pray.") || key.hasPrefix("answered.") {
                if prayersFull { return false }
                if key.hasPrefix("answered.") { awarded.insert("ansd.\(DayKey.of(Date())).\(key.dropFirst(9))") }
            }
            awarded.insert(key)
            // Aufräumen: nur alte Tages-Einträge löschen, einmalige (z. B. Lesepläne) bleiben
            if awarded.count > 4000 {
                let year = Calendar.current.component(.year, from: Date()), keep = DayKey.of(Date()).prefix(7)
                awarded = awarded.filter { k in !(k.contains("\(year)-") || k.contains("\(year - 1)-")) || k.contains(keep) }
            }
            d.set(Array(awarded), forKey: p + "awarded")
        }
        if let counter { bump(counter) }
        let before = level, least = rank.xp
        let amount = wanted > 0 ? min(wanted, max(0, Self.dayLimit - todaySeeds)) : wanted
        if amount > 0 { d.set(todaySeeds + amount, forKey: p + "day.\(DayKey.of(Date()))") }
        xp = max(least, xp + amount)
        seeds = max(0, seeds + amount)
        d.set(xp, forKey: p + "xp")
        d.set(seeds, forKey: p + "seeds")
        lastGain = amount
        if level > before {
            levelUp = rank
        }
        markActiveToday()
        WidgetSync.soon()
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

    /// Abschlusstest für Stufe 40 bestanden.
    func passFinal() {
        guard !finalPassed else { return }
        finalPassed = true
        d.set(true, forKey: p + "final")
        seeds += 300
        d.set(seeds, forKey: p + "seeds")
        bump("final")
        levelUp = rank
        WidgetSync.soon()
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
        WidgetSync.soon()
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
            Badge(id: "lvl10", de: "Schreiber erreicht", en: "Became a scribe", icon: "pencil.and.scroll", done: level >= 19),
            Badge(id: "quiz", de: "10 Quizze gemeistert", en: "10 quizzes mastered", icon: "questionmark.bubble", done: count("quiz") >= 10),
            Badge(id: "lvl20", de: Ranks.rank(40, faith: faith).de, en: Ranks.rank(40, faith: faith).en, icon: "crown", done: level >= 40)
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
