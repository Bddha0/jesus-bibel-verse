import WidgetKit
import SwiftUI
import AppIntents

// MARK: - Einstellungen im Widget (lange drücken → Widget bearbeiten)

enum WidgetStyle: String, AppEnum {
    case nacht, gold, salbei, lavendel, rose, ozean, morgen, schwarz, hell
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Farbstil"
    static var caseDisplayRepresentations: [WidgetStyle: DisplayRepresentation] = [
        .nacht: "Nacht", .gold: "Gold", .salbei: "Salbei", .lavendel: "Lavendel",
        .rose: "Rosé", .ozean: "Ozean", .morgen: "Morgenrot", .schwarz: "Schwarz & Gold", .hell: "Pergament"
    ]
    var colors: WidgetStyleColors { WidgetStyleColors(rawValue: rawValue) ?? .nacht }
}

enum VerseInterval: String, AppEnum {
    case min15, min30, hour, hours3, threeTimes, day
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Neuer Vers"
    static var caseDisplayRepresentations: [VerseInterval: DisplayRepresentation] = [
        .min15: "Alle 15 Minuten (bei jedem Blick)", .min30: "Alle 30 Minuten", .hour: "Jede Stunde", .hours3: "Alle 3 Stunden",
        .threeTimes: "Morgens · Mittags · Abends", .day: "Einmal am Tag"
    ]
    var minutes: Int? {
        switch self {
        case .min15: return 15
        case .min30: return 30
        case .hour: return 60
        case .hours3: return 180
        case .threeTimes, .day: return nil
        }
    }
}

enum WidgetFontChoice: String, AppEnum {
    case serif, modern, rund, schreib, edel, mono
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Schrift"
    static var caseDisplayRepresentations: [WidgetFontChoice: DisplayRepresentation] = [
        .serif: "Klassisch (Serif)", .modern: "Modern", .rund: "Rund", .schreib: "Schreibschrift", .edel: "Edel (Didot)", .mono: "Schreibmaschine"
    ]
    func font(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        switch self {
        case .serif: return .system(size: size, weight: weight, design: .serif)
        case .modern: return .system(size: size, weight: weight)
        case .rund: return .system(size: size, weight: weight, design: .rounded)
        case .schreib: return .custom("SnellRoundhand-Bold", size: size * 1.05)
        case .edel: return .custom("Didot", size: size)
        case .mono: return .system(size: size * 0.9, weight: weight, design: .monospaced)
        }
    }
}

enum VerseLanguage: String, AppEnum {
    case de, en
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Sprache"
    static var caseDisplayRepresentations: [VerseLanguage: DisplayRepresentation] = [
        .de: "Deutsch (Luther 1912)", .en: "English (King James)"
    ]
}

struct VerseConfig: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Vers des Tages"
    static var description = IntentDescription("Zeigt einen Bibelvers, der sich automatisch ändert.")

    @Parameter(title: "Farbstil", default: .nacht) var style: WidgetStyle
    @Parameter(title: "Neuer Vers", default: .day) var interval: VerseInterval
    @Parameter(title: "Sprache", default: .de) var language: VerseLanguage
    @Parameter(title: "Schrift", default: .serif) var font: WidgetFontChoice
    @Parameter(title: "Eigener Vers (leer = automatisch)") var ownVerse: String?
    @Parameter(title: "Stelle zum eigenen Vers") var ownReference: String?
}

// MARK: - Zeitplan

struct VerseEntry: TimelineEntry {
    let date: Date
    let verse: DailyVerse
    let style: WidgetStyleColors
    let en: Bool
    var font: WidgetFontChoice = .serif
    var ownText: String? = nil
    var ownRef: String? = nil
}

