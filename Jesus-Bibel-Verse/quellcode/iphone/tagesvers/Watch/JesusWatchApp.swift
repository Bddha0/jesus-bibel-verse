import SwiftUI

@main
struct JesusWatchApp: App {
    var body: some Scene { WindowGroup { WatchRoot() } }
}

/// Seiten zum Drehen mit der Krone: Vers · Spruch · Aufgaben · Kalender · Gebet · Sprache
struct WatchRoot: View {
    @AppStorage("watchLang") private var lang = (Locale.preferredLanguages.first ?? "de").hasPrefix("de") ? "de" : "en"
    var body: some View {
        let en = lang != "de"
        TabView {
            TextPage(title: en ? "Today’s verse" : "Tagesvers", text: verse.text(en), source: verse.reference(en), color: 0x2A3554)
            SayingPage(en: en)
            TasksPage(en: en)
            CalendarPage(en: en)
            CandlePage(en: en)
            LanguagePage(lang: $lang)
        }
        .tabViewStyle(.verticalPage)
    }
    private var verse: DailyVerse { VerseStore.verse(for: Date()) }
}

private struct Page<Content: View>: View {
    let title: String
    var color: UInt32 = 0x2A3554
    @ViewBuilder let content: () -> Content
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text(title.uppercased()).font(.system(size: 11, weight: .bold)).tracking(1).foregroundStyle(Theme.gold)
                content()
            }
            .frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 6)
        }
        .containerBackground(LinearGradient(colors: [Color(hex: color), .black], startPoint: .top, endPoint: .bottom), for: .tabView)
    }
}

private struct TextPage: View {
    let title: String, text: String, source: String
    var color: UInt32
    var body: some View {
        Page(title: title, color: color) {
            Text(text).font(.system(size: 17, design: .serif)).fixedSize(horizontal: false, vertical: true)
            Text(source).font(.system(size: 13, weight: .semibold)).foregroundStyle(Theme.gold)
        }
    }
}

private struct SayingPage: View {
    let en: Bool
    @State private var saying = Sayings.ofTheDay()
    var body: some View {
        Page(title: en ? "Quote" : "Spruch", color: 0x4A3F6E) {
            Text(saying.text(en)).font(.system(size: 17, design: .serif)).fixedSize(horizontal: false, vertical: true)
            Text(saying.by(en)).font(.system(size: 13, weight: .semibold)).foregroundStyle(Theme.gold)
            Button { if let s = Sayings.all.randomElement() { saying = s } } label: { Label(en ? "Another one" : "Noch einer", systemImage: "shuffle") }.tint(Theme.lav)
        }
    }
}

/// Abhaken gilt nur auf der Uhr – ohne bezahltes Apple-Konto können Uhr und iPhone keine Daten teilen.
private struct TasksPage: View {
    let en: Bool
    @AppStorage("watchDone") private var done = ""
    private var day: String { "\(VerseStore.dayNumber(Date()))" }
    private var ids: Set<String> { done.hasPrefix(day + ":") ? Set(done.dropFirst(day.count + 1).split(separator: ",").map(String.init)) : [] }
    var body: some View {
        Page(title: en ? "Today’s tasks" : "Aufgaben heute", color: 0x3B5A50) {
            ForEach(GrowTasks.today(Date())) { t in
                let on = ids.contains("\(t.id)")
                Button {
                    var s = ids
                    if on { s.remove("\(t.id)") } else { s.insert("\(t.id)") }
                    done = day + ":" + s.sorted().joined(separator: ",")
                } label: {
                    HStack { Image(systemName: on ? "checkmark.circle.fill" : t.icon).foregroundStyle(Theme.gold).frame(width: 22); Text(t.title(en)).font(.system(size: 14)).strikethrough(on); Spacer(minLength: 0) }
                }
                .buttonStyle(.bordered)
            }
        }
    }
}

private struct CalendarPage: View {
    let en: Bool
    var body: some View {
        let cal = Calendar.current, start = cal.startOfDay(for: Date()), y = cal.component(.year, from: start)
        let next = (ChurchCalendar.events(year: y) + ChurchCalendar.events(year: y + 1)).filter { $0.date >= start }.sorted { $0.date < $1.date }.prefix(6)
        Page(title: en ? "Church year" : "Kirchenjahr", color: 0x5A4527) {
            Text(ChurchCalendar.season(for: Date()).name(en)).font(.system(size: 17, weight: .semibold))
            ForEach(Array(next)) { e in
                HStack(alignment: .firstTextBaseline) {
                    Text(e.date, format: .dateTime.day().month(.twoDigits)).font(.system(size: 13, weight: .bold)).foregroundStyle(Theme.gold)
                    Text(e.title(en)).font(.system(size: 14))
                }
            }
        }
    }
}

/// Stille: eine Kerze und ruhiges Atmen, zwei Minuten
private struct CandlePage: View {
    let en: Bool
    @State private var end: Date? = nil
    var body: some View {
        VStack(spacing: 8) {
            TimelineView(.animation(minimumInterval: 0.1, paused: end == nil)) { c in
                let t = c.date.timeIntervalSinceReferenceDate
                Text("🕯️").font(.system(size: 56)).scaleEffect(end == nil ? 1 : 1 + 0.12 * sin(t * 2 * .pi / 10))
            }
            if let end, end > Date() {
                Text(timerInterval: Date()...end, countsDown: true).font(.system(size: 22, weight: .semibold, design: .rounded))
                Button(en ? "Amen" : "Amen") { self.end = nil }
            } else {
                Text(en ? "Be still before the Lord" : "Sei still vor dem Herrn").font(.system(size: 14, design: .serif)).multilineTextAlignment(.center)
                Button(en ? "2 minutes of silence" : "2 Minuten Stille") { end = Date().addingTimeInterval(120) }.tint(Theme.gold)
            }
        }
        .containerBackground(LinearGradient(colors: [Color(hex: 0x4A2346), .black], startPoint: .top, endPoint: .bottom), for: .tabView)
    }
}

private struct LanguagePage: View {
    @Binding var lang: String
    var body: some View {
        Page(title: "Sprache · Language") {
            Button { lang = "de" } label: { HStack { Text("Deutsch"); Spacer(); if lang == "de" { Image(systemName: "checkmark") } } }
            Button { lang = "en" } label: { HStack { Text("English"); Spacer(); if lang != "de" { Image(systemName: "checkmark") } } }
        }
    }
}
