import Foundation

/// Ein Tagesvers mit Kernsatz (sehr kurz) und vollem Text, deutsch und englisch.
struct DailyVerse: Codable, Hashable, Identifiable {
    let b: Int
    let c: Int
    let v: Int
    let kern_de: String
    let kern_en: String
    let text_de: String
    let text_en: String
    let date: String?

    var id: String { "\(b)-\(c)-\(v)" }

    func text(_ en: Bool) -> String { en ? text_en : text_de }
    func kern(_ en: Bool) -> String { en ? kern_en : kern_de }

    func reference(_ en: Bool, short: Bool = false) -> String {
        let name = BookNames.name(b, en: en, short: short)
        return en ? "\(name) \(c):\(v)" : "\(name) \(c),\(v + VerseMap.shift(b, c))"
    }

    /// Kurzform für mittelgroße Widgets: ganzer Vers, wenn er kurz ist,
    /// sonst der erste Satzteil, sonst der Kernsatz.
    func shortForm(_ en: Bool, max: Int = 90) -> String {
        let full = text(en)
        if full.count <= max { return full }
        for sep in [";", ":"] {
            if let r = full.range(of: sep) {
                let head = String(full[..<r.lowerBound]).trimmingCharacters(in: .whitespaces)
                if head.count >= 18 && head.count <= max { return head + "." }
            }
        }
        return kern(en)
    }
}

enum VerseStore {
    static let all: [DailyVerse] = load()