struct VerseProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> VerseEntry {
        VerseEntry(date: Date(), verse: VerseStore.verse(for: Date()), style: .nacht, en: false)
    }

    func snapshot(for configuration: VerseConfig, in context: Context) async -> VerseEntry {
        entry(Date(), configuration)
    }

    func timeline(for configuration: VerseConfig, in context: Context) async -> Timeline<VerseEntry> {
        let now = Date()
        let cal = Calendar.current
        var entries: [VerseEntry] = []
        if let step = configuration.interval.minutes {
            // Verse im Voraus für die nächsten Stunden planen.
            let minutes = Int(now.timeIntervalSince1970 / 60)
            let slotStart = Date(timeIntervalSince1970: TimeInterval((minutes / step) * step * 60))
            let count = min(96, (24 * 60) / step)
            for i in 0..<count {
                let d = slotStart.addingTimeInterval(TimeInterval(i * step * 60))
                entries.append(entry(max(d, i == 0 ? now : d), configuration))
            }
        } else if configuration.interval == .threeTimes {
            // 7:00, 12:30 und 20:00 Uhr
            let start = cal.startOfDay(for: now)
            var times: [Date] = []
            for day in 0..<3 {
                guard let base = cal.date(byAdding: .day, value: day, to: start) else { continue }
                for m in [7 * 60, 12 * 60 + 30, 20 * 60] { times.append(base.addingTimeInterval(TimeInterval(m * 60))) }
            }
            let past = times.filter { $0 <= now }.last ?? start
            entries.append(entry(now, configuration, verseDate: past, slot: 240))
            for d in times where d > now {
                entries.append(entry(d, configuration, verseDate: d, slot: 240))
            }
        } else {
            entries.append(entry(now, configuration))
            var day = cal.startOfDay(for: now)
            for _ in 0..<3 {
                day = cal.date(byAdding: .day, value: 1, to: day) ?? day
                entries.append(entry(day, configuration))
            }
        }
        return Timeline(entries: entries, policy: .atEnd)
    }

    private func entry(_ date: Date, _ c: VerseConfig, verseDate: Date? = nil, slot: Int? = nil) -> VerseEntry {
        let own = c.ownVerse?.trimmingCharacters(in: .whitespacesAndNewlines)
        return VerseEntry(date: date,
                   verse: VerseStore.verse(for: verseDate ?? date, slotMinutes: slot ?? c.interval.minutes),
                   style: c.style.colors,
                   en: c.language == .en,
                   font: c.font,
                   ownText: (own?.isEmpty ?? true) ? nil : own,
                   ownRef: c.ownReference)
    }
}

// MARK: - Ansichten

