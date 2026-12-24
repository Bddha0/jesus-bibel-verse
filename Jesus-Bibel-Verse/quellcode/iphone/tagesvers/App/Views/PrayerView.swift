import SwiftUI
import UIKit

/// Wochentag 0 = Montag … 6 = Sonntag
func weekdayIndex(_ d: Date = Date()) -> Int {
    (Calendar(identifier: .gregorian).component(.weekday, from: d) + 5) % 7
}

func weekdayName(_ i: Int, en: Bool) -> String {
    let de = ["Montag", "Dienstag", "Mittwoch", "Donnerstag", "Freitag", "Samstag", "Sonntag"]
    let e = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
    return (en ? e : de)[((i % 7) + 7) % 7]
}

struct PrayerView: View {
    @AppStorage("lang") private var lang = "de"
    @AppStorage("ownPrayers") private var ownRaw = "[]"
    @State private var query = ""
    @State private var coreIndex = 0
    @State private var editing: OwnPrayer? = nil
    @ObservedObject private var game = GameStore.shared

    private var t: Loc { Loc(lang) }
    private var en: Bool { lang != "de" }

    private var own: [OwnPrayer] {
        (try? JSONDecoder().decode([OwnPrayer].self, from: Data(ownRaw.utf8))) ?? []
    }

    private var results: [Prayer] {
        Prayers.everything.filter {
            $0.title(en).localizedCaseInsensitiveContains(query) || $0.text(en).localizedCaseInsensitiveContains(query)
        }
    }

