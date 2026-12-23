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
    static var description = IntentDescription("Stell hier deinen Rang aus der App ein (1–40).")
    @Parameter(title: "Mein Rang", default: 1, inclusiveRange: (1, 40)) var rank: Int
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
        var dates = dayDates()
        if hourly {
            let now = Date(), hour = Date(timeIntervalSince1970: (now.timeIntervalSince1970 / 3600).rounded(.down) * 3600)
            dates = [now] + (1..<24).map { hour.addingTimeInterval(Double($0) * 3600) }
        }
        return Timeline(entries: dates.map { DayEntry(date: $0, style: c.style.colors, en: c.language == .en) }, policy: .atEnd)
    }
}
struct RankProvider: AppIntentTimelineProvider {
    private func entry(_ c: RankConfig) -> DayEntry { DayEntry(date: Date(), style: c.style.colors, en: c.language == .en, rank: c.rank) }
    func placeholder(in context: Context) -> DayEntry { DayEntry(date: Date(), style: .gold) }
    func snapshot(for c: RankConfig, in context: Context) async -> DayEntry { entry(c) }
    func timeline(for c: RankConfig, in context: Context) async -> Timeline<DayEntry> { Timeline(entries: [entry(c)], policy: .never) }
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
                let k = min(1, 800 / max(full.size.width, full.size.height))
                img = await full.byPreparingThumbnail(ofSize: CGSize(width: full.size.width * k, height: full.size.height * k)) ?? full
            }
        }
        return DayEntry(date: Date(), en: c.language == .en, image: img, showVerse: c.showVerse)
    }
}

// MARK: - Ansichten

private struct Frame<Content: View>: View {
    let style: WidgetStyleColors
    let title: String
    @ViewBuilder let content: () -> Content
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title.uppercased()).font(.system(size: 10, weight: .bold)).tracking(1).foregroundStyle(style.accent).lineLimit(1)
            content()
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .containerBackground(for: .widget) { LinearGradient(colors: [style.top, style.bottom], startPoint: .topLeading, endPoint: .bottomTrailing) }
    }
}

struct MonthWidgetView: View {
    let entry: DayEntry
    @Environment(\.widgetFamily) private var family
    var body: some View {
        var cal = Calendar(identifier: .gregorian); cal.firstWeekday = 2
        let en = entry.en, now = entry.date
        let first = cal.date(from: cal.dateComponents([.year, .month], from: now)) ?? now
        let days = cal.range(of: .day, in: .month, for: now)?.count ?? 30
        let pad = (cal.component(.weekday, from: first) + 5) % 7, today = cal.component(.day, from: now)
        let year = ChurchCalendar.events(year: cal.component(.year, from: now)).filter { cal.isDate($0.date, equalTo: now, toGranularity: .month) && ($0.kind == .fest || $0.kind == .gedenk) }
        let marked = Set(year.map { cal.component(.day, from: $0.date) })
        let big = family == .systemLarge
        let f = DateFormatter(); f.locale = Locale(identifier: en ? "en_US" : "de_DE"); f.dateFormat = "LLLL yyyy"
        let line = ChurchCalendar.events(on: now).first?.title(en) ?? ChurchCalendar.season(for: now).name(en)
        return Frame(style: entry.style, title: f.string(from: now)) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7), spacing: big ? 7 : 1) {
                ForEach(Array((en ? "MTWTFSS" : "MDMDFSS").enumerated()), id: \.offset) { _, c in Text(String(c)).font(.system(size: big ? 12 : 8.5, weight: .medium)).opacity(0.6) }
                ForEach(0..<(pad + days), id: \.self) { i in
                    let d = i - pad + 1
                    if d < 1 { Color.clear.frame(height: 1) } else {
                        Text("\(d)").font(.system(size: big ? 16 : 10, weight: d == today || marked.contains(d) ? .bold : .regular))
                            .foregroundStyle(d == today ? Color.black : marked.contains(d) ? entry.style.accent : .white)
                            .frame(width: big ? 30 : 16, height: big ? 30 : 15)
                            .background { if d == today { Circle().fill(entry.style.accent) } }
                    }
                }
            }
            if family != .systemSmall { Spacer(minLength: 0); Text(line).font(.system(size: big ? 13 : 11)).opacity(0.8).lineLimit(1) }
        }
        .widgetURL(URL(string: "jbv://kalender"))
    }
}

