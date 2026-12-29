import WidgetKit
import SwiftUI
import AppIntents
import UIKit

// MARK: - Weitere Widgets: Kalender, Aufgaben, Rang, Lieblingsspruch, Bibelvers der Stunde, Bild

struct StyleConfig: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Aussehen"
    @Parameter(title: "Farbstil", default: .nacht) var style: WidgetStyle
    @Parameter(title: "Sprache", default: .de) var language: VerseLanguage
}

struct RankConfig: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Mein Rang"
    static var description = IntentDescription("Automatisch = der Rang kommt aus der App.")
    @Parameter(title: "Automatisch aus der App", default: true) var auto: Bool
    @Parameter(title: "Mein Rang (von Hand)", default: 1, inclusiveRange: (1, 40)) var rank: Int
    @Parameter(title: "Farbstil", default: .gold) var style: WidgetStyle
    @Parameter(title: "Sprache", default: .de) var language: VerseLanguage
}

/// Spruch zum Auswählen in den Widget-Einstellungen
struct SayingEntity: AppEntity {
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Spruch"
    static var defaultQuery = SayingQuery()
    let id: String
    let text: String
    let source: String
    var displayRepresentation: DisplayRepresentation { DisplayRepresentation(title: "\(text)", subtitle: "\(source)") }
    init(_ s: Saying) { id = s.id; text = s.de; source = s.author }
}
struct SayingQuery: EntityStringQuery {
    func entities(for ids: [String]) async throws -> [SayingEntity] { Sayings.all.filter { ids.contains($0.id) }.map(SayingEntity.init) }
    func entities(matching q: String) async throws -> [SayingEntity] {
        Sayings.all.filter { $0.de.localizedCaseInsensitiveContains(q) || $0.en.localizedCaseInsensitiveContains(q) || $0.author.localizedCaseInsensitiveContains(q) }.prefix(60).map(SayingEntity.init)
    }
    func suggestedEntities() async throws -> [SayingEntity] { Sayings.all.map(SayingEntity.init) }
}
struct FavConfig: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Lieblingsspruch"
    @Parameter(title: "Spruch") var saying: SayingEntity?
    @Parameter(title: "Farbstil", default: .lavendel) var style: WidgetStyle
    @Parameter(title: "Sprache", default: .de) var language: VerseLanguage
}

