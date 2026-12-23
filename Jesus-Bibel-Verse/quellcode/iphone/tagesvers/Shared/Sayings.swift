import Foundation

enum SayingTheme: String, CaseIterable, Identifiable, Decodable {
    case alle, glaube, hoffnung, liebe, mut, trost, gebet, dank, weisheit, frieden, alltag
    var id: String { rawValue }
    func title(_ en: Bool) -> String {
        switch self {
        case .alle: return en ? "All" : "Alle"
        case .glaube: return en ? "Faith" : "Glaube"
        case .hoffnung: return en ? "Hope" : "Hoffnung"
        case .liebe: return en ? "Love" : "Liebe"
        case .mut: return en ? "Courage" : "Mut"
        case .trost: return en ? "Comfort" : "Trost"
        case .gebet: return en ? "Prayer" : "Gebet"
        case .dank: return en ? "Thanks & praise" : "Dank & Lob"
        case .weisheit: return en ? "Wisdom" : "Weisheit"
        case .frieden: return en ? "Peace" : "Frieden"
        case .alltag: return en ? "Everyday" : "Alltag"
        }
    }
    var icon: String {
        switch self {
        case .alle: return "quote.opening"
        case .glaube: return "sun.max"
        case .hoffnung: return "sunrise"
        case .liebe: return "heart"
        case .mut: return "flame"
        case .trost: return "hands.sparkles"
        case .gebet: return "hands.clap"
        case .dank: return "music.note"
        case .weisheit: return "lightbulb"
        case .frieden: return "bird"
        case .alltag: return "leaf"
        }
    }
}

struct Saying: Identifiable, Hashable, Decodable {
    let id: String
    let theme: SayingTheme
    let de: String
    let en: String
    let author: String     // Quelle deutsch, z. B. „Johannes 3,16“
    let authorEn: String   // Quelle englisch
    let ref: [Int]?        // Buch, Kapitel, Vers (deutsch), Vers (englisch)

    enum CodingKeys: String, CodingKey { case id, theme, de, en, author = "src", authorEn = "src_en", ref = "r" }

    func text(_ en: Bool) -> String { en ? self.en : de }
    func by(_ en: Bool) -> String { en ? authorEn : author }
}

/// Über 500 Zitate und Bibelverse (Resources/sayings.json) – immer mit Quelle, für App, Widgets und Apple Watch.
enum Sayings {
    static let all: [Saying] = {
        if let url = Bundle.main.url(forResource: "sayings", withExtension: "json"), let d = try? Data(contentsOf: url),
           let l = try? JSONDecoder().decode([Saying].self, from: d), !l.isEmpty { return l }
        return [Saying(id: "g2", theme: .glaube, de: "Unruhig ist unser Herz, bis es ruht in dir.", en: "Our heart is restless until it rests in you.",
                       author: "Augustinus", authorEn: "Augustine", ref: nil)]
    }()
    static let verses: [Saying] = all.filter { $0.ref != nil }

    static func ofTheDay(_ date: Date = Date()) -> Saying {
        let n = VerseStore.dayNumber(date) &* 7 &+ 3
        return all[((n % all.count) + all.count) % all.count]
    }
}