struct TasksWidgetView: View {
    let entry: DayEntry
    @Environment(\.widgetFamily) private var family
    var body: some View {
        let en = entry.en, tasks = GrowTasks.today(entry.date)
        Group {
            if family == .accessoryRectangular {
                VStack(alignment: .leading, spacing: 1) { ForEach(tasks) { t in Label(t.title(en), systemImage: t.icon).font(.system(size: 12, weight: .semibold)).lineLimit(1) } }
                    .frame(maxWidth: .infinity, alignment: .leading).containerBackground(for: .widget) { Color.clear }
            } else {
                Frame(style: entry.style, title: en ? "Today’s tasks" : "Aufgaben heute") {
                    Spacer(minLength: 0)
                    ForEach(tasks) { t in
                        HStack(spacing: 8) {
                            Image(systemName: t.icon).font(.system(size: 12, weight: .semibold)).foregroundStyle(entry.style.accent).frame(width: 18)
                            Text(t.title(en)).font(.system(size: family == .systemSmall ? 12 : 15, weight: .medium)).lineLimit(2).minimumScaleFactor(0.8)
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
        let en = entry.en, r = RankNames.get(entry.rank, en), next = RankNames.get(entry.rank + 1, en).0
        Group {
            switch family {
            case .accessoryCircular:
                Gauge(value: Double(entry.rank), in: 0...40) { Image(systemName: "cross.fill") } currentValueLabel: { Text("\(entry.rank)") }
                    .gaugeStyle(.accessoryCircular).containerBackground(for: .widget) { Color.clear }
            case .accessoryRectangular:
                VStack(alignment: .leading, spacing: 1) { Text(en ? "Rank \(entry.rank) of 40" : "Rang \(entry.rank) von 40").font(.system(size: 11)).opacity(0.75); Text(r.0).font(.system(size: 16, weight: .bold)).lineLimit(1).minimumScaleFactor(0.7); ProgressView(value: Double(entry.rank), total: 40) }
                    .containerBackground(for: .widget) { Color.clear }
            default:
                Frame(style: entry.style, title: en ? "Rank \(entry.rank) of 40" : "Rang \(entry.rank) von 40") {
                    Text(r.0).font(.system(size: family == .systemSmall ? 20 : 27, weight: .semibold, design: .serif)).lineLimit(2).minimumScaleFactor(0.6)
                    Text(r.1).font(.system(size: 12)).opacity(0.75).lineLimit(2)
                    Spacer(minLength: 0)
                    ProgressView(value: Double(entry.rank), total: 40).tint(entry.style.accent)
                    if entry.rank < 40 && family != .systemSmall { Text((en ? "Next: " : "Als Nächstes: ") + next).font(.system(size: 11)).opacity(0.75).lineLimit(1) }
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
    var body: some View {
        let v = VerseStore.verse(for: entry.date)
        VStack(alignment: .leading, spacing: 3) {
            Spacer(minLength: 0)
            if entry.showVerse {
                Text(v.shortForm(entry.en, max: 90)).font(.system(size: 16, weight: .medium, design: .serif)).minimumScaleFactor(0.6).lineLimit(4)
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

// MARK: - Widgets

struct MonthWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "KalenderWidget", intent: StyleConfig.self, provider: StyleProvider()) { MonthWidgetView(entry: $0) }
            .configurationDisplayName("Kalender").description("Monat mit allen christlichen Festen.").supportedFamilies([.systemSmall, .systemLarge])
    }
}
struct TasksWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "AufgabenWidget", intent: StyleConfig.self, provider: StyleProvider()) { TasksWidgetView(entry: $0) }
            .configurationDisplayName("Aufgaben für heute").description("Deine drei Aufgaben aus „Wachsen“.").supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
    }
}
struct RankWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "RangWidget", intent: RankConfig.self, provider: RankProvider()) { RankWidgetView(entry: $0) }
            .configurationDisplayName("Mein Rang").description("Lange drücken und deinen Rang einstellen.").supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular])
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
