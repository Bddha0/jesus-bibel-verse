import SwiftUI

struct SettingsView: View {
    @AppStorage("lang") private var lang = "de"
    @AppStorage("translation") private var translation = "de"
    @AppStorage("appearance") private var appearance = "dark"
    @AppStorage("reminderOn") private var reminderOn = false
    @AppStorage("reminderMinutes") private var reminderMinutes = 7 * 60
    @State private var confirmReset = false
    @State private var bibleOpen = false
    @State private var showDonate = false
    @ObservedObject private var updater = UpdateChecker.shared
    @State private var resetDone = false
    @State private var askPassword = false
    @State private var password = ""
    @EnvironmentObject private var state: AppState
    @State private var wrongPassword = false
    @AppStorage("faith") private var faith = "christ"
    private var islam: Bool { false }

    private var t: Loc { Loc(lang) }
    private var appVersion: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? ""
        return "\(v) (\(b))"
    }
    private var en: Bool { lang != "de" }

    private func section(_ title: String) -> some View {
        HStack(spacing: 8) {
            CrossIcon(size: 14).foregroundStyle(Theme.gold)
            Text(title.uppercased()).font(.app(size: 12, weight: .bold)).tracking(1.2).foregroundStyle(Theme.gold)
            Rectangle().fill(Theme.gold.opacity(0.25)).frame(height: 1)
        }
        .padding(.top, 8)
    }

    private var reminderTime: Binding<Date> {
        Binding {
            Calendar.current.date(bySettingHour: reminderMinutes / 60, minute: reminderMinutes % 60, second: 0, of: Date()) ?? Date()
        } set: { d in
            let c = Calendar.current.dateComponents([.hour, .minute], from: d)
            reminderMinutes = (c.hour ?? 7) * 60 + (c.minute ?? 0)
            if reminderOn { Reminder.schedule(hour: reminderMinutes / 60, minute: reminderMinutes % 60, en: en) }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(t("Einstellungen", "Settings"))
                    .font(.app(size: 28, weight: .bold)).foregroundStyle(Theme.text)
                    .padding(.top, 12)

                BibleAICard()
                NavigationLink { ContentsView() } label: { MenuRow(icon: "🗂", title: t("Inhalte", "Contents"), sub: t("Quizze, Spiele, Töne, Sprüche, Wallpaper – alles auf einen Blick", "Quizzes, games, sounds, quotes, wallpapers – all in one place")) }.buttonStyle(.plain)
                moreLink("waveform", t("Bibel-KI & Stimme", "Bible AI & voice"), t("KI-Icon, Stimmen, Vorlesen", "AI icon, voices, read aloud"), Theme.gold, .voice)

                Button { state.tab = .toene } label: {
                    MenuRow(icon: "🎧", title: t("Töne", "Sounds"), sub: t("Regen, Feuer, Meer, Aquarium, Nachtmodus", "Rain, fire, sea, aquarium, night mode"))
                }
                .buttonStyle(.plain)
                bibleMenu

                section(t("Aussehen", "Look"))
                VStack(spacing: 8) {
                    moreLink("textformat", t("Darstellung", "Appearance"), t("\(AccentTheme.allCases.count) Farben, \(AppFont.allCases.count) Schriften, Größe, Glas", "\(AccentTheme.allCases.count) colors, \(AppFont.allCases.count) fonts, size, glass"), Theme.gold, .appearance)
                    if let url = CalendarSync.url(en: en) {
                        Link(destination: url) { MenuRow(icon: "📅", title: t("Kalender-Sync", "Calendar sync"), sub: t("Feste und Gedenktage in deinen eigenen Kalender holen", "Bring feasts and memorial days into your own calendar")) }.buttonStyle(.plain)
                    }
                    moreLink("gift", t("Belohnungen", "Rewards"), t("App-Icons, Abzeichen, Kerzen, Freischalt-Code", "App icons, badges, candles, unlock code"), Theme.lav, .rewards)
                    NavigationLink { GuideView() } label: { MenuRow(icon: "💡", title: t("So funktioniert alles", "How everything works"), sub: t("Senfkörner, Ränge, Lesezeit, Nachtmodus", "Seeds, ranks, reading time, night mode")) }.buttonStyle(.plain)
                    moreLink("square.grid.2x2", "Widgets", t("Vers, Kalender, Aufgaben, Rang, Sprüche, Bild", "Verse, calendar, tasks, rank, quotes, picture"), Theme.sage, .widgets)
                    moreLink("paintpalette", t("Wallpaper-Studio", "Wallpaper studio"), t("Eigene Bilder mit Versen, Schriften, Emojis", "Your own pictures with verses, fonts, emojis"), Theme.gold, .studio)
                    moreLink("photo.on.rectangle", "Wallpaper", t("Über 70 Motive", "More than 70 designs"), Theme.rose, .wallpaper)
                }
                segmented(t("Modus", "Mode"),
                          [("light", t("Hell", "Light")), ("dark", t("Dunkel", "Dark")), ("system", "System")], $appearance)

                section(t("Glaube im Alltag", "Faith every day"))
                VStack(spacing: 8) {
                    moreLink("clock.arrow.2.circlepath", t("Wie oft neue Verse?", "How often new verses?"),
                             t("Alle 30 Min., stündlich, 3× am Tag …", "Every 30 min, hourly, 3× a day …"), Theme.lav, .frequency)
                    moreLink("quote.opening", t("Sprüche", "Sayings"), t("\(Sayings.all.count) Worte mit Quelle", "\(Sayings.all.count) words with source"), Theme.sage, .sayings)
                }
                group(t("Erinnerung", "Reminder")) {
                    Toggle(isOn: $reminderOn) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(t("Tagesvers als Mitteilung", "Daily verse notification"))
                                .font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.text)
                            Text(t("Jeden Tag zur gleichen Zeit", "Every day at the same time"))
                                .font(.app(size: 12)).foregroundStyle(Theme.muted)
                        }
                    }
                    .tint(Theme.gold)
                    .frame(minHeight: 52)
                    .onChange(of: reminderOn) { _, on in
                        if on { Reminder.schedule(hour: reminderMinutes / 60, minute: reminderMinutes % 60, en: en) }
                        else { Reminder.cancel() }
                    }
                    if reminderOn {
                        Divider().overlay(Theme.line)
                        DatePicker(t("Uhrzeit", "Time"), selection: reminderTime, displayedComponents: .hourAndMinute)
                            .frame(minHeight: 50)
                    }
                }

                section("App")
                segmented(t("Sprache", "Language"), AppLang.options, $lang)
                Text(t("Töne: echte Aufnahmen von alex36917, Garuda1982, Luftrum, juskiddink, matucha, Benboncan, caquet, straget, csengeri, dobroide, Leandros.Ntounis, Bosk1 (freesound.org, CC BY), j1987, Tim_Verberne, bsyapril88, jakobhandersen, Sam80, gynation, Borys_Kozielski, kvgarlic, Falcet, gluckose, felix.blume, Polmantz, chrscrwfrd18, daveincamas, klangfabrik, toiletrolltube (freesound.org, CC0) und Lisa Redfern (soundbible.com, gemeinfrei). Bearbeitet und gemischt; Autobahn in der Ferne und Tiefes Rauschen sind selbst gemacht. Videos (Wikimedia Commons, gekürzt): free video library, underwatercam, Robert Davenport, MoneySavingVideos, sterwing (CC BY 3.0), G. Edward Johnson (CC BY 4.0), Mateus2019 (CC BY 3.0 DE), Extemporalist, slavikfi, Eraevsky, Benoît Prieur, JaredMcKenzie, CorraleH, WKA Zisan (CC0), Sora/OpenAI (Public Domain, KI-Video). Übrige Szenen: eigene Animationen. Tierstimmen im Spiel: opengameart.org (CC0), U.S. National Park Service und Nicolas Germain (gemeinfrei).",
                       "Sounds: real recordings by alex36917, Garuda1982, Luftrum, juskiddink, matucha, Benboncan, caquet, straget, csengeri, dobroide, Leandros.Ntounis, Bosk1 (freesound.org, CC BY), j1987, Tim_Verberne, bsyapril88, jakobhandersen, Sam80, gynation, Borys_Kozielski, kvgarlic, Falcet, gluckose, felix.blume, Polmantz, chrscrwfrd18, daveincamas, klangfabrik, toiletrolltube (freesound.org, CC0) and Lisa Redfern (soundbible.com, public domain). Edited and mixed; Distant motorway and Deep noise are our own. Videos (Wikimedia Commons, shortened): free video library, underwatercam, Robert Davenport, MoneySavingVideos, sterwing (CC BY 3.0), G. Edward Johnson (CC BY 4.0), Mateus2019 (CC BY 3.0 DE), Extemporalist, slavikfi, Eraevsky, Benoît Prieur, JaredMcKenzie, CorraleH, WKA Zisan (CC0), Sora/OpenAI (public domain, AI video). Other scenes: our own animations. Animal voices in the game: opengameart.org (CC0), U.S. National Park Service and Nicolas Germain (public domain)."))
                    .font(.app(size: 11)).foregroundStyle(Theme.muted)
                    .padding(.horizontal, 4)
                Text(t("Bibeltexte offline: Luther 1912, Elberfelder 1905, Schlachter 1951, King James, World English Bible, American Standard 1901, Darby 1889 (gemeinfrei). Luther 2017 und Schlachter 2000 werden online über bibleserver.com angezeigt. Alle Daten bleiben auf deinem iPhone.",
                       "Offline Bible texts: Luther 1912, Elberfelder 1905, Schlachter 1951, King James, World English Bible, American Standard 1901, Darby 1889 (public domain). Luther 2017 and Schlachter 2000 are shown online via bibleserver.com. All data stays on your iPhone."))
                    .font(.app(size: 12)).foregroundStyle(Theme.muted)
                    .padding(.horizontal, 4)
                group(t("App & Updates", "App & updates")) {
                    HStack {
                        CrossIcon(size: 22).foregroundStyle(Theme.gold)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Jesus – Bibel & Verse").font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.text)
                            Text(t("Version \(appVersion)", "Version \(appVersion)")).font(.app(size: 12)).foregroundStyle(Theme.muted)
                        }
                        Spacer()
                    }
                    .padding(.vertical, 8)
                    Divider().overlay(Theme.line)
                    VStack(alignment: .leading, spacing: 10) {
                        if let pause = updater.pausedUntil, pause > Date() {
                            Text(t("Zu viele Update-Abfragen – GitHub macht Pause bis \(pause.formatted(date: .omitted, time: .shortened)) Uhr. Die App läuft ganz normal weiter.",
                                   "Too many update checks – GitHub needs a break until \(pause.formatted(date: .omitted, time: .shortened)). The app works as usual."))
                                .font(.app(size: 13)).foregroundStyle(Theme.muted)
                        }
                        if updater.hasUpdate, let v = updater.latest {
                            Label(t("Version \(v) ist verfügbar!", "Version \(v) is available!"), systemImage: "sparkles")
                                .font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.gold)
                            if !updater.notes.isEmpty {
                                Text(updater.notes).font(.app(size: 12.5)).foregroundStyle(Theme.muted).lineLimit(8)
                            }
                            Button { updater.openInSideStore() } label: {
                                Label(t("Neue Version herunterladen", "Download new version"), systemImage: "arrow.down.circle")
                            }
                            .buttonStyle(PrimaryButtonStyle())
                        } else if updater.latest != nil {
                            Label(t("Du hast die neueste Version.", "You have the latest version."), systemImage: "checkmark.seal")
                                .font(.app(size: 14)).foregroundStyle(Theme.sage)
                        } else if updater.lastError {
                            Text(t("Keine Verbindung zu GitHub.", "Couldn't reach GitHub."))
                                .font(.app(size: 13)).foregroundStyle(Theme.muted)
                        }
                        Button {
                            Task { await updater.check() }
                        } label: {
                            HStack {
                                Label(t("Nach Updates suchen", "Check for updates"), systemImage: "arrow.triangle.2.circlepath")
                                Spacer()
                                if updater.checking { ProgressView() }
                            }
                            .font(.app(size: 15)).foregroundStyle(Theme.gold)
                        }
                        Button { updater.addSourceToSideStore() } label: {
                            HStack {
                                Label(t("Alle Versionen auf GitHub", "All versions on GitHub"), systemImage: "arrow.up.right.square")
                                Spacer()
                            }
                            .font(.app(size: 15)).foregroundStyle(Theme.gold)
                        }
                    }
                    .padding(.vertical, 10)
                    Divider().overlay(Theme.line)
                    Button(role: .destructive) { confirmReset = true } label: {
                        HStack {
                            Label(t("Fortschritt & Statistik zurücksetzen", "Reset progress & statistics"), systemImage: "arrow.counterclockwise")
                            Spacer()
                            if resetDone { Image(systemName: "checkmark").foregroundStyle(Theme.sage) }
                        }
                        .font(.app(size: 15)).foregroundStyle(Theme.rose)
                        .padding(.vertical, 10)
                    }
                    .confirmationDialog(t("Wirklich alles zurücksetzen?", "Really reset everything?"), isPresented: $confirmReset, titleVisibility: .visible) {
                        Button(t("Alles zurücksetzen", "Reset everything"), role: .destructive) {
                            GameStore.shared.resetAll()
                            withAnimation { resetDone = true }
                        }
                        Button(t("Abbrechen", "Cancel"), role: .cancel) {}
                    } message: {
                        Text(t("Stufen, Senfkörner, Statistik, Abzeichen und Freischaltungen beginnen wieder bei null. Gebete, Gebetstagebuch und Bilder bleiben.",
                               "Ranks, seeds, statistics, badges and unlocks start from zero. Prayers, journal and pictures stay.")
                             + " " + L3(lang)("Gilt nur für den aktuellen Bereich.", "Only affects the current area.", "يخص القسم الحالي فقط."))
                    }
                }

                if let donate = Donate.url {
                    Button("☕ " + t("Hier spenden", "Donate here")) { showDonate = true }
                        .font(.app(size: 13)).foregroundStyle(Theme.muted)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .sheet(isPresented: $showDonate) { DonateView(url: donate) }
                }

                Text("Jesus – Bibel & Verse v\(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "")")
                    .font(.app(size: 12, weight: .semibold)).foregroundStyle(Theme.muted)
                    .padding(.horizontal, 4)

                // Kleingedrucktes mit verstecktem Zugang zum KI-Schlüssel
                VStack(alignment: .leading, spacing: 6) {
                    Text(t("Nutzungshinweise: Die Bibel-KI ist ein Hilfsmittel und ersetzt weder Bibel noch Seelsorge. Bibeltexte gemeinfrei bzw. online über bibleserver.com. Erweiterte Einstellungen (eigener KI-Schlüssel) sind mit Passwort geschützt – das Passwort gibt es auf Anfrage über GitHub.",
                           "Terms: the Bible AI is a help and replaces neither the Bible nor pastoral care. Bible texts public domain or online via bibleserver.com. Advanced settings (own AI key) are password protected – ask for the password via GitHub."))
                        .font(.app(size: 10)).foregroundStyle(Theme.muted.opacity(0.8))
                    Button(t("Erweitert", "Advanced")) { password = ""; askPassword = true }
                        .font(.app(size: 10, weight: .semibold)).foregroundStyle(Theme.muted.opacity(0.7))
                }
                .padding(.horizontal, 4).padding(.top, 4)
            }
            .padding(.horizontal, 20)
            .tabBarSpace()
        }
        .scrollIndicators(.hidden)
        .background(AppBackground())
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(for: SettingsRoute.self) { r in
            switch r {
            case .voice: VoiceSettingsView()
            case .appearance: AppearanceView()
            case .rewards: RewardsView()
            case .widgets: WidgetInfoView()
            case .studio: StudioView()
            case .wallpaper: WallpaperView()
            case .frequency: FrequencyView()
            case .sayings: SayingsView()
            case .keys: AISettingsView()
            }
        }
        .alert(t("Passwort", "Password"), isPresented: $askPassword) {
            SecureField(t("Passwort", "Password"), text: $password)
            Button(t("Öffnen", "Open")) {
                if password == "Jesus2026" { state.settingsPath.append(.keys) } else { wrongPassword = true }
            }
            Button(t("Abbrechen", "Cancel"), role: .cancel) {}
        } message: {
            Text(t("Für den eigenen KI-Schlüssel.", "For your own AI key."))
        }
        .alert(t("Falsches Passwort", "Wrong password"), isPresented: $wrongPassword) {
            Button("OK", role: .cancel) {}
        }
    }

    /// Bibel-Übersetzung als eigenes Menü zum Auf- und Zuklappen
    private var bibleMenu: some View {
        VStack(spacing: 0) {
            Button { withAnimation(.snappy) { bibleOpen.toggle() } } label: {
                HStack(spacing: 12) {
                    Text("📖").font(.system(size: 20)).frame(width: 40, height: 40).background(Theme.gold.opacity(0.15), in: RoundedRectangle(cornerRadius: 12))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(t("Bibel-Übersetzung", "Bible translation")).font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.text)
                        Text(Tr.name(translation)).font(.app(size: 12)).foregroundStyle(Theme.muted)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.down").font(.system(size: 13)).foregroundStyle(Theme.muted)
                        .rotationEffect(.degrees(bibleOpen ? 180 : 0))
                }
                .padding(12)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(bibleOpen ? t("aufgeklappt", "expanded") : t("zugeklappt", "collapsed"))
            if bibleOpen { bibleList.padding(.horizontal, 16).padding(.bottom, 6) }
        }
        .card(radius: 18)
    }

    private var bibleList: some View {
        VStack(spacing: 0) {
            radio("Luther 1912 · offline", translation == "de") { translation = "de" }
            Divider().overlay(Theme.line)
            radio("Elberfelder 1905 · offline", translation == "elb") { translation = "elb" }
            Divider().overlay(Theme.line)
            radio("Schlachter 1951 · offline", translation == "sch") { translation = "sch" }
            Divider().overlay(Theme.line)
            radio("King James Version (English) · offline", translation == "en") { translation = "en" }
            Divider().overlay(Theme.line)
            radio("World English Bible (English) · offline", translation == "web") { translation = "web" }
            Divider().overlay(Theme.line)
            radio("American Standard 1901 (English) · offline", translation == "asv") { translation = "asv" }
            Divider().overlay(Theme.line)
            radio("Darby 1889 (English) · offline", translation == "dby") { translation = "dby" }
            Divider().overlay(Theme.line)
            radio(t("Luther 2017 · online", "Luther 2017 · online"), translation == "lu17") { translation = "lu17" }
            Divider().overlay(Theme.line)
            radio(t("Schlachter 2000 · online", "Schlachter 2000 · online"), translation == "slt") { translation = "slt" }
        }
    }

    private func group<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: title, color: Theme.muted)
            VStack(spacing: 0) { content() }
                .padding(.horizontal, 16)
                .card(radius: 20)
        }
    }

    private func radio(_ title: String, _ on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title).font(.app(size: 15)).foregroundStyle(Theme.text)
                Spacer()
                Image(systemName: on ? "largecircle.fill.circle" : "circle")
                    .font(.app(size: 20)).foregroundStyle(on ? Theme.gold : Theme.muted)
            }
            .frame(minHeight: 50)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func segmented(_ title: String, _ options: [(String, String)], _ value: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: title, color: Theme.muted)
            HStack(spacing: 4) {
                ForEach(options.indices, id: \.self) { i in
                    let opt = options[i]
                    let on = value.wrappedValue == opt.0
                    Button { withAnimation(.snappy) { value.wrappedValue = opt.0 } } label: {
                        Text(opt.1)
                            .font(.app(size: 14, weight: on ? .semibold : .medium))
                            .frame(maxWidth: .infinity, minHeight: 42)
                            .foregroundStyle(on ? Theme.onGold : Theme.muted)
                            .background(on ? Theme.gold : .clear, in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
            .padding(4)
            .card(radius: 25)
        }
    }

    private func moreLink(_ icon: String, _ title: String, _ sub: String, _ color: Color, _ route: SettingsRoute) -> some View {
        NavigationLink(value: route) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.app(size: 18)).foregroundStyle(color)
                    .frame(width: 42, height: 42)
                    .background(color.opacity(0.15), in: RoundedRectangle(cornerRadius: 13))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.text)
                    Text(sub).font(.app(size: 12)).foregroundStyle(Theme.muted)
                }
                Spacer()
                Image(systemName: "chevron.right").font(.app(size: 13, weight: .semibold)).foregroundStyle(Theme.muted)
            }
            .padding(12)
            .card(radius: 20)
        }
        .buttonStyle(.plain)
    }
}