/// Gemälde zum Auswählen (gemeinfrei, Wikimedia Commons)
struct Painting: Decodable { let id: String; let de: String; let en: String; let a: String; let u: String; let w: Int?
    static let all: [Painting] = {
        guard let url = Bundle.main.url(forResource: "paintings_extra", withExtension: "json"), let d = try? Data(contentsOf: url) else { return [] }
        return (try? JSONDecoder().decode([Painting].self, from: d)) ?? []
    }()
    /// Verkleinertes Bild – Widgets haben wenig Speicher
    var small: URL? {
        if (w ?? 2000) <= 960 { return URL(string: u) }
        if u.contains("/thumb/") { return URL(string: u.replacingOccurrences(of: #"/\d+px-"#, with: "/960px-", options: .regularExpression)) }
        guard let r = u.range(of: "/commons/") else { return nil }
        let path = String(u[r.upperBound...]), name = path.split(separator: "/").last.map(String.init) ?? ""
        return URL(string: "https://upload.wikimedia.org/wikipedia/commons/thumb/\(path)/960px-\(name)")
    }
}
struct PaintingEntity: AppEntity {
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Gemälde"
    static var defaultQuery = PaintingQuery()
    let id: String
    let name: String
    let artist: String
    var displayRepresentation: DisplayRepresentation { DisplayRepresentation(title: "\(name)", subtitle: "\(artist)") }
    init(_ p: Painting) { id = p.id; name = p.de; artist = p.a }
}
struct PaintingQuery: EntityStringQuery {
    func entities(for ids: [String]) async throws -> [PaintingEntity] { Painting.all.filter { ids.contains($0.id) }.map(PaintingEntity.init) }
    func entities(matching q: String) async throws -> [PaintingEntity] { Painting.all.filter { $0.de.localizedCaseInsensitiveContains(q) || $0.en.localizedCaseInsensitiveContains(q) || $0.a.localizedCaseInsensitiveContains(q) }.map(PaintingEntity.init) }
    func suggestedEntities() async throws -> [PaintingEntity] { Painting.all.map(PaintingEntity.init) }
}
struct PictureConfig: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Bild mit Vers"
    static var description = IntentDescription("Leer lassen = jeden Tag ein anderes Gemälde.")
    @Parameter(title: "Gemälde") var painting: PaintingEntity?
    @Parameter(title: "Vers zeigen", default: true) var showVerse: Bool
    @Parameter(title: "Sprache", default: .de) var language: VerseLanguage
}

// MARK: - Zeitplan

struct DayEntry: TimelineEntry {
    let date: Date
    var style: WidgetStyleColors = .nacht
    var en = false
    var rank = 1
    /// Stand aus der App (nil = kein gemeinsamer Speicher)
    var app: AppData? = nil
    /// Automatisch gewählt, aber noch nichts von der App bekommen
    var waiting = false
    var candles = 0
    var saying: Saying? = nil
    var image: UIImage? = nil
    var showVerse = true
}

/// Einträge für heute und die nächsten Tage (jeweils ab Mitternacht)
private func dayDates(_ n: Int = 4) -> [Date] {
    let cal = Calendar.current, now = Date(), start = cal.startOfDay(for: now)
    return [now] + (1..<n).compactMap { cal.date(byAdding: .day, value: $0, to: start) }
}

struct StyleProvider: AppIntentTimelineProvider {
    var hourly = false
    func placeholder(in context: Context) -> DayEntry { DayEntry(date: Date()) }
    func snapshot(for c: StyleConfig, in context: Context) async -> DayEntry { DayEntry(date: Date(), style: c.style.colors, en: c.language == .en) }
    func timeline(for c: StyleConfig, in context: Context) async -> Timeline<DayEntry> {
        await Bridge.pull()
        var dates = dayDates()
        if hourly {
            let now = Date(), hour = Date(timeIntervalSince1970: (now.timeIntervalSince1970 / 3600).rounded(.down) * 3600)
            dates = [now] + (1..<24).map { hour.addingTimeInterval(Double($0) * 3600) }
        }
        return Timeline(entries: dates.map { DayEntry(date: $0, style: c.style.colors, en: c.language == .en) }, policy: .atEnd)
    }
}
struct RankProvider: AppIntentTimelineProvider {
    private func entry(_ c: RankConfig) -> DayEntry { let a = c.auto ? Bridge.load() : nil; return DayEntry(date: Date(), style: c.style.colors, en: c.language == .en, rank: min(40, max(1, a?.level ?? c.rank)), app: a, waiting: c.auto && a == nil) }
    func placeholder(in context: Context) -> DayEntry { DayEntry(date: Date(), style: .gold) }
    func snapshot(for c: RankConfig, in context: Context) async -> DayEntry { if c.auto { await Bridge.pull() }; return entry(c) }
    func timeline(for c: RankConfig, in context: Context) async -> Timeline<DayEntry> { if c.auto { await Bridge.pull() }; return Timeline(entries: [entry(c)], policy: .after(Date().addingTimeInterval(1800))) }
}
struct FavProvider: AppIntentTimelineProvider {
    private func entry(_ c: FavConfig, _ d: Date) -> DayEntry {
        DayEntry(date: d, style: c.style.colors, en: c.language == .en, saying: Sayings.all.first { $0.id == c.saying?.id } ?? Sayings.ofTheDay(d))
    }
    func placeholder(in context: Context) -> DayEntry { DayEntry(date: Date(), style: .lavendel, saying: Sayings.all.first) }
    func snapshot(for c: FavConfig, in context: Context) async -> DayEntry { entry(c, Date()) }
    func timeline(for c: FavConfig, in context: Context) async -> Timeline<DayEntry> { Timeline(entries: dayDates().map { entry(c, $0) }, policy: .atEnd) }
}
struct PictureProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> DayEntry { DayEntry(date: Date()) }
    func snapshot(for c: PictureConfig, in context: Context) async -> DayEntry { await entry(c) }
    func timeline(for c: PictureConfig, in context: Context) async -> Timeline<DayEntry> {
        let e = await entry(c)
        let next = Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: Date())) ?? Date().addingTimeInterval(86_400)
        // ohne Internet in 30 Minuten noch einmal versuchen
        return Timeline(entries: [e], policy: .after(e.image == nil ? Date().addingTimeInterval(1800) : next))
    }
    private func entry(_ c: PictureConfig) async -> DayEntry {
        let all = Painting.all, day = VerseStore.dayNumber(Date())
        let p = all.first { $0.id == c.painting?.id } ?? (all.isEmpty ? nil : all[((day * 13) % all.count + all.count) % all.count])
        var img: UIImage? = nil
        if let url = p?.small {
            var r = URLRequest(url: url, timeoutInterval: 20); r.setValue("JesusBibelVerse/3.0 (iOS Widget)", forHTTPHeaderField: "User-Agent")
            if let (d, _) = try? await URLSession.shared.data(for: r), let full = UIImage(data: d) {
                let k = min(1, 1000 / max(full.size.width, full.size.height))
                img = await full.byPreparingThumbnail(ofSize: CGSize(width: full.size.width * k, height: full.size.height * k)) ?? full
            }
        }
        return DayEntry(date: Date(), en: c.language == .en, image: img, showVerse: c.showVerse)
    }
}

// MARK: - Ansichten

struct Frame<Content: View>: View {
    let style: WidgetStyleColors
    let title: String
    var right: String? = nil
    @ViewBuilder let content: () -> Content
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 6) {
                Text(title.uppercased()).font(.system(size: 11, weight: .bold)).tracking(0.8).foregroundStyle(style.accent).lineLimit(1).minimumScaleFactor(0.8)
                if let right { Spacer(minLength: 0); Text(right).font(.system(size: 11, weight: .bold)).opacity(0.85).lineLimit(1).fixedSize() }
            }
            content()
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .containerBackground(for: .widget) { LinearGradient(colors: [style.top, style.bottom], startPoint: .topLeading, endPoint: .bottomTrailing) }
    }
}

/// Heute: Name und woran wir denken, danach die nächsten Feste
struct AgendaView: View {
    let day: ChurchDay
    let accent: Color
    var size: CGFloat = 13
    var list = 1
    var whyLines = 2
    var nextWhy = false
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(day.title).font(.system(size: size, weight: .bold)).foregroundStyle(accent).lineLimit(2).minimumScaleFactor(0.85)
            if whyLines > 0 { Text(day.why).font(.system(size: size)).opacity(0.92).lineLimit(whyLines).minimumScaleFactor(0.85) }
            ForEach(Array(day.next.prefix(list).enumerated()), id: \.offset) { i, n in
                (Text(n.when + ": ").foregroundColor(.white.opacity(0.7)) + Text(n.title).bold())
                    .font(.system(size: size)).lineLimit(1).minimumScaleFactor(0.8).padding(.top, i == 0 ? 3 : 0)
                if nextWhy && i == 0 { Text(n.why).font(.system(size: size)).opacity(0.75).lineLimit(2) }
            }
        }
    }
}

