import Foundation

/// Verszählung: Die deutsche Bibel zählt manche Kapitel anders als die englische (z. B. Überschriften der Psalmen als Vers 1).
/// Intern rechnet die App in englischer Zählung – so liegen „de“ und „elb“ vor. „sch“ liegt in deutscher Zählung vor.
enum VerseMap {
    static let table: [String: Int] = [
        "1:32": 1, "2:8": -4, "2:22": -1, "3:6": -7, "4:17": 15, "4:30": 1, "5:13": 1, "5:23": 1, "5:29": -1, "9:24": 1, "10:19": 1, "11:5": 14,
        "12:12": 1, "13:6": -15, "14:2": -1, "14:14": -1, "16:4": -6, "16:10": 1, "18:41": -8, "19:3": 1, "19:4": 1, "19:5": 1, "19:6": 1, "19:7": 1,
        "19:8": 1, "19:9": 1, "19:12": 1, "19:18": 1, "19:19": 1, "19:20": 1, "19:21": 1, "19:22": 1, "19:30": 1, "19:31": 1, "19:34": 1, "19:36": 1,
        "19:38": 1, "19:39": 1, "19:40": 1, "19:41": 1, "19:42": 1, "19:44": 1, "19:45": 1, "19:46": 1, "19:47": 1, "19:48": 1, "19:49": 1, "19:51": 2,
        "19:52": 2, "19:53": 1, "19:54": 2, "19:55": 1, "19:56": 1, "19:57": 1, "19:58": 1, "19:59": 1, "19:60": 2, "19:61": 1, "19:62": 1, "19:63": 1,
        "19:64": 1, "19:65": 1, "19:67": 1, "19:68": 1, "19:69": 1, "19:70": 1, "19:75": 1, "19:76": 1, "19:77": 1, "19:80": 1, "19:81": 1, "19:83": 1,
        "19:84": 1, "19:85": 1, "19:88": 1, "19:89": 1, "19:92": 1, "19:102": 1, "19:108": 1, "19:140": 1, "19:142": 1, "21:5": -1, "22:7": 1, "23:9": -1,
        "24:9": -1, "26:21": 5, "27:4": -3, "27:6": 1, "28:2": 2, "28:12": 1, "28:13": -1, "28:14": 1, "32:2": 1, "33:5": -1, "34:2": 1, "38:2": 4,
        "19:13": 1
    ]
    static func shift(_ b: Int, _ c: Int) -> Int { table["\(b):\(c)"] ?? 0 }
    /// Angabe wie „Psalm 34,19“ → interne Zählung
    static func canon(_ b: Int, _ c: Int, _ v: Int, en: Bool) -> Int { en ? v : max(1, v - shift(b, c)) }
    /// interne Zählung → Zeile im geladenen Text (1 = erste)
    static func row(_ source: String, _ b: Int, _ c: Int, _ v: Int) -> Int { source == "sch" ? v + shift(b, c) : v }
    /// Zeile im geladenen Text → angezeigte Versnummer
    static func label(_ source: String, _ b: Int, _ c: Int, _ row: Int) -> String {
        guard source == "de" || source == "elb" else { return "\(row)" }
        let s = shift(b, c), n = row + s
        if row == 1 && s > 0 && b == 19 { return "1–\(n)" }
        return n > 0 ? "\(n)" : "•"
    }
}

/// Bibelübersetzungen in der App
enum Tr {
    static let english = ["en", "web", "asv", "dby"]
    static let offline = ["de", "elb", "sch", "en", "web", "asv", "dby"]
    static func en(_ id: String) -> Bool { english.contains(id) }
    static func name(_ id: String) -> String {
        switch id {
        case "elb": return "Elberfelder 1905"
        case "sch": return "Schlachter 1951"
        case "en": return "King James Version"
        case "web": return "World English Bible"
        case "asv": return "American Standard 1901"
        case "dby": return "Darby 1889"
        case "lu17": return "Luther 2017"
        case "slt": return "Schlachter 2000"
        default: return "Luther 1912"
        }
    }
    static func short(_ id: String) -> String {
        ["elb": "ELB", "sch": "SCH", "en": "KJV", "web": "WEB", "asv": "ASV", "dby": "DBY", "lu17": "LU17", "slt": "SLT"][id] ?? "LU12"
    }
}