    private static func load() -> [DailyVerse] {
        guard let url = Bundle.main.url(forResource: "daily_verses", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let list = try? JSONDecoder().decode([DailyVerse].self, from: data),
              !list.isEmpty
        else {
            return [DailyVerse(b: 19, c: 23, v: 1,
                               kern_de: "Der HERR ist mein Hirte.", kern_en: "The LORD is my shepherd.",
                               text_de: "Ein Psalm Davids. Der HERR ist mein Hirte; mir wird nichts mangeln.",
                               text_en: "The LORD is my shepherd; I shall not want.", date: nil)]
        }
        return list
    }

    static var regular: [DailyVerse] {
        let r = all.filter { $0.date == nil }
        return r.isEmpty ? all : r
    }

    /// Vers für einen Zeitpunkt. `slotMinutes == nil` heißt: ein Vers pro Tag.
    static func verse(for date: Date, slotMinutes: Int? = nil) -> DailyVerse {
        let cal = Calendar.current
        let comps = cal.dateComponents([.month, .day], from: date)
        let key = String(format: "%02d-%02d", comps.month ?? 1, comps.day ?? 1)
        if let special = all.first(where: { $0.date == key }) { return special }
        if cal.isDate(date, inSameDayAs: ChurchCalendar.easter(year: cal.component(.year, from: date))),
           let easter = all.first(where: { $0.date == "easter" }) {
            return easter
        }
        let list = regular
        let day = dayNumber(date)
        guard let slot = slotMinutes, slot > 0 else {
            return list[((day * 7) % list.count + list.count) % list.count]
        }
        let minutes = Int(date.timeIntervalSince1970 / 60)
        let n = minutes / slot
        return list[((n * 5 + day) % list.count + list.count) % list.count]
    }

    static func dayNumber(_ date: Date) -> Int {
        let cal = Calendar.current
        let start = cal.date(from: DateComponents(year: 2024, month: 1, day: 1)) ?? Date(timeIntervalSince1970: 0)
        return cal.dateComponents([.day], from: cal.startOfDay(for: start), to: cal.startOfDay(for: date)).day ?? 0
    }
}

enum BookNames {
    static let de = ["1. Mose", "2. Mose", "3. Mose", "4. Mose", "5. Mose", "Josua", "Richter", "Rut", "1. Samuel",
                     "2. Samuel", "1. Könige", "2. Könige", "1. Chronik", "2. Chronik", "Esra", "Nehemia", "Ester",
                     "Hiob", "Psalm", "Sprüche", "Prediger", "Hoheslied", "Jesaja", "Jeremia", "Klagelieder",
                     "Hesekiel", "Daniel", "Hosea", "Joel", "Amos", "Obadja", "Jona", "Micha", "Nahum", "Habakuk",
                     "Zefanja", "Haggai", "Sacharja", "Maleachi", "Matthäus", "Markus", "Lukas", "Johannes",
                     "Apostelgeschichte", "Römer", "1. Korinther", "2. Korinther", "Galater", "Epheser", "Philipper",
                     "Kolosser", "1. Thessalonicher", "2. Thessalonicher", "1. Timotheus", "2. Timotheus", "Titus",
                     "Philemon", "Hebräer", "Jakobus", "1. Petrus", "2. Petrus", "1. Johannes", "2. Johannes",
                     "3. Johannes", "Judas", "Offenbarung"]
    static let deShort = ["1Mo", "2Mo", "3Mo", "4Mo", "5Mo", "Jos", "Ri", "Rut", "1Sam", "2Sam", "1Kön", "2Kön",
                          "1Chr", "2Chr", "Esr", "Neh", "Est", "Hiob", "Ps", "Spr", "Pred", "Hld", "Jes", "Jer",
                          "Klgl", "Hes", "Dan", "Hos", "Joel", "Am", "Obd", "Jona", "Mi", "Nah", "Hab", "Zef", "Hag",
                          "Sach", "Mal", "Mt", "Mk", "Lk", "Joh", "Apg", "Röm", "1Kor", "2Kor", "Gal", "Eph", "Phil",
                          "Kol", "1Thess", "2Thess", "1Tim", "2Tim", "Tit", "Phlm", "Hebr", "Jak", "1Petr", "2Petr",
                          "1Joh", "2Joh", "3Joh", "Jud", "Offb"]
    static let en = ["Genesis", "Exodus", "Leviticus", "Numbers", "Deuteronomy", "Joshua", "Judges", "Ruth",
                     "1 Samuel", "2 Samuel", "1 Kings", "2 Kings", "1 Chronicles", "2 Chronicles", "Ezra", "Nehemiah",
                     "Esther", "Job", "Psalm", "Proverbs", "Ecclesiastes", "Song of Solomon", "Isaiah", "Jeremiah",
                     "Lamentations", "Ezekiel", "Daniel", "Hosea", "Joel", "Amos", "Obadiah", "Jonah", "Micah",
                     "Nahum", "Habakkuk", "Zephaniah", "Haggai", "Zechariah", "Malachi", "Matthew", "Mark", "Luke",
                     "John", "Acts", "Romans", "1 Corinthians", "2 Corinthians", "Galatians", "Ephesians",
                     "Philippians", "Colossians", "1 Thessalonians", "2 Thessalonians", "1 Timothy", "2 Timothy",
                     "Titus", "Philemon", "Hebrews", "James", "1 Peter", "2 Peter", "1 John", "2 John", "3 John",
                     "Jude", "Revelation"]
    static let enShort = ["Gen", "Ex", "Lev", "Num", "Deut", "Josh", "Judg", "Ruth", "1Sam", "2Sam", "1Kgs", "2Kgs",
                          "1Chr", "2Chr", "Ezra", "Neh", "Esth", "Job", "Ps", "Prov", "Eccl", "Song", "Isa", "Jer",
                          "Lam", "Ezek", "Dan", "Hos", "Joel", "Amos", "Obad", "Jonah", "Mic", "Nah", "Hab", "Zeph",
                          "Hag", "Zech", "Mal", "Matt", "Mark", "Luke", "John", "Acts", "Rom", "1Cor", "2Cor", "Gal",
                          "Eph", "Phil", "Col", "1Thess", "2Thess", "1Tim", "2Tim", "Titus", "Phlm", "Heb", "Jas",
                          "1Pet", "2Pet", "1John", "2John", "3John", "Jude", "Rev"]

    static func name(_ book: Int, en: Bool, short: Bool = false) -> String {
        let i = max(0, min(65, book - 1))
        if short { return en ? enShort[i] : deShort[i] }
        return en ? self.en[i] : de[i]
    }
}