    /// Passende Kategorie zur Tageszeit oben hervorheben
    private var nowCategory: PrayerCategory {
        let h = Calendar.current.component(.hour, from: Date())
        if h < 11 { return .morgen }
        if h < 15 { return .mittag }
        if h >= 18 { return .abend }
        return .dank
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                header.padding(.top, 12)
                searchField
                // v3.1: wie viele Gebete heute schon zählen
                Text(game.prayersFull
                     ? t("Heute \(GameStore.prayerLimit) von \(GameStore.prayerLimit) Gebeten – Senfkörner gibt es morgen wieder", "Today \(GameStore.prayerLimit) of \(GameStore.prayerLimit) prayers – seeds are back tomorrow")
                     : t("Heute \(game.prayersToday) von \(GameStore.prayerLimit) Gebeten", "Today \(game.prayersToday) of \(GameStore.prayerLimit) prayers"))
                    .font(.app(size: 13)).foregroundStyle(Theme.muted)
                if game.prayersFull { TomorrowCard() }

                if query.isEmpty {
                    prayerOfDay.riseIn(0)
                    weekStrip.riseIn(0.05)

                    quickRow.riseIn(0.08)

                    section(t("Durch den Tag", "Through the day"), "sun.and.horizon", [.morgen, .mittag, .abend, .tisch])
                    section(t("Anliegen", "Concerns"), "hands.and.sparkles", [.sorgen, .krank, .trauer, .kraft, .vergebung])
                    section(t("Lob & Glaube", "Praise & faith"), "sparkles", [.dank, .grund, .andere])

                    NavigationLink { OwnPrayersView() } label: {
                        prayerRow(icon: "pencil.line", title: t("Meine Gebete", "My prayers"),
                                  sub: own.isEmpty ? t("Eigenes Gebet schreiben", "Write your own prayer") : t("\(own.count) eigene Gebete", "\(own.count) own prayers"),
                                  badge: nil, isToday: false)
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 4)
                } else {
                    VStack(spacing: 8) {
                        ForEach(results) { p in prayerLink(p, en: en) }
                        if results.isEmpty {
                            Text(t("Nichts gefunden.", "Nothing found."))
                                .font(.app(size: 14)).foregroundStyle(Theme.muted).padding(.vertical, 8)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .tabBarSpace()
        }
        .scrollIndicators(.hidden)
        .background(AppBackground())
        .toolbar(.hidden, for: .navigationBar)
    }

    private func tile(_ c: PrayerCategory) -> some View {
        tileBody(icon: c.icon, title: c.title(en),
                 sub: t("\(Prayers.of(c).count) Gebete", "\(Prayers.of(c).count) prayers"),
                 highlight: c == nowCategory, tint: c.tint)
    }

    private func tileBody(icon: String, title: String, sub: String, highlight: Bool, tint: Color = Theme.gold) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: icon)
                    .font(.app(size: 18))
                    .foregroundStyle(tint)
                    .frame(width: 40, height: 40)
                    .background(tint.opacity(0.16), in: RoundedRectangle(cornerRadius: 12))
                Spacer()
                if highlight {
                    Text(t("Jetzt", "Now"))
                        .font(.app(size: 11, weight: .bold))
                        .foregroundStyle(tint)
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(tint.opacity(0.16), in: Capsule())
                }
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.app(size: 16, weight: .semibold)).foregroundStyle(Theme.text)
                Text(sub).font(.app(size: 12)).foregroundStyle(Theme.muted)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 104, alignment: .leading)
        .padding(14)
        .background(LinearGradient(colors: [tint.opacity(0.13), tint.opacity(0.03)], startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(tint.opacity(0.22), lineWidth: 1))
    }

    private var weekStrip: some View {
        let today = weekdayIndex()
        return HStack(spacing: 5) {
            ForEach(0..<7, id: \.self) { i in
                Text(weekdayName(i, en: en).prefix(2))
                    .font(.app(size: 12, weight: i == today ? .bold : .medium))
                    .foregroundStyle(i == today ? Theme.onGold : Theme.muted)
                    .frame(maxWidth: .infinity, minHeight: 36)
                    .background(i == today ? Theme.gold : Theme.card, in: RoundedRectangle(cornerRadius: 12))
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(t("Heute ist \(weekdayName(today, en: false)) – jedes Gebet der Kategorie passt zu einem Wochentag",
                              "Today is \(weekdayName(today, en: true))"))
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                CrossIcon(size: 24).foregroundStyle(Theme.gold)
                Text(t("Beten", "Pray")).font(.app(size: 28, weight: .bold)).foregroundStyle(Theme.text)
            }
            Text(t("„Betet ohne Unterlaß.“ – 1. Thessalonicher 5,17", "\"Pray without ceasing.\" – 1 Thessalonians 5:17"))
                .font(.app(size: 14, design: .serif)).italic().foregroundStyle(Theme.muted)
        }
    }

    /// Die wichtigsten Gebete mit einem Tipp
    private var quickRow: some View {
        let ids = ["vaterunser", "credo", "luther_morgen", "luther_abend", "franziskus", "gloria"]
        let list = ids.compactMap { id in Prayers.everything.first { $0.id == id } }
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(t("Grundgebete", "Core prayers")).font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.muted)
                Spacer()
                Text("\(min(coreIndex + 1, list.count)) / \(list.count)").font(.app(size: 12, weight: .semibold)).foregroundStyle(Theme.muted)
                arrow("chevron.left", disabled: coreIndex == 0) { coreIndex = max(0, coreIndex - 1) }
                arrow("chevron.right", disabled: coreIndex >= list.count - 1) { coreIndex = min(list.count - 1, coreIndex + 1) }
            }
            ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                HStack(spacing: 10) {
                    ForEach(Array(list.enumerated()), id: \.element.id) { idx, p in
                        NavigationLink { PrayerDetail(title: p.title(en), source: p.source(en), text: p.text(en)) } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                Image(systemName: "book.closed.fill").foregroundStyle(Theme.gold)
                                Text(p.title(en)).font(.app(size: 14, weight: .semibold)).foregroundStyle(Theme.text)
                                    .lineLimit(2).multilineTextAlignment(.leading)
                            }
                            .frame(width: 128, height: 84, alignment: .topLeading)
                            .padding(12)
                            .card(radius: 18)
                        }
                        .buttonStyle(.plain)
                        .id(idx)
                    }
                }
                .scrollTargetLayout()
            }
            // bis zum Bildschirmrand, damit beim Wischen links und rechts keine Kante zu sehen ist
            .contentMargins(.horizontal, 20, for: .scrollContent)
            .padding(.horizontal, -20)
            .scrollClipDisabled()
            .scrollIndicators(.hidden)
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: Binding(get: { coreIndex }, set: { if let v = $0 { coreIndex = v } }), anchor: .leading)
            .onChange(of: coreIndex) { _, i in withAnimation(.snappy) { proxy.scrollTo(i, anchor: .leading) } }
            }
        }
    }

    private func arrow(_ icon: String, disabled: Bool, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon).font(.system(size: 13, weight: .bold)).foregroundStyle(Theme.gold)
                .frame(width: 32, height: 32).background(Theme.gold.opacity(0.12), in: Circle())
        }
        .buttonStyle(.plain).disabled(disabled).opacity(disabled ? 0.35 : 1)
        .accessibilityLabel(icon == "chevron.left" ? t("Zurück", "Previous") : t("Weiter", "Next"))
    }

    private func section(_ title: String, _ icon: String, _ cats: [PrayerCategory]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon)
                .font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.muted)
                .padding(.top, 6)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                ForEach(cats) { c in
                    NavigationLink { PrayerCategoryView(category: c) } label: { tile(c) }
                        .buttonStyle(.plain)
                }
            }
        }
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").foregroundStyle(Theme.muted)
            TextField(t("Gebet suchen, z. B. „Angst“", "Search prayers, e.g. \"fear\""), text: $query)
                .foregroundStyle(Theme.text)
                .submitLabel(.search)
            if !query.isEmpty {
                Button { query = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(Theme.muted) }
                    .accessibilityLabel(t("Suche leeren", "Clear search"))
            }
        }
        .padding(.horizontal, 16).frame(minHeight: 46)
        .card(radius: 23)
    }

    private var prayerOfDay: some View {
        let list = Prayers.of(nowCategory)
        let p = list[weekdayIndex() % list.count]
        return HStack(alignment: .center, spacing: 16) {
            CandleView().frame(width: 56)
            VStack(alignment: .leading, spacing: 6) {
                Eyebrow(text: t("Gebet für jetzt · \(nowCategory.title(false))", "Prayer for now · \(nowCategory.title(true))"))
                Text(p.title(en)).font(.app(size: 19, weight: .semibold)).foregroundStyle(Theme.text)
                Text(p.text(en).components(separatedBy: "\n").prefix(2).joined(separator: " ") + " …")
                    .font(.app(size: 16, design: .serif)).foregroundStyle(Theme.muted).lineLimit(3)
                NavigationLink { PrayerDetail(title: p.title(en), source: p.source(en), text: p.text(en)) } label: {
                    Text(t("Gemeinsam beten", "Pray together"))
                }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.top, 6)
            }
        }
        .padding(20)
        .card(radius: 28)
    }
}