struct MonthGrid: View {
    let date: Date
    let en: Bool
    let accent: Color
    var size: CGFloat = 16
    var body: some View {
        var cal = Calendar(identifier: .gregorian); cal.firstWeekday = 2
        let first = cal.date(from: cal.dateComponents([.year, .month], from: date)) ?? date
        let days = cal.range(of: .day, in: .month, for: date)?.count ?? 30
        let pad = (cal.component(.weekday, from: first) + 5) % 7, today = cal.component(.day, from: date)
        let events = ChurchCalendar.events(year: cal.component(.year, from: date)).filter { cal.isDate($0.date, equalTo: date, toGranularity: .month) && $0.kind != .history }
        let marked = Set(events.map { cal.component(.day, from: $0.date) })
        let rows = (pad + days + 6) / 7, names = Array(en ? "MTWTFSS" : "MDMDFSS").map(String.init)
        // Zeilen teilen sich die Höhe – so passt der Monat in jede Widget-Größe
        return VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(0..<7, id: \.self) { i in Text(names[i]).font(.system(size: max(9, size * 0.75), weight: .semibold)).opacity(0.62).frame(maxWidth: .infinity) }
            }
            .frame(maxHeight: .infinity)
            ForEach(0..<rows, id: \.self) { r in
                HStack(spacing: 0) {
                    ForEach(0..<7, id: \.self) { c in
                        let d = r * 7 + c - pad + 1
                        Text(d >= 1 && d <= days ? "\(d)" : " ")
                            .font(.system(size: size, weight: d == today || marked.contains(d) ? .bold : .regular)).monospacedDigit()
                            .minimumScaleFactor(0.7).lineLimit(1)
                            .foregroundStyle(d == today ? Color.black : marked.contains(d) ? accent : .white)
                            .frame(maxWidth: .infinity)
                            .background { if d == today { Circle().fill(accent).frame(width: size * 1.6, height: size * 1.6) } }
                    }
                }
                .frame(maxHeight: .infinity)
            }
        }
    }
}

struct MonthWidgetView: View {
    let entry: DayEntry
    @Environment(\.widgetFamily) private var family
    private func text(_ format: String) -> String {
        let f = DateFormatter(); f.locale = Locale(identifier: entry.en ? "en_US" : "de_DE"); f.dateFormat = format
        return f.string(from: entry.date)
    }
    var body: some View {
        let en = entry.en, day = ChurchDay(entry.date, en: en), accent = entry.style.accent, number = text("d")
        Group {
            switch family {
            case .systemSmall: // klein: heute groß, dazu das Fest
                Frame(style: entry.style, title: text("EEEE")) {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(number).font(.system(size: 44, weight: .bold, design: .serif)).lineLimit(1)
                        Text(text("LLLL")).font(.system(size: 13, weight: .medium)).opacity(0.85).lineLimit(1).minimumScaleFactor(0.7)
                    }
                    Spacer(minLength: 0)
                    AgendaView(day: day, accent: accent, size: 12, list: 1, whyLines: 2)
                }
            case .systemLarge:
                Frame(style: entry.style, title: text("LLLL yyyy")) {
                    MonthGrid(date: entry.date, en: en, accent: accent, size: 16)
                    AgendaView(day: day, accent: accent, size: 14, list: 2, whyLines: 2).padding(.top, 4)
                }
            default: // mittel: links heute, rechts der Monat
                Frame(style: entry.style, title: text("EEEE")) {
                    HStack(alignment: .top, spacing: 14) {
                        VStack(alignment: .leading, spacing: 0) {
                            HStack(alignment: .firstTextBaseline, spacing: 6) {
                                Text(number).font(.system(size: 38, weight: .bold, design: .serif)).lineLimit(1)
                                Text(text("LLLL")).font(.system(size: 13, weight: .medium)).opacity(0.85).lineLimit(1).minimumScaleFactor(0.7)
                            }
                            Spacer(minLength: 0)
                            AgendaView(day: day, accent: accent, size: 12, list: 1, whyLines: 2)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        MonthGrid(date: entry.date, en: en, accent: accent, size: 11.5).frame(width: 158).padding(.top, -14)
                    }
                }
            }
        }
        .widgetURL(URL(string: "jbv://kalender"))
    }
}

struct TasksWidgetView: View {
    let entry: DayEntry
    @Environment(\.widgetFamily) private var family
    var body: some View {
        let en = entry.en, tasks = GrowTasks.today(entry.date), a = Bridge.load(), done = a?.doneDay == Bridge.day(entry.date) ? a?.done ?? [] : []
        Group {
            if family == .accessoryRectangular {
                VStack(alignment: .leading, spacing: 1) { ForEach(tasks) { t in Label(t.title(en), systemImage: done.contains(t.id) ? "checkmark.circle.fill" : t.icon).font(.system(size: 12, weight: .semibold)).lineLimit(1) } }
                    .frame(maxWidth: .infinity, alignment: .leading).containerBackground(for: .widget) { Color.clear }
            } else {
                Frame(style: entry.style, title: en ? "Today’s tasks" : "Aufgaben heute", right: done.isEmpty ? nil : "\(done.count)/3") {
                    Spacer(minLength: 0)
                    ForEach(tasks) { t in
                        HStack(spacing: 8) {
                            Image(systemName: done.contains(t.id) ? "checkmark.circle.fill" : t.icon).font(.system(size: 12, weight: .semibold)).foregroundStyle(entry.style.accent).frame(width: 18)
                            Text(t.title(en)).font(.system(size: family == .systemSmall ? 13 : family == .systemLarge ? 20 : 15, weight: .medium)).lineLimit(family == .systemLarge ? 3 : 2).minimumScaleFactor(0.8).opacity(done.contains(t.id) ? 0.6 : 1)
                        }
                    }
                    Spacer(minLength: 0)
                }
            }
        }
        .widgetURL(URL(string: "jbv://wachsen"))
    }
}

