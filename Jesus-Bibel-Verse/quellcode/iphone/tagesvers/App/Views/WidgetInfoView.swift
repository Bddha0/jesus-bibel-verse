import SwiftUI

struct WidgetInfoView: View {
    private static let list: [(String, String, String, String, String)] = [
        ("text.quote", "Tagesvers", "Daily verse", "Alle 15 Minuten bis täglich", "Every 15 minutes to daily"),
        ("cross", "Kirchenjahr", "Church year", "Kirchenzeit und nächstes Fest", "Season and next feast"),
        ("quote.bubble", "Spruch des Tages", "Quote of the day", "Jeden Tag ein neuer", "A new one every day"),
        ("calendar", "Kalender", "Calendar", "Heute und woran wir denken", "Today and what we remember"),
        ("checklist", "Aufgaben für heute", "Today’s tasks", "Deine drei Aufgaben", "Your three tasks"),
        ("medal", "Mein Rang", "My rank", "Von 1 bis 40", "From 1 to 40"),
        ("flame", "Licht der Welt", "Light of the world", "Klickspiel: Kerzen direkt im Widget anzünden", "Clicker game: light candles right in the widget"),
        ("heart", "Lieblingsspruch", "Favorite quote", "Aus über 500 Sprüchen", "From over 500 quotes"),
        ("book", "Aus der Bibel", "From the Bible", "Jede Stunde ein anderer Vers", "A new verse every hour"),
        ("photo", "Bild mit Vers", "Picture with verse", "Echte Gemälde", "Real paintings"),
        ("clock", "Uhr mit Vers", "Clock with verse", "Große Uhr, Datum und Vers", "Big clock, date and verse"),
        ("calendar.day.timeline.left", "Tagesblatt", "Day", "Nur Zahl und Wochentag", "Just number and weekday"),
        ("cloud.sun", "Wetter", "Weather", "Heute und die nächsten Tage", "Today and the next days")]
    @AppStorage("lang") private var lang = "de"
    @AppStorage("translation") private var translation = "de"
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduce
    @State private var style: WidgetStyleColors = .nacht

    private var t: Loc { Loc(lang) }
    private var en: Bool { lang != "de" }

    var body: some View {
        let bEn = Tr.en(translation)
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 10) {
                    Button { dismiss() } label: { Image(systemName: "chevron.left") }
                        .buttonStyle(RoundIconButtonStyle())
                        .accessibilityLabel(t("Zurück", "Back"))
                    Text("Widgets").font(.app(size: 26, weight: .bold)).foregroundStyle(Theme.text)
                }
                .padding(.top, 12)

                TimelineView(.periodic(from: .now, by: reduce ? 3600 : 3)) { ctx in
                    let n = Int(ctx.date.timeIntervalSinceReferenceDate / 3)
                    let list = VerseStore.regular
                    let v = list[(n % list.count + list.count) % list.count]
                    preview(v, bEn)
                        .animation(.easeInOut(duration: 0.6), value: v.id)
                }
                .riseIn(0)

