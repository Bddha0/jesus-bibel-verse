import SwiftUI

struct CalendarView: View {
    var asTab = false
    @AppStorage("lang") private var lang = "de"
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduce
    @State private var monthOffset = 0
    @State private var selected = Date()
    @State private var pulse = false
    @State private var opened: ChurchEvent? = nil

    private var t: Loc { Loc(lang) }
    private var en: Bool { lang != "de" }
    private let cal = Calendar.current

    private var monthStart: Date {
        let now = Date()
        let start = cal.date(from: cal.dateComponents([.year, .month], from: now)) ?? now
        return cal.date(byAdding: .month, value: monthOffset, to: start) ?? start
    }

    private var monthTitle: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: en ? "en_US" : "de_DE")
        f.dateFormat = "LLLL yyyy"
        return f.string(from: monthStart)
    }

    private var monthEvents: [ChurchEvent] {
        let y = cal.component(.year, from: monthStart)
        return ChurchCalendar.events(year: y).filter { cal.isDate($0.date, equalTo: monthStart, toGranularity: .month) }
    }

    var body: some View {
        let selEvents = ChurchCalendar.events(on: selected)
        let season = ChurchCalendar.season(for: selected)
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 10) {
                    if !asTab {
                        Button { dismiss() } label: { Image(systemName: "chevron.left") }
                            .buttonStyle(RoundIconButtonStyle())
                            .accessibilityLabel(t("Zurück", "Back"))
                    }
                    Text(t("Kalender", "Calendar"))
                        .font(.app(size: asTab ? 28 : 26, weight: .bold)).foregroundStyle(Theme.text)
                    Spacer()
                    if !cal.isDateInToday(selected) || monthOffset != 0 {
                        Button(t("Heute", "Today")) {
                            withAnimation(.snappy) { selected = Date(); monthOffset = 0 }
                        }
                        .font(.app(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.lav)
                    }
                }
                .padding(.top, 12)

                VStack(spacing: 12) {
                    HStack {
                        Button { withAnimation { monthOffset -= 1 } } label: { Image(systemName: "chevron.left") }
                            .buttonStyle(RoundIconButtonStyle())
                            .accessibilityLabel(t("Voriger Monat", "Previous month"))
                        Spacer()
                        Text(monthTitle).font(.system(size: 19, weight: .bold, design: .serif)).foregroundStyle(Theme.text)
                        Spacer()
                        Button { withAnimation { monthOffset += 1 } } label: { Image(systemName: "chevron.right") }
                            .buttonStyle(RoundIconButtonStyle())
                            .accessibilityLabel(t("Nächster Monat", "Next month"))
                    }
                    monthGrid
                    HStack(spacing: 14) {
                        legend(Theme.lav, t("Heute", "Today"))
                        legend(Theme.gold, t("Fest", "Feast"))
                        legend(Theme.sage, t("Gedenktag", "Memorial"))
                    }
                    .frame(maxWidth: .infinity)
                    HStack(spacing: 14) {
                        legend(LiturgicalColor.birth.color, t("Geburtstag", "Birthday"))
                        legend(LiturgicalColor.death.color, t("Todestag", "Death"))
                        legend(LiturgicalColor.event.color, t("Geschichte", "History"))
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(14)
                .card(radius: 24)
                .riseIn(0)

                heroCard(selEvents.first, season).riseIn(0.05)

                if selEvents.count > 1 {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(t("Außerdem an diesem Tag", "Also on this day"))
                            .font(.app(size: 13, weight: .semibold)).foregroundStyle(Theme.muted)
                        ForEach(selEvents.dropFirst()) { e in eventRow(e) }
                    }
                }


                Text(t("Demnächst", "Coming up"))
                    .font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.muted)
                    .padding(.top, 4)
                ForEach(ChurchCalendar.upcoming(after: Date(), count: 6)) { e in eventRow(e) }
            }
            .padding(.horizontal, 20)
            .tabBarSpace()
        }
        .scrollIndicators(.hidden)
        .background(AppBackground())
        .toolbar(.hidden, for: .navigationBar)
        .sheet(item: $opened) { e in EventDetailView(event: e).presentationDetents([.medium, .large]) }
        .onAppear {
            guard !reduce else { return }
            withAnimation(.easeOut(duration: 1.6).repeatForever(autoreverses: false)) { pulse = true }
        }
    }

    private func heroCard(_ e: ChurchEvent?, _ season: Season) -> some View {
        let f = DateFormatter()
        f.locale = Locale(identifier: en ? "en_US" : "de_DE")
        f.dateFormat = en ? "EEEE, d MMMM" : "EEEE, d. MMMM"
        let isToday = cal.isDateInToday(selected)
        let color = (e?.color ?? season.color).color
        return Button { if let e { opened = e } } label: {
            ZStack(alignment: .topTrailing) {
                GlowOrb(color: color, size: 200).offset(x: 60, y: -70)
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Eyebrow(text: (isToday ? t("Heute · ", "Today · ") : "") + f.string(from: selected), color: color)
                        Spacer()
                        Text(season.name(en))
                            .font(.app(size: 11.5, weight: .semibold))
                            .foregroundStyle(color)
                            .padding(.horizontal, 9).padding(.vertical, 4)
                            .background(color.opacity(0.15), in: Capsule())
                    }
                    Text(e?.title(en) ?? season.info(en))
                        .font(.app(size: 25, design: .serif))
                        .foregroundStyle(Theme.text)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    if let place = e?.detail?.place(en), !place.isEmpty {
                        Label(place, systemImage: "mappin.and.ellipse")
                            .font(.app(size: 13, weight: .medium))
                            .foregroundStyle(color)
                    }
                    Text(e?.info(en) ?? t("Liturgische Farbe: \(season.color.name(en))",
                                          "Liturgical color: \(season.color.name(en))"))
                        .font(.app(size: 13.5))
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    if e?.detail != nil {
                        Text(t("Mehr erfahren →", "Learn more →"))
                            .font(.app(size: 13, weight: .semibold))
                            .foregroundStyle(color)
                            .padding(.top, 2)
                    }
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .card(Theme.lavBg, stroke: Theme.lavLine, radius: 26)
        }
        .buttonStyle(.plain)
        .animation(.snappy, value: selected)
    }

    private var monthGrid: some View {
        let days = cal.range(of: .day, in: .month, for: monthStart)?.count ?? 30
        let weekday = cal.component(.weekday, from: monthStart) // 1 = So
        let lead = (weekday + 5) % 7 // Montag zuerst
        let labels = en ? ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"] : ["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"]
        let cols = [GridItem(.fixed(20), spacing: 2)] + Array(repeating: GridItem(.flexible(), spacing: 2), count: 7)
        let rows = (lead + days + 6) / 7, thisWeek = Date().isoWeek
        return LazyVGrid(columns: cols, spacing: 4) {
            Text(en ? "Wk" : "KW").font(.system(size: 10, weight: .semibold)).foregroundStyle(Theme.muted)
            ForEach(Array(labels.enumerated()), id: \.offset) { i, l in
                Text(l).font(.system(size: 12, weight: .bold)).foregroundStyle(i == 6 ? Theme.rose : Theme.muted)
                    .frame(maxWidth: .infinity)
            }
            // Jede Zeile: Kalenderwoche, dann Montag bis Sonntag
            ForEach(0..<(rows * 8), id: \.self) { i in
                let r = i / 8, c = i % 8, d = r * 7 + c - lead
                if c == 0 {
                    let monday = cal.date(byAdding: .day, value: r * 7 - lead, to: monthStart) ?? monthStart, now = cal.isDate(monday, equalTo: Date(), toGranularity: .weekOfYear) && monday.isoWeek == thisWeek
                    Text("\(monday.isoWeek)").font(.system(size: 11, weight: now ? .heavy : .medium)).monospacedDigit()
                        .foregroundStyle(now ? Theme.gold : Theme.muted).accessibilityLabel(en ? "Week \(monday.isoWeek)" : "Kalenderwoche \(monday.isoWeek)")
                } else if d < 1 || d > days {
                    Color.clear.frame(height: 40)
                } else {
                    dayCell(cal.date(byAdding: .day, value: d - 1, to: monthStart) ?? monthStart, d)
                }
            }
        }
    }

    private func dayCell(_ date: Date, _ n: Int) -> some View {
        let ev = monthEvents.filter { cal.isDate($0.date, inSameDayAs: date) && $0.kind != .history }
        let histColor = monthEvents.first { cal.isDate($0.date, inSameDayAs: date) && $0.kind == .history }?.color.color
        let hasHistory = histColor != nil
        let today = cal.isDateInToday(date)
        let sel = cal.isDate(date, inSameDayAs: selected)
        let color = ev.first?.color.color
        return Button { withAnimation(.snappy) { selected = date } } label: {
            ZStack {
                if today {
                    Circle().stroke(Theme.lav.opacity(pulse ? 0 : 0.6), lineWidth: 2)
                        .scaleEffect(pulse ? 1.35 : 1)
                }
                Circle().fill(sel ? Theme.lav : (color?.opacity(0.2) ?? .clear))
                Text("\(n)")
                    .font(.system(size: 16, weight: ev.isEmpty && !today ? .regular : .bold, design: .rounded))
                    .monospacedDigit()
                    .lineLimit(1)
                    .foregroundStyle(sel ? Theme.lavBg : (color ?? (isSunday(date) ? Theme.rose : Theme.text)))
                if ev.count > 1 || (hasHistory && !ev.isEmpty) || (hasHistory && ev.isEmpty) {
                    Circle().fill(sel ? Theme.lavBg : (histColor ?? Theme.sage)).frame(width: 5, height: 5).offset(y: 13)
                }
            }
            .frame(width: 38, height: 38)
            .overlay(Circle().stroke(today && !sel ? Theme.lav : .clear, lineWidth: 2))
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(n). \(ev.map { $0.title(en) }.joined(separator: ", "))")
    }

    private func isSunday(_ d: Date) -> Bool { cal.component(.weekday, from: d) == 1 }

    private func legend(_ c: Color, _ text: String) -> some View {
        HStack(spacing: 5) {
            Circle().fill(c).frame(width: 8, height: 8)
            Text(text).font(.system(size: 11)).foregroundStyle(Theme.muted)
        }
    }

    private func eventRow(_ e: ChurchEvent) -> some View {
        let f = DateFormatter()
        f.locale = Locale(identifier: en ? "en_US" : "de_DE")
        f.dateFormat = en ? "EEE, d MMM" : "EE, dd.MM."
        return Button { opened = e } label: {
            HStack(spacing: 12) {
                Circle().fill(e.color.color).frame(width: 8, height: 8)
                VStack(alignment: .leading, spacing: 2) {
                    Text(e.title(en)).font(.app(size: 14.5, weight: .semibold)).foregroundStyle(Theme.text)
                        .multilineTextAlignment(.leading)
                    if let place = e.detail?.place(en), !place.isEmpty {
                        Label(place, systemImage: "mappin").font(.app(size: 11.5)).foregroundStyle(Theme.muted)
                    } else {
                        Text(e.info(en)).font(.app(size: 12)).foregroundStyle(Theme.muted).lineLimit(2)
                            .multilineTextAlignment(.leading)
                    }
                }
                Spacer()
                Text(f.string(from: e.date)).font(.app(size: 12.5)).foregroundStyle(Theme.muted)
                Image(systemName: "chevron.right").font(.app(size: 11, weight: .semibold)).foregroundStyle(Theme.muted)
            }
            .padding(.horizontal, 14).padding(.vertical, 10)
            .card(radius: 16)
        }
        .buttonStyle(.plain)
    }
}