enum RankNames {
    static let all: [[String]] = {
        guard let u = Bundle.main.url(forResource: "ranks", withExtension: "json"), let d = try? Data(contentsOf: u) else { return [] }
        return (try? JSONDecoder().decode([[String]].self, from: d)) ?? []
    }()
    /// Name und Beschreibung
    static func get(_ l: Int, _ en: Bool) -> (String, String) {
        guard l >= 1, l <= all.count, all[l - 1].count == 4 else { return (en ? "Seeker" : "Suchender", "") }
        let r = all[l - 1]; return en ? (r[1], r[3]) : (r[0], r[2])
    }
}
struct RankWidgetView: View {
    let entry: DayEntry
    @Environment(\.widgetFamily) private var family
    var body: some View {
        // Noch nichts von der App bekommen: ehrlich sagen statt „Rang 1“ zeigen
        let en = entry.en, wait = entry.waiting, next = RankNames.get(entry.rank + 1, en).0
        let open: (String, String) = en ? ("Open the app", "Your rank then appears here by itself.") : ("App öffnen", "Dann erscheint hier dein Rang von allein.")
        let r: (String, String) = wait ? open : RankNames.get(entry.rank, en)
        let count: String = en ? "Rank \(entry.rank) of 40" : "Rang \(entry.rank) von 40"
        let head: String = wait ? (en ? "My rank" : "Mein Rang") : count
        Group {
            switch family {
            case .accessoryCircular:
                Gauge(value: wait ? 0 : Double(entry.rank), in: 0...40) { CrossIcon(size: 12) } currentValueLabel: { Text(wait ? "?" : "\(entry.rank)") }
                    .gaugeStyle(.accessoryCircular).containerBackground(for: .widget) { Color.clear }
            case .accessoryRectangular:
                VStack(alignment: .leading, spacing: 1) { Text(head).font(.system(size: 11)).opacity(0.75); Text(r.0).font(.system(size: 16, weight: .bold)).lineLimit(1).minimumScaleFactor(0.7); ProgressView(value: wait ? 0 : Double(entry.rank), total: 40) }
                    .containerBackground(for: .widget) { Color.clear }
            default:
                Frame(style: entry.style, title: head) {
                    Text(r.0).font(.system(size: family == .systemSmall ? 21 : family == .systemLarge ? 40 : 27, weight: .semibold, design: .serif)).lineLimit(2).minimumScaleFactor(0.6)
                    Text(r.1).font(.system(size: family == .systemLarge ? 18 : 13)).opacity(0.8).lineLimit(family == .systemLarge ? 4 : 2)
                    Spacer(minLength: 0)
                    ProgressView(value: entry.app.map { min(1, max(0, $0.progress)) } ?? (wait ? 0 : Double(entry.rank) / 40)).tint(entry.style.accent)
                    if let a = entry.app {
                        let live = [Bridge.day(Date()), Bridge.day(Date().addingTimeInterval(-86_400))].contains(a.streakDay)
                        HStack { Text("🌱 " + a.xp.formatted(.number.locale(Locale(identifier: en ? "en_US" : "de_DE"))) + (family == .systemSmall ? "" : en ? " seeds in total" : " Senfkörner insgesamt")); Spacer(minLength: 4); Text("🔥 \(live ? a.streak : 0)") }.font(.system(size: 11, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.8)
                    }
                    else if !wait && entry.rank < 40 && family != .systemSmall { Text((en ? "Next: " : "Als Nächstes: ") + next).font(.system(size: 11)).opacity(0.75).lineLimit(1) }
                }
            }
        }
        .widgetURL(URL(string: "jbv://wachsen"))
    }
}

struct QuoteWidgetView: View {
    let entry: DayEntry
    let title: (String, String)
    var hourly = false
    @Environment(\.widgetFamily) private var family
    var body: some View {
        let en = entry.en, l = Sayings.verses
        let h = Int(entry.date.timeIntervalSince1970 / 3600)
        let s = entry.saying ?? (hourly && !l.isEmpty ? l[(h &* 37) % l.count] : Sayings.ofTheDay(entry.date))
        Group {
            if family == .accessoryRectangular {
                Text(s.text(en)).font(.system(size: 13, weight: .semibold)).minimumScaleFactor(0.6).lineLimit(4).frame(maxWidth: .infinity, alignment: .leading).containerBackground(for: .widget) { Color.clear }
            } else {
                Frame(style: entry.style, title: en ? title.1 : title.0) {
                    Text(s.text(en)).font(.system(size: family == .systemSmall ? 16 : family == .systemLarge ? 26 : 19, design: .serif)).minimumScaleFactor(0.45)
                    Spacer(minLength: 0)
                    Text(s.by(en)).font(.system(size: 11, weight: .medium)).opacity(0.75).lineLimit(1)
                }
            }
        }
        .widgetURL(URL(string: hourly ? "jbv://bibel" : "jbv://heute"))
    }
}

struct PictureWidgetView: View {
    let entry: DayEntry
    @Environment(\.widgetFamily) private var family
    var body: some View {
        let v = VerseStore.verse(for: entry.date)
        VStack(alignment: .leading, spacing: 3) {
            Spacer(minLength: 0)
            if entry.showVerse {
                Text(v.shortForm(entry.en, max: 90)).font(.system(size: family == .systemLarge ? 24 : 16, weight: .medium, design: .serif)).minimumScaleFactor(0.6).lineLimit(4)
                Text(v.reference(entry.en)).font(.system(size: 11, weight: .semibold)).foregroundStyle(Color(hex: 0xF6D49C)).lineLimit(1)
            }
        }
        .foregroundStyle(.white).shadow(color: .black.opacity(0.6), radius: 4)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .containerBackground(for: .widget) {
            ZStack {
                LinearGradient(colors: [Color(hex: 0x2A3554), Color(hex: 0x151B2A)], startPoint: .top, endPoint: .bottom)
                if let i = entry.image { Image(uiImage: i).resizable().scaledToFill() }
                if entry.showVerse { LinearGradient(colors: [.clear, .black.opacity(0.75)], startPoint: .center, endPoint: .bottom) }
            }
        }
    }
}

// MARK: - Uhr mit Vers und Tagesblatt

/// Ein Eintrag je Minute, damit die Uhr stimmt – alle drei Stunden plant iOS neu
struct ClockProvider: AppIntentTimelineProvider {
    private func entry(_ c: StyleConfig, _ d: Date) -> DayEntry { DayEntry(date: d, style: c.style.colors, en: c.language == .en) }
    func placeholder(in context: Context) -> DayEntry { DayEntry(date: Date()) }
    func snapshot(for c: StyleConfig, in context: Context) async -> DayEntry { entry(c, Date()) }
    func timeline(for c: StyleConfig, in context: Context) async -> Timeline<DayEntry> {
        let now = Date(), minute = Date(timeIntervalSince1970: (now.timeIntervalSince1970 / 60).rounded(.down) * 60)
        return Timeline(entries: [entry(c, now)] + (1..<180).map { entry(c, minute.addingTimeInterval(Double($0) * 60)) }, policy: .atEnd)
    }
}

struct ClockWidgetView: View {
    let entry: DayEntry
    @Environment(\.widgetFamily) private var family
    private func text(_ format: String) -> String {
        let f = DateFormatter(); f.locale = Locale(identifier: entry.en ? "en_US" : "de_DE"); f.dateFormat = format
        return f.string(from: entry.date)
    }
    var body: some View {
        let en = entry.en, small = family == .systemSmall, large = family == .systemLarge
        let v = VerseStore.verse(for: entry.date)
        let day = small ? text(en ? "EEE, MMM d" : "EEE, d. MMM") : text(en ? "EEEE, MMMM d" : "EEEE, d. MMMM")
        VStack(spacing: large ? 6 : 1) {
            Text(text(en ? "h:mm" : "HH:mm")).font(.system(size: small ? 46 : large ? 104 : 58, weight: .bold)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
            Text(day).font(.system(size: small ? 12.5 : large ? 18 : 14, weight: .bold)).foregroundStyle(entry.style.accent).lineLimit(1).minimumScaleFactor(0.7)
            Spacer(minLength: 2)
            Text(large ? v.text(en) : v.shortForm(en, max: small ? 60 : 95)).font(.system(size: small ? 13 : large ? 22 : 15, design: .serif)).multilineTextAlignment(.center).lineLimit(large ? 7 : small ? 3 : 2).minimumScaleFactor(0.75)
            if !small { Text(v.reference(en)).font(.system(size: large ? 14 : 11)).opacity(0.8).lineLimit(1) }
            Spacer(minLength: 0)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(for: .widget) { LinearGradient(colors: [entry.style.top, entry.style.bottom], startPoint: .topLeading, endPoint: .bottomTrailing) }
        .widgetURL(URL(string: "jbv://heute"))
    }
}

struct DaySheetView: View {
    let entry: DayEntry
    @Environment(\.widgetFamily) private var family
    private func text(_ format: String) -> String {
        let f = DateFormatter(); f.locale = Locale(identifier: entry.en ? "en_US" : "de_DE"); f.dateFormat = format
        return f.string(from: entry.date)
    }
    var body: some View {
        let en = entry.en, number = text("d"), accent = entry.style.accent
        Group {
            switch family {
            case .accessoryInline: Text(text(en ? "EEE, MMM d" : "EEE, d. MMM")).containerBackground(for: .widget) { Color.clear }
            case .accessoryCircular:
                ZStack { AccessoryWidgetBackground(); VStack(spacing: -2) { Text(text("EEE").replacingOccurrences(of: ".", with: "").uppercased()).font(.system(size: 11, weight: .bold)); Text(number).font(.system(size: 26, weight: .bold)) } }
                    .containerBackground(for: .widget) { Color.clear }
            case .accessoryRectangular:
                HStack(spacing: 8) {
                    Text(number).font(.system(size: 40, weight: .bold)).lineLimit(1)
                    VStack(alignment: .leading, spacing: 0) { Text(text("EEEE")).font(.system(size: 15, weight: .bold)); Text(text("LLLL")).font(.system(size: 12)) }
                    Spacer(minLength: 0)
                }
                .containerBackground(for: .widget) { Color.clear }
            default:
                let small = family == .systemSmall, large = family == .systemLarge
                VStack(spacing: 0) {
                    HStack { Text(text("EEEE")); if !small { Spacer() } }
                        .font(.system(size: small ? 17 : large ? 26 : 19, weight: .bold)).foregroundStyle(.black.opacity(0.85)).lineLimit(1).minimumScaleFactor(0.7)
                        .padding(.horizontal, 16).padding(.vertical, small ? 8 : 9).frame(maxWidth: .infinity).background(accent)
                    if small {
                        Spacer(minLength: 0)
                        Text(number).font(.system(size: 74, weight: .bold, design: .serif)).lineLimit(1).minimumScaleFactor(0.6)
                        Spacer(minLength: 0)
                        Text(text("LLLL")).font(.system(size: 12, weight: .semibold)).opacity(0.88).lineLimit(1).minimumScaleFactor(0.7).padding(.horizontal, 8).padding(.bottom, 11)
                    } else {
                        let day = ChurchDay(entry.date, en: en)
                        let sheet = VStack(spacing: 0) { Text(number).font(.system(size: large ? 130 : 68, weight: .bold, design: .serif)).lineLimit(1).minimumScaleFactor(0.6); Text(text("LLLL")).font(.system(size: large ? 20 : 13, weight: .semibold)).opacity(0.88) }
                        if large { VStack(alignment: .leading, spacing: 8) { sheet.frame(maxWidth: .infinity); AgendaView(day: day, accent: accent, size: 16, list: 2, whyLines: 3) }.padding(16).frame(maxHeight: .infinity) }
                        else { HStack(spacing: 16) { sheet; AgendaView(day: day, accent: accent, size: 13.5, list: 1, whyLines: 2); Spacer(minLength: 0) }.padding(.horizontal, 16).frame(maxHeight: .infinity) }
                    }
                }
                .foregroundStyle(.white)
                .containerBackground(for: .widget) { LinearGradient(colors: [entry.style.top, entry.style.bottom], startPoint: .topLeading, endPoint: .bottomTrailing) }
            }
        }
        .widgetURL(URL(string: "jbv://kalender"))
    }
}

struct ClockWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "UhrWidget", intent: StyleConfig.self, provider: ClockProvider()) { ClockWidgetView(entry: $0) }
            .configurationDisplayName("Uhr mit Vers").description("Große Uhr, Datum und der Vers des Tages.").supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
struct DaySheetWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "TagesblattWidget", intent: StyleConfig.self, provider: StyleProvider()) { DaySheetView(entry: $0) }
            .configurationDisplayName("Tagesblatt").description("Zahl und Wochentag.").supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryInline, .accessoryCircular, .accessoryRectangular])
            .contentMarginsDisabled()
    }
}
// MARK: - Wetter (Open-Meteo: frei, ohne Konto und Schlüssel)