struct VerseWidgetView: View {
    let entry: VerseEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        let v = entry.verse, en = entry.en
        switch family {
        case .accessoryInline:
            Text(v.kern(en))
                .containerBackground(for: .widget) { Color.clear }
        case .accessoryCircular:
            ZStack {
                AccessoryWidgetBackground()
                VStack(spacing: 0) {
                    Image(systemName: "cross.fill").font(.system(size: 14))
                    Text(v.reference(en, short: true)).font(.system(size: 9, weight: .semibold))
                        .minimumScaleFactor(0.6).lineLimit(1)
                }
                .padding(4)
            }
            .containerBackground(for: .widget) { Color.clear }
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 1) {
                ViewThatFits(in: .vertical) {
                    Text(v.shortForm(en, max: 75)).font(.system(size: 14, weight: .semibold))
                    Text(v.kern(en)).font(.system(size: 14, weight: .semibold))
                }
                .lineLimit(3)
                .minimumScaleFactor(0.8)
                Text(v.reference(en, short: true)).font(.system(size: 11)).opacity(0.75)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .containerBackground(for: .widget) { Color.clear }
        case .systemSmall:
            VStack(alignment: .leading) {
                Image(systemName: "cross").font(.system(size: 15, weight: .medium)).foregroundStyle(entry.style.accent)
                Spacer(minLength: 4)
                Text(entry.ownText ?? v.kern(en))
                    .font(entry.font.font(19))
                    .minimumScaleFactor(0.5)
                    .lineLimit(5)
                Text(entry.ownText != nil ? (entry.ownRef ?? "") : v.reference(en, short: true)).font(.system(size: 11)).opacity(0.7).padding(.top, 4)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .containerBackground(for: .widget) { gradient }
        case .systemLarge:
            VStack(alignment: .leading, spacing: 10) {
                eyebrow(en ? "VERSE OF THE DAY" : "VERS DES TAGES")
                Text(entry.ownText ?? v.text(en))
                    .font(entry.font.font(26))
                    .lineLimit(10)
                    .minimumScaleFactor(0.5)
                Text(entry.ownText != nil ? (entry.ownRef ?? "") : v.reference(en)).font(.system(size: 12)).opacity(0.7)
                Spacer(minLength: 0)
                Divider().overlay(.white.opacity(0.2))
                Text(churchLine(en))
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(entry.style.accent)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .containerBackground(for: .widget) { gradient }
        default:
            VStack(alignment: .leading, spacing: 6) {
                eyebrow(en ? "VERSE OF THE DAY" : "VERS DES TAGES")
                if let own = entry.ownText {
                    Text(own).font(entry.font.font(17)).lineLimit(5).minimumScaleFactor(0.5)
                } else {
                    ViewThatFits(in: .vertical) {
                        Text(v.text(en)).font(entry.font.font(16))
                        Text(v.shortForm(en, max: 120)).font(entry.font.font(17))
                        Text(v.kern(en)).font(entry.font.font(20))
                    }
                    .lineLimit(5)
                    .minimumScaleFactor(0.7)
                }
                Spacer(minLength: 0)
                Text(entry.ownText != nil ? (entry.ownRef ?? "") : v.reference(en)).font(.system(size: 11)).opacity(0.7)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .containerBackground(for: .widget) { gradient }
        }
    }

    private func churchLine(_ en: Bool) -> String {
        let d = ChurchDay(entry.date, en: en)
        return "\(d.title) – \(d.why)"
    }

    private var gradient: some View {
        LinearGradient(colors: [entry.style.top, entry.style.bottom], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    private func eyebrow(_ text: String) -> some View {
        Text(text).font(.system(size: 10.5, weight: .bold)).tracking(1.1).foregroundStyle(entry.style.accent)
    }
}

struct VerseWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "TagesversWidget", intent: VerseConfig.self, provider: VerseProvider()) { entry in
            VerseWidgetView(entry: entry)
        }
        .configurationDisplayName("Vers des Tages")
        .description("Ein Bibelvers – passt in jede Widget-Größe.")
        .supportedFamilies([.accessoryInline, .accessoryRectangular, .accessoryCircular,
                            .systemSmall, .systemMedium, .systemLarge])
    }
}

// MARK: - Kirchenjahr-Widget

struct ChurchWidgetView: View {
    let entry: DayEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        let en = entry.en, day = ChurchDay(entry.date, en: en)
        switch family {
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 1) {
                Text(day.title).font(.system(size: 14, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.8)
                Text(day.why).font(.system(size: 12)).opacity(0.8).lineLimit(2).minimumScaleFactor(0.85)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .containerBackground(for: .widget) { Color.clear }
        default:
            let small = family == .systemSmall, large = family == .systemLarge
            Frame(style: entry.style, title: en ? "Today" : "Heute") {
                Text(day.title).font(.system(size: small ? 20 : large ? 32 : 24, weight: .semibold, design: .serif)).lineLimit(2).minimumScaleFactor(0.6)
                Text(day.why).font(.system(size: small ? 13 : large ? 18 : 15)).opacity(0.9).lineLimit(large ? 5 : small ? 3 : 2).minimumScaleFactor(0.8)
                Spacer(minLength: 0)
                ForEach(Array(day.next.prefix(large ? 5 : 1).enumerated()), id: \.offset) { _, n in
                    (Text(n.when + ": ").foregroundColor(.white.opacity(0.7)) + Text(n.title).bold())
                        .font(.system(size: large ? 16 : small ? 12 : 14)).lineLimit(1).minimumScaleFactor(0.75)
                }
            }
            .widgetURL(URL(string: "jbv://kalender"))
        }
    }
}

struct ChurchWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "KirchenjahrWidget", intent: StyleConfig.self, provider: StyleProvider()) { ChurchWidgetView(entry: $0) }
            .configurationDisplayName("Kirchenjahr")
            .description("Woran wir heute denken – und was morgen kommt.")
            .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryRectangular])
    }
}

struct SayingWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "SpruchWidget", intent: StyleConfig.self, provider: StyleProvider()) { QuoteWidgetView(entry: $0, title: ("Spruch des Tages", "Quote of the day")) }
            .configurationDisplayName("Spruch des Tages")
            .description("Jeden Tag ein neuer christlicher Spruch.")
            .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryRectangular])
    }
}

@main
struct TagesversWidgets: WidgetBundle {
    var body: some Widget {
        VerseWidget()
        ChurchWidget()
        SayingWidget()
        MonthWidget()
        TasksWidget()
        RankWidget()
        FavoriteWidget()
        HourWidget()
        PictureWidget()
        NewWidgets().body
    }
}