/// Detailseite eines Festes: Ort, kurze Geschichte, Bibelstelle.
struct EventDetailView: View {
    let event: ChurchEvent
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss
    @AppStorage("lang") private var lang = "de"
    @State private var passage: BiblePassage? = nil

    var body: some View {
        let en = lang != "de"
        let t = Loc(lang)
        let f: DateFormatter = {
            let f = DateFormatter()
            f.locale = Locale(identifier: en ? "en_US" : "de_DE")
            f.dateFormat = en ? "EEEE, d MMMM yyyy" : "EEEE, d. MMMM yyyy"
            return f
        }()
        let color = event.color.color
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Eyebrow(text: f.string(from: event.date), color: color)
                Text(event.title(en))
                    .font(.app(size: 30, design: .serif))
                    .foregroundStyle(Theme.text)
                if let place = event.detail?.place(en), !place.isEmpty {
                    HStack(spacing: 10) {
                        Image(systemName: "mappin.and.ellipse")
                            .font(.app(size: 18))
                            .foregroundStyle(color)
                            .frame(width: 40, height: 40)
                            .background(color.opacity(0.15), in: Circle())
                        VStack(alignment: .leading, spacing: 1) {
                            Text(t("Ort", "Place")).font(.app(size: 11, weight: .semibold)).foregroundStyle(Theme.muted)
                            Text(place).font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.text)
                        }
                    }
                }
                Text(event.detail?.story(en) ?? event.info(en))
                    .font(.app(size: 18, design: .serif))
                    .lineSpacing(5)
                    .foregroundStyle(Theme.text)
                AskAIButton(question: en
                    ? "Explain to me in a simple and detailed way what \(event.title(en)) is about, what happened back then and what it means for us today."
                    : "Erkläre mir einfach und ausführlich, worum es bei „\(event.title(en))“ geht, was damals genau passiert ist (mit Hintergründen) und was es für uns heute bedeutet.")
                if let b = event.detail?.book, let c = event.detail?.chapter {
                    // Öffnet die Stelle direkt hier – die Seite bleibt offen
                    Button { passage = BiblePassage(book: b, chapter: c, verse: nil) } label: {
                        Label(t("Nachlesen: \(BookNames.name(b, en: en)) \(c)",
                                "Read: \(BookNames.name(b, en: en)) \(c)"),
                              systemImage: "book.fill")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.top, 4)
                    .sheet(item: $passage) { p in PassageSheet(passage: p) }
                }
            }
            .padding(24)
        }
        .background(AppBackground())
        .presentationDragIndicator(.visible)
    }
}