struct WeatherConfig: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Wetter"
    static var description = IntentDescription("Gib deinen Ort ein. Dein genauer Standort wird nicht abgefragt.")
    @Parameter(title: "Ort oder Postleitzahl") var city: String?
    @Parameter(title: "Farbstil", default: .ozean) var style: WidgetStyle
    @Parameter(title: "Sprache", default: .de) var language: VerseLanguage
}

struct WeatherData: Codable {
    struct Day: Codable { let date: String; let code: Int; let high: Double; let low: Double; let rain: Int }
    let query: String
    let city: String
    let at: Date
    let temp: Double
    let code: Int
    let isDay: Bool
    let days: [Day]

    private struct Places: Decodable { struct P: Decodable { let name: String; let latitude: Double; let longitude: Double }; let results: [P]? }
    private struct Answer: Decodable {
        struct Now: Decodable { let temperature_2m: Double; let weather_code: Int; let is_day: Int? }
        struct Daily: Decodable { let time: [String]; let weather_code: [Int?]; let temperature_2m_max: [Double?]; let temperature_2m_min: [Double?]; let precipitation_probability_max: [Int?]? }
        let current: Now
        let daily: Daily
    }
    private static func get<T: Decodable>(_ base: String, _ q: [String: String]) async throws -> T {
        var c = URLComponents(string: base)!
        c.queryItems = q.map { URLQueryItem(name: $0.key, value: $0.value) }
        let (d, _) = try await URLSession.shared.data(for: URLRequest(url: c.url!, timeoutInterval: 12))
        return try JSONDecoder().decode(T.self, from: d)
    }
    static func load(_ query: String, en: Bool) async throws -> WeatherData? {
        let found: Places = try await get("https://geocoding-api.open-meteo.com/v1/search", ["name": query, "count": "1", "language": en ? "en" : "de", "format": "json"])
        guard let p = found.results?.first else { return nil }
        let lat = String(format: "%.2f", locale: Locale(identifier: "en_US_POSIX"), p.latitude), lon = String(format: "%.2f", locale: Locale(identifier: "en_US_POSIX"), p.longitude)
        let a: Answer = try await get("https://api.open-meteo.com/v1/forecast", ["latitude": lat, "longitude": lon, "current": "temperature_2m,weather_code,is_day",
            "daily": "weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max", "timezone": "auto", "forecast_days": "7"])
        func at<V>(_ l: [V?]?, _ i: Int) -> V? { guard let l, i < l.count else { return nil }; return l[i] }
        let days = a.daily.time.enumerated().map { i, t in
            Day(date: t, code: at(a.daily.weather_code, i) ?? 3, high: at(a.daily.temperature_2m_max, i) ?? 0, low: at(a.daily.temperature_2m_min, i) ?? 0, rain: at(a.daily.precipitation_probability_max, i) ?? 0)
        }
        return WeatherData(query: query, city: p.name, at: Date(), temp: a.current.temperature_2m, code: a.current.weather_code, isDay: a.current.is_day != 0, days: days)
    }
    // Letzter Stand, falls gerade kein Internet da ist
    static func saved(_ query: String) -> WeatherData? { UserDefaults.standard.data(forKey: "weather." + query).flatMap { try? JSONDecoder().decode(WeatherData.self, from: $0) } }
    func save() { if let d = try? JSONEncoder().encode(self) { UserDefaults.standard.set(d, forKey: "weather." + query) } }