                VStack(alignment: .leading, spacing: 8) {
                    Eyebrow(text: t("Farbstil (Vorschau)", "Color style (preview)"), color: Theme.muted)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 62), spacing: 10)], spacing: 12) {
                        ForEach(WidgetStyleColors.allCases, id: \.self) { s in
                            Button { withAnimation(.snappy) { style = s } } label: {
                                VStack(spacing: 6) {
                                    Circle().fill(LinearGradient(colors: [s.top, s.bottom], startPoint: .top, endPoint: .bottom))
                                        .frame(width: 40, height: 40)
                                        .overlay(Circle().stroke(style == s ? Theme.text : .clear, lineWidth: 3))
                                    Text(s.name(en)).font(.app(size: 11)).foregroundStyle(style == s ? Theme.text : Theme.muted)
                                        .lineLimit(1).minimumScaleFactor(0.7)
                                }
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(style == s ? .isSelected : [])
                        }
                    }
                }

                WidgetLink()

                VStack(alignment: .leading, spacing: 10) {
                    Eyebrow(text: t("13 Widgets", "13 widgets"), color: Theme.muted)
                    ForEach(Self.list, id: \.1) { w in
                        HStack(spacing: 12) {
                            Image(systemName: w.0).foregroundStyle(.white).frame(width: 42, height: 42)
                                .background(LinearGradient(colors: [style.top, style.bottom], startPoint: .top, endPoint: .bottom), in: RoundedRectangle(cornerRadius: 12))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(en ? w.2 : w.1).font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.text)
                                Text(en ? w.4 : w.3).font(.app(size: 12.5)).foregroundStyle(Theme.muted)
                            }
                        }
                    }
                    Text(t("Rang, Aufgaben und Kerzen kommen automatisch aus der App. Zeigt das Rang-Widget trotzdem den falschen Rang: lange drücken → „Widget bearbeiten“ → „Automatisch“ ausschalten und deinen Rang einstellen.",
                           "Rank, tasks and candles come from the app automatically. If the rank widget still shows the wrong rank: long-press → “Edit Widget” → turn off “Automatic” and set your rank."))
                        .font(.app(size: 12)).foregroundStyle(Theme.muted)
                    Text(t("Wetter-Widget: lange drücken → „Widget bearbeiten“ → Ort eingeben. Daten: Open-Meteo.com (CC BY 4.0). An den Dienst gehen nur der Ort und deine IP-Adresse.",
                           "Weather widget: long-press → “Edit Widget” → enter your city. Data: Open-Meteo.com (CC BY 4.0). Only the city and your IP address are sent to the service."))
                        .font(.app(size: 12)).foregroundStyle(Theme.muted)
                }

                step(1, t("Sperrbildschirm lange drücken → Anpassen → Sperrbildschirm.",
                          "Long-press the lock screen → Customize → Lock Screen."))
                step(2, t("Auf das Feld über oder unter der Uhr tippen und „Jesus“ wählen.",
                          "Tap the area above or below the clock and choose \"Jesus\"."))
                step(3, t("Widget antippen: Farbstil, Schrift, „Neuer Vers“ (15 Min. bis täglich) oder einen eigenen Lieblingsvers einstellen.",
                          "Tap the widget to set color style, font, \"New verse\" (15 min to daily) or your own favorite verse."))
                step(4, t("Für den Home-Bildschirm: lange auf eine freie Stelle drücken → „+“ → Jesus.",
                          "For the home screen: long-press an empty spot → \"+\" → Jesus."))

                Text(t("Hinweis: „Bei jedem Anschauen“ erlaubt Apple nicht. Die schnellste Stufe ist alle 15 Minuten – die Verse werden dafür im Voraus geplant.",
                       "Note: Apple doesn't allow \"every time you look\". The fastest option is every 15 minutes – verses are planned in advance."))
                    .font(.app(size: 12.5)).foregroundStyle(Theme.muted)
                    .padding(14)
                    .card(Theme.sageBg, stroke: Theme.sageLine, radius: 18)
            }
            .padding(.horizontal, 20)
            .tabBarSpace()
        }
        .scrollIndicators(.hidden)
        .background(AppBackground())
        .toolbar(.hidden, for: .navigationBar)
    }

    private func preview(_ v: DailyVerse, _ bEn: Bool) -> some View {
        ViewThatFits(in: .horizontal) {
            previewContent(v, bEn)
            previewContent(v, bEn).scaleEffect(0.85).frame(height: 210 * 0.85)
            previewContent(v, bEn).scaleEffect(0.72).frame(height: 210 * 0.72)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14).padding(.horizontal, 8)
        .card(radius: 28)
    }

    private func previewContent(_ v: DailyVerse, _ bEn: Bool) -> some View {
        HStack(spacing: 12) {
            VStack(spacing: 4) {
                Text(v.kern(bEn)).font(.app(size: 10, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.7)
                    .id("k" + v.id).transition(.opacity)
                Text("9:41").font(.system(size: 42, weight: .semibold, design: .rounded)).lineLimit(1).minimumScaleFactor(0.6)
                VStack(alignment: .leading, spacing: 2) {
                    Text(v.shortForm(bEn, max: 70)).font(.app(size: 10, weight: .semibold)).lineLimit(3)
                    Text(v.reference(bEn, short: true)).font(.app(size: 9)).opacity(0.75)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(8)
                .background(.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 12))
                .id("s" + v.id).transition(.opacity)
                Spacer()
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 10).padding(.top, 16)
            .frame(width: 150, height: 210)
            .background(LinearGradient(colors: [style.top, style.bottom], startPoint: .top, endPoint: .bottom))
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).stroke(Theme.line, lineWidth: 4))

            VStack(alignment: .leading, spacing: 8) {
                Text(v.kern(bEn)).font(.app(size: 16, design: .serif)).foregroundStyle(.white)
                    .lineLimit(5).minimumScaleFactor(0.6)
                    .id("h" + v.id).transition(.opacity)
                Spacer(minLength: 0)
                Text(v.reference(bEn, short: true)).font(.app(size: 10)).foregroundStyle(.white.opacity(0.7))
            }
            .padding(14)
            .frame(width: 130, height: 130, alignment: .topLeading)
            .background(LinearGradient(colors: [style.top, style.bottom], startPoint: .topLeading, endPoint: .bottomTrailing),
                        in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
        .fixedSize()
    }

    private func step(_ n: Int, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(n)")
                .font(.app(size: 14, weight: .bold))
                .foregroundStyle(Theme.onGold)
                .frame(width: 28, height: 28)
                .background(Theme.gold, in: Circle())
            Text(text).font(.app(size: 14)).foregroundStyle(Theme.text)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Zeigt, ob die Widgets den Stand der App bekommen
private struct WidgetLink: View {
    @AppStorage("lang") private var lang = "de"
    @State private var seen: Date? = nil
    var body: some View {
        let t = Loc(lang)
        VStack(alignment: .leading, spacing: 8) {
            Label(seen == nil ? t("Noch keine Verbindung zu den Widgets", "No connection to the widgets yet") : t("Verbunden mit den Widgets", "Connected to the widgets"), systemImage: seen == nil ? "exclamationmark.triangle" : "checkmark.circle.fill")
                .font(.app(size: 15, weight: .semibold)).foregroundStyle(seen == nil ? Theme.gold : Theme.sage)
            Text(seen.map { t("Zuletzt abgeholt: ", "Last update: ") + $0.formatted(date: .abbreviated, time: .shortened) } ?? t("Lege „Mein Rang“ auf den Home-Bildschirm und tippe dann hier auf „Aktualisieren“. Bleibt es so, stelle im Widget „Automatisch aus der App“ aus und wähle deinen Rang von Hand.", "Put “My rank” on the home screen and then tap “Refresh”. If nothing changes, turn off “Automatically from the app” in the widget and choose your rank by hand."))
                .font(.app(size: 12.5)).foregroundStyle(Theme.muted)
            HStack {
                Button(t("Aktualisieren", "Refresh")) { WidgetSync.push(all: true); DispatchQueue.main.asyncAfter(deadline: .now() + 2) { seen = Bridge.lastSeen } }.font(.app(size: 14, weight: .semibold)).foregroundStyle(Theme.gold)
                Spacer()
                Text(Bridge.ways).font(.system(size: 10, design: .monospaced)).foregroundStyle(Theme.muted.opacity(0.7))
            }
        }
        .padding(16).card(radius: 18)
        .onAppear { seen = Bridge.lastSeen }
    }
}