/// Liste aller Gebete einer Kategorie – das Gebet für den heutigen Wochentag steht oben.
struct PrayerCategoryView: View {
    let category: PrayerCategory
    @AppStorage("lang") private var lang = "de"
    private var en: Bool { lang != "de" }

    var body: some View {
        let t = Loc(lang)
        let list = Prayers.of(category)
        let today = weekdayIndex() % max(list.count, 1)
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 12) {
                    Image(systemName: category.icon)
                        .font(.app(size: 22)).foregroundStyle(Theme.gold)
                        .frame(width: 50, height: 50)
                        .background(Theme.gold.opacity(0.14), in: RoundedRectangle(cornerRadius: 15))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(category.title(en)).font(.app(size: 28, weight: .bold)).foregroundStyle(Theme.text)
                        Text(t("\(list.count) Gebete · eins für jeden Tag", "\(list.count) prayers · one for each day"))
                            .font(.app(size: 13)).foregroundStyle(Theme.muted)
                    }
                }
                .padding(.top, 4).padding(.bottom, 6)

                if !list.isEmpty {
                    let p = list[today]
                    NavigationLink { PrayerDetail(title: p.title(en), source: p.source(en), text: p.text(en)) } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            Eyebrow(text: t("Heute · \(weekdayName(weekdayIndex(), en: false))", "Today · \(weekdayName(weekdayIndex(), en: true))"))
                            Text(p.title(en)).font(.app(size: 20, weight: .semibold)).foregroundStyle(Theme.text)
                            Text(p.text(en)).font(.app(size: 16, design: .serif)).foregroundStyle(Theme.muted)
                                .lineLimit(4).multilineTextAlignment(.leading)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(18)
                        .card(radius: 24)
                    }
                    .buttonStyle(.plain)
                    .riseIn(0)
                }

                Text(t("Alle Gebete", "All prayers"))
                    .font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.muted)
                    .padding(.top, 8)
                ForEach(Array(list.enumerated()), id: \.element.id) { i, p in
                    prayerLink(p, en: en, badge: i < 7 ? weekdayName(i, en: en).prefix(2).description : nil, isToday: i == today)
                }
                .riseIn(0.08)
            }
            .padding(.horizontal, 20)
            .tabBarSpace()
        }
        .scrollIndicators(.hidden)
        .background(AppBackground())
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Eigene Gebete
struct OwnPrayersView: View {
    @AppStorage("lang") private var lang = "de"
    @AppStorage("ownPrayers") private var ownRaw = "[]"
    @State private var editing: OwnPrayer? = nil

