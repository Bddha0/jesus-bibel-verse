import WidgetKit
import SwiftUI

// Komplikationen für die Apple Watch: Tagesvers, Spruch, Aufgaben, Kirchenjahr
struct WEntry: TimelineEntry { let date: Date }

struct WProvider: TimelineProvider {
    func placeholder(in context: Context) -> WEntry { WEntry(date: Date()) }
    func getSnapshot(in context: Context, completion: @escaping (WEntry) -> Void) { completion(WEntry(date: Date())) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<WEntry>) -> Void) {
        let cal = Calendar.current, start = cal.startOfDay(for: Date())
        let l = [WEntry(date: Date())] + (1..<4).compactMap { cal.date(byAdding: .day, value: $0, to: start) }.map { WEntry(date: $0) }
        completion(Timeline(entries: l, policy: .atEnd))
    }
}

enum WKind { case verse, saying, tasks, church }

struct WView: View {
    let entry: WEntry
    let kind: WKind
    @Environment(\.widgetFamily) private var family
    private var en: Bool { !(Locale.preferredLanguages.first ?? "de").hasPrefix("de") }
    private var content: (title: String, text: String, icon: String) {
        switch kind {
        case .verse: let v = VerseStore.verse(for: entry.date); return (v.reference(en), v.shortForm(en, max: 80), "book")
        case .saying: let s = Sayings.ofTheDay(entry.date); return (s.by(en), s.text(en), "quote.opening")
        case .tasks: let l = GrowTasks.today(entry.date); return (en ? "Today’s tasks" : "Aufgaben heute", l.map { $0.title(en) }.joined(separator: "\n"), "checklist")
        case .church: return (ChurchCalendar.season(for: entry.date).name(en), ChurchCalendar.events(on: entry.date).first?.title(en) ?? (en ? "Church year" : "Kirchenjahr"), "cross")
        }
    }
    var body: some View {
        let c = content
        Group {
            switch family {
            case .accessoryInline: Text(c.title)
            case .accessoryCircular: ZStack { AccessoryWidgetBackground(); Image(systemName: c.icon).font(.title2) }
            case .accessoryCorner: Image(systemName: c.icon).font(.title2).widgetLabel(c.title)
            default:
                VStack(alignment: .leading, spacing: 1) {
                    Text(c.title).font(.system(size: 12, weight: .bold)).foregroundStyle(Theme.gold).lineLimit(1).widgetAccentable()
                    Text(c.text).font(.system(size: 13)).lineLimit(3).minimumScaleFactor(0.7)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .containerBackground(for: .widget) { Color.clear }
    }
}

private let families: [WidgetFamily] = [.accessoryRectangular, .accessoryInline, .accessoryCircular, .accessoryCorner]

struct WVerse: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "WatchVers", provider: WProvider()) { WView(entry: $0, kind: .verse) }
            .configurationDisplayName("Tagesvers").description("Der Vers des Tages.").supportedFamilies(families)
    }
}
struct WSaying: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "WatchSpruch", provider: WProvider()) { WView(entry: $0, kind: .saying) }
            .configurationDisplayName("Spruch").description("Jeden Tag ein Spruch.").supportedFamilies(families)
    }
}
struct WTasks: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "WatchAufgaben", provider: WProvider()) { WView(entry: $0, kind: .tasks) }
            .configurationDisplayName("Aufgaben").description("Deine drei Aufgaben.").supportedFamilies(families)
    }
}
struct WChurch: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "WatchKirchenjahr", provider: WProvider()) { WView(entry: $0, kind: .church) }
            .configurationDisplayName("Kirchenjahr").description("Kirchenzeit und Feste.").supportedFamilies(families)
    }
}

@main
struct WatchWidgets: WidgetBundle {
    var body: some Widget { WVerse(); WSaying(); WTasks(); WChurch() }
}