    /// Symbol und Name zum WMO-Code
    static func sky(_ c: Int, day: Bool = true, en: Bool) -> (icon: String, name: String) {
        switch c {
        case 0: return (day ? "sun.max.fill" : "moon.stars.fill", en ? "Clear" : "Klar")
        case 1: return (day ? "sun.max.fill" : "moon.fill", en ? "Mostly clear" : "Meist klar")
        case 2: return (day ? "cloud.sun.fill" : "cloud.moon.fill", en ? "Partly cloudy" : "Teils bewölkt")
        case 45, 48: return ("cloud.fog.fill", en ? "Fog" : "Nebel")
        case 51...57: return ("cloud.drizzle.fill", en ? "Drizzle" : "Nieselregen")
        case 61...67: return ("cloud.rain.fill", en ? "Rain" : "Regen")
        case 71...77: return ("cloud.snow.fill", en ? "Snow" : "Schnee")
        case 80...82: return ("cloud.heavyrain.fill", en ? "Showers" : "Schauer")
        case 85, 86: return ("cloud.snow.fill", en ? "Snow showers" : "Schneeschauer")
        case 95...: return ("cloud.bolt.rain.fill", en ? "Thunderstorm" : "Gewitter")
        default: return ("cloud.fill", en ? "Overcast" : "Bedeckt")
        }
    }
    static func deg(_ t: Double) -> String { let r = Int(t.rounded()); return "\(r)°" }
}

struct WeatherEntry: TimelineEntry {
    let date: Date
    var style: WidgetStyleColors = .ozean
    var en = false
    var city: String? = nil
    var data: WeatherData? = nil
}