    private var own: [OwnPrayer] {
        (try? JSONDecoder().decode([OwnPrayer].self, from: Data(ownRaw.utf8))) ?? []
    }

    var body: some View {
        let t = Loc(lang)
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text(t("Meine Gebete", "My prayers")).font(.app(size: 28, weight: .bold)).foregroundStyle(Theme.text)
                    .padding(.bottom, 6)
                ForEach(own) { o in
                    NavigationLink { PrayerDetail(title: o.title, source: t("Mein Gebet", "My prayer"), text: o.text) } label: {
                        prayerRow(icon: "pencil.line", title: o.title, sub: t("Mein Gebet", "My prayer"))
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button { editing = o } label: { Label(t("Bearbeiten", "Edit"), systemImage: "pencil") }
                        Button(role: .destructive) { delete(o) } label: { Label(t("Löschen", "Delete"), systemImage: "trash") }
                    }
                }
                Button { editing = OwnPrayer(title: "", text: "") } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "plus").frame(width: 38, height: 38)
                            .background(Theme.card2, in: RoundedRectangle(cornerRadius: 12))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(t("Eigenes Gebet schreiben", "Write your own prayer")).font(.app(size: 15, weight: .semibold))
                            Text(t("Bleibt nur auf deinem iPhone", "Stays only on your iPhone")).font(.app(size: 12)).foregroundStyle(Theme.muted)
                        }
                        Spacer()
                    }
                    .foregroundStyle(Theme.text)
                    .padding(.horizontal, 14).frame(minHeight: 62)
                    .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(Theme.line, style: StrokeStyle(lineWidth: 1, dash: [5])))
                }
                .buttonStyle(.plain)
                if !own.isEmpty {
                    Text(t("Lange drücken zum Bearbeiten oder Löschen.", "Long-press to edit or delete."))
                        .font(.app(size: 12)).foregroundStyle(Theme.muted).padding(.top, 4)
                }
            }
            .padding(.horizontal, 20)
            .tabBarSpace()
        }
        .background(AppBackground())
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $editing) { p in OwnPrayerEditor(prayer: p) { save($0) } }
    }

    private func save(_ p: OwnPrayer) {
        var list = own
        if let i = list.firstIndex(where: { $0.id == p.id }) { list[i] = p } else { list.append(p) }
        if let data = try? JSONEncoder().encode(list) { ownRaw = String(decoding: data, as: UTF8.self) }
    }

    private func delete(_ p: OwnPrayer) {
        let list = own.filter { $0.id != p.id }
        if let data = try? JSONEncoder().encode(list) { ownRaw = String(decoding: data, as: UTF8.self) }
    }
}

func prayerLink(_ p: Prayer, en: Bool, badge: String? = nil, isToday: Bool = false) -> some View {
    NavigationLink { PrayerDetail(title: p.title(en), source: p.source(en), text: p.text(en)) } label: {
        prayerRow(icon: p.cat.icon, title: p.title(en), sub: p.source(en), badge: badge, isToday: isToday)
    }
    .buttonStyle(.plain)
}