struct WeatherProvider: AppIntentTimelineProvider {
    private func query(_ c: WeatherConfig) -> String? { let q = c.city?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""; return q.count >= 2 ? q : nil }
    private func entry(_ c: WeatherConfig) async -> WeatherEntry {
        let en = c.language == .en
        guard let q = query(c) else { return WeatherEntry(date: Date(), style: c.style.colors, en: en) }
        let old = WeatherData.saved(q)
        if let old, Date().timeIntervalSince(old.at) < 1800 { return WeatherEntry(date: Date(), style: c.style.colors, en: en, city: q, data: old) }
        let new = (try? await WeatherData.load(q, en: en)) ?? nil
        new?.save()
        return WeatherEntry(date: Date(), style: c.style.colors, en: en, city: q, data: new ?? old)
    }
    func placeholder(in context: Context) -> WeatherEntry { WeatherEntry(date: Date()) }
    func snapshot(for c: WeatherConfig, in context: Context) async -> WeatherEntry { await entry(c) }
    func timeline(for c: WeatherConfig, in context: Context) async -> Timeline<WeatherEntry> {
        let e = await entry(c), fresh = e.data.map { Date().timeIntervalSince($0.at) < 3600 } ?? false
        // sonst jede Stunde, ohne Internet nach 15 Minuten noch einmal
        return Timeline(entries: [e], policy: .after(Date().addingTimeInterval(fresh || e.city == nil ? 3600 : 900)))
    }
}

struct WeatherWidgetView: View {
    let entry: WeatherEntry
    @Environment(\.widgetFamily) private var family
    private func weekday(_ s: String, long: Bool) -> String {
        let i = DateFormatter(); i.locale = Locale(identifier: "en_US_POSIX"); i.dateFormat = "yyyy-MM-dd"
        guard let d = i.date(from: s) else { return "" }
        let f = DateFormatter(); f.locale = Locale(identifier: entry.en ? "en_US" : "de_DE"); f.dateFormat = long ? "EEEE" : "EEE"
        return f.string(from: d).replacingOccurrences(of: ".", with: "")
    }
    private func icon(_ name: String, _ size: CGFloat) -> some View { Image(systemName: name).symbolRenderingMode(.multicolor).font(.system(size: size)) }

    var body: some View {
        let en = entry.en
        Group {
            if let w = entry.data, let today = w.days.first {
                let sky = WeatherData.sky(w.code, day: w.isDay, en: en), temp = WeatherData.deg(w.temp), range = WeatherData.deg(today.high) + " / " + WeatherData.deg(today.low)
                switch family {
                case .accessoryInline: Label(temp + " " + sky.name, systemImage: sky.icon).containerBackground(for: .widget) { Color.clear }
                case .accessoryCircular:
                    ZStack { AccessoryWidgetBackground(); VStack(spacing: 0) { Image(systemName: sky.icon).font(.system(size: 16)); Text(temp).font(.system(size: 18, weight: .bold)) } }.containerBackground(for: .widget) { Color.clear }
                case .accessoryRectangular:
                    HStack(spacing: 8) {
                        Image(systemName: sky.icon).font(.system(size: 26))
                        VStack(alignment: .leading, spacing: 0) { Text(temp + " · " + w.city).font(.system(size: 15, weight: .bold)).lineLimit(1); Text(sky.name + " · " + range).font(.system(size: 12)).lineLimit(1).minimumScaleFactor(0.8) }
                        Spacer(minLength: 0)
                    }
                    .containerBackground(for: .widget) { Color.clear }
                default:
                    let small = family == .systemSmall, large = family == .systemLarge
                    Frame(style: entry.style, title: w.city) {
                        HStack(alignment: .center) {
                            Text(temp).font(.system(size: small ? 42 : large ? 72 : 44, weight: .bold)).lineLimit(1).minimumScaleFactor(0.6)
                            Spacer(minLength: 4)
                            icon(sky.icon, small ? 32 : large ? 58 : 36)
                        }
                        if small { Spacer(minLength: 0) }
                        Text(small ? sky.name : sky.name + " · " + range + (today.rain >= 20 ? " · ☔ \(today.rain) %" : "")).font(.system(size: large ? 17 : 13, weight: .medium)).opacity(0.92).lineLimit(1).minimumScaleFactor(0.75)
                        if small { Text(range + (today.rain >= 20 ? " · ☔ \(today.rain) %" : "")).font(.system(size: 13)).opacity(0.85).lineLimit(1).minimumScaleFactor(0.75) }
                        if !small { Spacer(minLength: 0) }
                        if large {
                            ForEach(Array(w.days.dropFirst().prefix(6).enumerated()), id: \.offset) { _, d in
                                HStack(spacing: 10) {
                                    Text(weekday(d.date, long: true)).font(.system(size: 16, weight: .semibold))
                                    Spacer()
                                    icon(WeatherData.sky(d.code, en: en).icon, 17).frame(width: 30)
                                    Text(WeatherData.deg(d.high)).font(.system(size: 16, weight: .bold)).frame(width: 38, alignment: .trailing)
                                    Text(WeatherData.deg(d.low)).font(.system(size: 16)).opacity(0.65).frame(width: 38, alignment: .trailing)
                                }
                            }
                            Text("Open-Meteo.com").font(.system(size: 9)).opacity(0.5).frame(maxWidth: .infinity, alignment: .trailing)
                        } else if !small {
                            HStack(spacing: 0) {
                                ForEach(Array(w.days.dropFirst().prefix(5).enumerated()), id: \.offset) { _, d in
                                    VStack(spacing: 3) {
                                        Text(weekday(d.date, long: false)).font(.system(size: 12, weight: .semibold)).opacity(0.75)
                                        icon(WeatherData.sky(d.code, en: en).icon, 16).frame(height: 18)
                                        Text(WeatherData.deg(d.high)).font(.system(size: 13, weight: .bold))
                                    }
                                    .frame(maxWidth: .infinity)
                                }
                            }
                        }
                    }
                }
            } else {
                Frame(style: entry.style, title: en ? "Weather" : "Wetter") {
                    Spacer(minLength: 0)
                    Text(entry.city == nil ? (en ? "Long-press → “Edit Widget” → enter your city." : "Lange drücken → „Widget bearbeiten“ → deinen Ort eingeben.")
                         : (en ? "No weather for “\(entry.city ?? "")” yet. Check the city or your connection." : "Noch kein Wetter für „\(entry.city ?? "")“. Prüfe den Ort oder das Internet."))
                        .font(.system(size: 14)).minimumScaleFactor(0.7)
                    Spacer(minLength: 0)
                }
            }
        }
    }
}