func prayerRow(icon: String, title: String, sub: String, badge: String? = nil, isToday: Bool = false) -> some View {
    HStack(spacing: 12) {
        Group {
            if let badge {
                Text(badge).font(.app(size: 13, weight: .bold))
            } else {
                Image(systemName: icon).font(.app(size: 16))
            }
        }
        .foregroundStyle(isToday ? Color.white : Theme.gold)
        .frame(width: 38, height: 38)
        .background(isToday ? Theme.gold : Theme.gold.opacity(0.14), in: RoundedRectangle(cornerRadius: 12))
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.text)
                .multilineTextAlignment(.leading)
            Text(sub).font(.app(size: 12)).foregroundStyle(Theme.muted)
        }
        Spacer()
        Image(systemName: "chevron.right").font(.app(size: 13, weight: .semibold)).foregroundStyle(Theme.muted)
    }
    .padding(.horizontal, 14).frame(minHeight: 62)
    .card(radius: 18)
}

/// Alle zehn Gebete geschafft: deutlich sagen, dass es morgen weitergeht
struct TomorrowCard: View {
    @AppStorage("lang") private var lang = "de"
    var body: some View {
        let t = Loc(lang)
        VStack(spacing: 6) {
            Image(systemName: "moon.stars.fill").font(.system(size: 26)).foregroundStyle(Theme.gold)
            Text(t("Alle \(GameStore.prayerLimit) Gebete für heute geschafft", "All \(GameStore.prayerLimit) prayers done today"))
                .font(.app(size: 17, weight: .bold)).foregroundStyle(Theme.text).multilineTextAlignment(.center)
            Text(t("Komm morgen wieder: Dann zählen deine Gebete neu und du sammelst wieder Senfkörner. Weiterbeten kannst du heute natürlich trotzdem.",
                   "Come back tomorrow: then your prayers count again and you collect new mustard seeds. You can of course keep praying today."))
                .font(.app(size: 14)).foregroundStyle(Theme.muted).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
        }
        .padding(18).frame(maxWidth: .infinity)
        .card(Theme.goldSoft, stroke: Theme.gold.opacity(0.35), radius: 22)
    }
}

struct PrayerDetail: View {
    let title: String
    let source: String
    let text: String
    @ObservedObject private var speaker = Speaker.shared
    @AppStorage("lang") private var lang = "de"
    @State private var amenDone = false
    @ObservedObject private var game = GameStore.shared
    /// 10 Gebete am Tag zählen – danach nur noch beten, ohne Senfkörner
    private var full: Bool { !amenDone && game.prayersFull }

    var body: some View {
        let t = Loc(lang)
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if game.prayersFull { TomorrowCard().padding(.top, 10) }
                HStack { Spacer(); CandleView(); Spacer() }.padding(.top, 10)
                VStack(alignment: .leading, spacing: 6) {
                    Eyebrow(text: source, color: Theme.muted)
                    Text(title).font(.app(size: 32, design: .serif)).foregroundStyle(Theme.text)
                }
                Text(text)
                    .font(.app(size: 21, design: .serif))
                    .lineSpacing(7)
                    .foregroundStyle(Theme.text)
                    .textSelection(.enabled)
                // Quelle antippen → Bibelstelle direkt in der App lesen
                if BiblePassage.find(in: source, en: lang != "de") != nil {
                    ReadPassageButton(source: source)
                }
                if amenDone {
                    Label(t("Heute schon gebetet – Gott segne dich.", "Prayed today – God bless you."), systemImage: "checkmark.seal.fill")
                        .font(.app(size: 14, weight: .semibold)).foregroundStyle(Theme.sage)
                } else if full {
                    Text(t("Heute zählen \(GameStore.prayerLimit) Gebete – die hast du geschafft. Du kannst weiter beten, Senfkörner gibt es morgen wieder.",
                           "\(GameStore.prayerLimit) prayers count each day – you have reached them all. Keep praying as much as you like, seeds are back tomorrow."))
                        .font(.app(size: 13)).foregroundStyle(Theme.muted)
                } else {
                    Text(t("Bete in Ruhe mit und halte am Ende „Amen 🙏“ gedrückt.", "Pray along in peace, then press and hold “Amen 🙏”."))
                        .font(.app(size: 13)).foregroundStyle(Theme.muted)
                }
                Button {
                    if speaker.speaking { speaker.stop() } else { speaker.speak(text, en: lang != "de") }
                } label: {
                    Label(speaker.speaking ? t("Stopp", "Stop") : t("Vorlesen", "Read aloud"),
                          systemImage: speaker.speaking ? "stop.fill" : "play.fill")
                }
                .buttonStyle(SecondaryAmenStyle())
                // „Amen 🙏“ gedrückt halten schließt das Gebet ab – +5 Senfkörner (einmal am Tag je Gebet)
                HoldAmenButton(
                    label: amenDone ? t("Amen 🙏  Gebet abgeschlossen", "Amen 🙏  Prayer completed")
                        : full ? t("\(GameStore.prayerLimit) von \(GameStore.prayerLimit) Gebeten heute", "\(GameStore.prayerLimit) of \(GameStore.prayerLimit) prayers today")
                        : t("Gedrückt halten: Amen 🙏", "Press and hold: Amen 🙏"),
                    bonus: !amenDone && !full, enabled: !amenDone && !full
                ) {
                    let g = GameStore.shared
                    let got = g.award(5, once: amenKey, counter: "pray")
                    WeeklyChallenge.checkReward(g)
                    if got { withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { amenDone = true } }
                    UINotificationFeedbackGenerator().notificationOccurred(got ? .success : .warning)
                }
            }
            .padding(.horizontal, 24)
            .tabBarSpace()
        }
        .background(AppBackground())
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear { speaker.stop() }
        .onAppear { amenDone = GameStore.shared.hasAwarded(amenKey) }
    }
    private var amenKey: String { "pray.\(DayKey.of(Date())).\(title)" }
}

/// Goldener Knopf, der sich beim Gedrückthalten füllt. Loslassen bricht ab.
struct HoldAmenButton: View {
    let label: String
    var bonus = false
    var enabled = true
    let onDone: () -> Void
    @State private var pressing = false
    private let seconds = 1.2

    var body: some View {
        HStack(spacing: 8) {
            Text(label).font(.app(size: 17, weight: .bold)).lineLimit(1).minimumScaleFactor(0.7)
            if bonus { Text("+5").font(.app(size: 14, weight: .bold)).opacity(0.8) }
        }
        .foregroundStyle(Theme.onGold)
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity, minHeight: 54)
        .background {
            ZStack {
                Theme.gold.opacity(pressing ? 0.55 : 1)
                Rectangle().fill(Theme.gold)
                    .scaleEffect(x: pressing ? 1 : 0, anchor: .leading)
                    .animation(pressing ? .linear(duration: seconds) : .easeOut(duration: 0.2), value: pressing)
            }
        }
        .clipShape(Capsule())
        .contentShape(Capsule())
        .scaleEffect(pressing ? 0.98 : 1)
        .animation(.easeOut(duration: 0.15), value: pressing)
        .opacity(enabled ? 1 : 0.55)
        .onLongPressGesture(minimumDuration: seconds, maximumDistance: 60) {
            guard enabled else { return }
            pressing = false
            onDone()
        } onPressingChanged: { p in pressing = p && enabled }
        .sensoryFeedback(.impact(weight: .light), trigger: pressing)
        .accessibilityElement()
        .accessibilityLabel(label)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { if enabled { onDone() } }
    }
}

/// Zurückhaltender Knopf (Vorlesen), damit „Amen“ der Hauptknopf ist
struct SecondaryAmenStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.app(size: 16, weight: .semibold)).foregroundStyle(Theme.gold)
            .frame(maxWidth: .infinity).frame(height: 48)
            .background(Theme.gold.opacity(configuration.isPressed ? 0.2 : 0.12), in: Capsule())
    }
}

struct OwnPrayerEditor: View {
    @State var prayer: OwnPrayer
    let onSave: (OwnPrayer) -> Void
    @Environment(\.dismiss) private var dismiss
    @AppStorage("lang") private var lang = "de"

    var body: some View {
        let t = Loc(lang)
        NavigationStack {
            Form {
                TextField(t("Titel", "Title"), text: $prayer.title)
                TextEditor(text: $prayer.text).frame(minHeight: 220)
                    .font(.app(size: 18, design: .serif))
            }
            .navigationTitle(t("Mein Gebet", "My prayer"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button(t("Abbrechen", "Cancel")) { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(t("Sichern", "Save")) {
                        if prayer.title.trimmingCharacters(in: .whitespaces).isEmpty {
                            prayer.title = t("Mein Gebet", "My prayer")
                        }
                        onSave(prayer)
                        dismiss()
                    }
                    .disabled(prayer.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