struct WeatherWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "WetterWidget", intent: WeatherConfig.self, provider: WeatherProvider()) { WeatherWidgetView(entry: $0) }
            .configurationDisplayName("Wetter").description("Wetter jetzt und die nächsten Tage für deinen Ort.").supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryInline, .accessoryCircular, .accessoryRectangular])
    }
}

// MARK: - Licht der Welt: Klickspiel direkt im Widget

struct LightCandleIntent: AppIntent {
    static var title: LocalizedStringResource = "Kerze anzünden"
    static var isDiscoverable = false
    func perform() async throws -> some IntentResult { Bridge.lightCandle(); return .result() }
}

struct CandleProvider: AppIntentTimelineProvider {
    private func entry(_ c: StyleConfig) -> DayEntry { DayEntry(date: Date(), style: c.style.colors, en: c.language == .en, candles: Bridge.candles) }
    func placeholder(in context: Context) -> DayEntry { DayEntry(date: Date(), candles: 7) }
    func snapshot(for c: StyleConfig, in context: Context) async -> DayEntry { entry(c) }
    func timeline(for c: StyleConfig, in context: Context) async -> Timeline<DayEntry> { Timeline(entries: [entry(c)], policy: .never) }
}

struct CandleWidgetView: View {
    let entry: DayEntry
    @Environment(\.widgetFamily) private var family
    var body: some View {
        let en = entry.en, n = entry.candles, large = family == .systemLarge
        Group {
            if family == .accessoryCircular {
                Button(intent: LightCandleIntent()) {
                    ZStack { AccessoryWidgetBackground(); VStack(spacing: 0) { Image(systemName: "flame.fill").font(.system(size: 20)); Text("\(n)").font(.system(size: 13, weight: .bold)).lineLimit(1).minimumScaleFactor(0.5) }.padding(4) }
                }
                .buttonStyle(.plain).containerBackground(for: .widget) { Color.clear }
            } else {
                Frame(style: entry.style, title: en ? "Light of the world" : "Licht der Welt") {
                    Button(intent: LightCandleIntent()) {
                        VStack(spacing: large ? 12 : 3) {
                            Image(systemName: "flame.fill").font(.system(size: large ? 120 : 44)).foregroundStyle(Color(hex: 0xF2C14E))
                            Text("\(n)").font(.system(size: large ? 44 : 22, weight: .bold)).contentTransition(.numericText()).lineLimit(1).minimumScaleFactor(0.5)
                            HStack(spacing: large ? 8 : 4) { ForEach(0..<10, id: \.self) { i in Circle().fill(i < n % 10 ? entry.style.accent : Color.white.opacity(0.25)).frame(width: large ? 12 : 7, height: large ? 12 : 7) } }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(en ? "Light a candle, \(n) lit" : "Kerze anzünden, \(n) angezündet")
                }
            }
        }
        .widgetURL(URL(string: "jbv://kerzen"))
    }
}

struct CandleWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "KerzenWidget", intent: StyleConfig.self, provider: CandleProvider()) { CandleWidgetView(entry: $0) }
            .configurationDisplayName("Licht der Welt").description("Klickspiel: Tippe und zünde Kerzen an.").supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryCircular])
    }
}

/// Eigene Gruppe, weil Apple höchstens zehn Widgets je Gruppe erlaubt
struct NewWidgets: WidgetBundle {
    var body: some Widget {
        ClockWidget()
        DaySheetWidget()
        WeatherWidget()
        CandleWidget()
    }
}

// MARK: - Widgets

struct MonthWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "KalenderWidget", intent: StyleConfig.self, provider: StyleProvider()) { MonthWidgetView(entry: $0) }
            .configurationDisplayName("Kalender").description("Der Tag, woran wir denken, und der ganze Monat.").supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
struct TasksWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "AufgabenWidget", intent: StyleConfig.self, provider: StyleProvider()) { TasksWidgetView(entry: $0) }
            .configurationDisplayName("Aufgaben für heute").description("Deine drei Aufgaben aus „Wachsen“.").supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryRectangular])
    }
}
struct RankWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "RangWidget", intent: RankConfig.self, provider: RankProvider()) { RankWidgetView(entry: $0) }
            .configurationDisplayName("Mein Rang").description("Dein Rang aus der App, mit Fortschritt.").supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryCircular, .accessoryRectangular])
    }
}
struct FavoriteWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "LieblingsWidget", intent: FavConfig.self, provider: FavProvider()) { QuoteWidgetView(entry: $0, title: ("Lieblingsspruch", "Favorite quote")) }
            .configurationDisplayName("Lieblingsspruch").description("Such dir aus über 500 Sprüchen deinen aus.").supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryRectangular])
    }
}
struct HourWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "BibelWidget", intent: StyleConfig.self, provider: StyleProvider(hourly: true)) { QuoteWidgetView(entry: $0, title: ("Aus der Bibel", "From the Bible"), hourly: true) }
            .configurationDisplayName("Aus der Bibel").description("Jede Stunde ein anderer Bibelvers.").supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryRectangular])
    }
}
struct PictureWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "BildWidget", intent: PictureConfig.self, provider: PictureProvider()) { PictureWidgetView(entry: $0) }
            .configurationDisplayName("Bild mit Vers").description("Echte Gemälde mit dem Vers des Tages.").supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
