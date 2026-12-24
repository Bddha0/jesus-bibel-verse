import SwiftUI

struct HomeView: View {
    @EnvironmentObject var state: AppState
    @AppStorage("lang") private var lang = "de"
    @AppStorage("translation") private var translation = "de"
    @AppStorage("bookmarks") private var bookmarksRaw = ""
    @AppStorage("doneTasks") private var doneRaw = "{}"
    @State private var now = Date()
    @ObservedObject private var game = GameStore.shared

    private var t: Loc { Loc(lang) }
    private var en: Bool { lang != "de" }
    private var bibleEn: Bool { Tr.en(translation) }
    private var verse: DailyVerse { VerseStore.verse(for: now) }

    private var greeting: String {
        let h = Calendar.current.component(.hour, from: now)
        if h < 11 { return t("Guten Morgen", "Good morning") }
        if h < 17 { return t("Schönen Tag", "Good afternoon") }
        return t("Guten Abend", "Good evening")
    }

    private var dateText: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: en ? "en_US" : "de_DE")
        f.dateFormat = en ? "EEEE, d MMMM" : "EEEE, d. MMMM"
        return f.string(from: now)
    }

    private var bookmarked: Bool { bookmarksRaw.split(separator: ",").contains(Substring(verse.id)) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                header
                if let f = Fest.today() { FestCard(fest: f).riseIn(0) }
                UpdateBanner()
                verseCard.riseIn(0)
                churchCard.riseIn(0.08)
                sayingCard.riseIn(0.12)
                taskCard.riseIn(0.16)
                BibleAICard().riseIn(0.2)
                discover.riseIn(0.24)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .tabBarSpace()
        }
        .scrollIndicators(.hidden)
        .background(AppBackground())
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { now = Date() }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text(dateText).font(.app(size: 13, weight: .medium)).foregroundStyle(Theme.muted)
                Text(greeting).font(.app(size: 28, weight: .bold)).foregroundStyle(Theme.text)
            }
            Spacer()
            StreakChip(days: game.streak)
            Button { state.tab = .kalender } label: {
                Image(systemName: "calendar")
            }
            .buttonStyle(RoundIconButtonStyle())
            .accessibilityLabel(t("Kalender öffnen", "Open calendar"))
        }
        .padding(.top, 12)
    }

    private var verseCard: some View {
        ZStack(alignment: .topTrailing) {
            GlowOrb().offset(x: 70, y: -80)
            Image("JesusLinie")
                .resizable().renderingMode(.template).scaledToFit()
                .foregroundStyle(Theme.gold.opacity(0.20))
                .frame(width: 230)
                .offset(x: 70, y: -10)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            RisingLights()
                .frame(height: 220)
                .allowsHitTesting(false)
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 8) {
                    BreathingDot()
                    Eyebrow(text: t("Vers des Tages", "Verse of the day"))
                }
                Text(verse.text(bibleEn))
                    .font(.app(size: verse.text(bibleEn).count > 140 ? 22 : 26, weight: .regular, design: .serif))
                    .foregroundStyle(Theme.text)
                    .lineSpacing(2)
                    .padding(.top, 14)
                    .padding(.bottom, 10)
                    .fixedSize(horizontal: false, vertical: true)
                Text("\(verse.reference(bibleEn)) · \(bibleEn ? "King James" : "Luther 1912")")
                    .font(.app(size: 13)).foregroundStyle(Theme.muted)
                HStack(spacing: 8) {
                    Button(t("Weiterlesen", "Keep reading")) { state.open(verse) }
                        .buttonStyle(PrimaryButtonStyle())
                    Spacer(minLength: 0)
                    NavigationLink { WallpaperView() } label: { Image(systemName: "iphone") }
                        .buttonStyle(RoundIconButtonStyle())
                        .accessibilityLabel(t("Als Wallpaper", "As wallpaper"))
                    Button { toggleBookmark() } label: {
                        Image(systemName: bookmarked ? "bookmark.fill" : "bookmark")
                    }
                    .buttonStyle(RoundIconButtonStyle())
                    .accessibilityLabel(t("Merken", "Save"))
                    ShareLink(item: "„\(verse.text(bibleEn))“ – \(verse.reference(bibleEn))") {
                        Image(systemName: "square.and.arrow.up")
                    }
                    .buttonStyle(RoundIconButtonStyle())
                    .accessibilityLabel(t("Teilen", "Share"))
                }
                .padding(.top, 16)
            }
            .padding(20)
        }
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .card(radius: 28)
    }

    private var churchCard: some View {
        let today = ChurchCalendar.events(on: now).first
        let season = ChurchCalendar.season(for: now)
        return Button { state.tab = .kalender } label: {
            HStack(spacing: 12) {
                Image(systemName: today?.kind == .history ? "clock.arrow.circlepath" : "sparkles")
                    .font(.app(size: 19))
                    .foregroundStyle(Theme.lav)
                    .frame(width: 44, height: 44)
                    .background(Theme.lav.opacity(0.15), in: RoundedRectangle(cornerRadius: 14))
                VStack(alignment: .leading, spacing: 2) {
                    Eyebrow(text: t("Heute im Kirchenjahr", "Today in the church year"), color: Theme.lav)
                    Text(today?.title(en) ?? "\(season.name(en)) – \(season.info(en))")
                        .font(.app(size: 14.5, weight: .semibold))
                        .foregroundStyle(Theme.text)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.app(size: 13, weight: .semibold)).foregroundStyle(Theme.muted)
            }
            .padding(12)
            .card(Theme.lavBg, stroke: Theme.lavLine, radius: 22)
        }
        .buttonStyle(.plain)
    }

    private var taskCard: some View {
        let tasks = GrowTasks.today(now)
        let done = tasks.filter { (GrowTasks.decode(doneRaw)[DayKey.of(now)] ?? []).contains($0.id) }.count
        let next = tasks.first { !(GrowTasks.decode(doneRaw)[DayKey.of(now)] ?? []).contains($0.id) }
        return Button { state.tab = .wachsen } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle().stroke(Theme.sage.opacity(0.2), lineWidth: 5)
                    Circle().trim(from: 0, to: CGFloat(done) / CGFloat(max(1, tasks.count)))
                        .stroke(Theme.sage, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .animation(.easeOut(duration: 0.8), value: done)
                    Text("\(done)/\(tasks.count)").font(.app(size: 12, weight: .bold)).foregroundStyle(Theme.sage)
                }
                .frame(width: 48, height: 48)
                VStack(alignment: .leading, spacing: 2) {
                    Eyebrow(text: t("\(game.rank.de) · Stufe \(game.level)", "\(game.rank.en) · Rank \(game.level)"), color: Theme.sage)
                    Text(next.map { t("Nächste Aufgabe: ", "Next step: ") + $0.title(en) } ?? t("Alle Aufgaben geschafft – stark!", "All steps done – well done!"))
                        .font(.app(size: 14.5, weight: .semibold))
                        .foregroundStyle(Theme.text)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
            }
            .padding(12)
            .card(Theme.sageBg, stroke: Theme.sageLine, radius: 22)
        }
        .buttonStyle(.plain)
    }

    private var sayingCard: some View {
        let s = Sayings.ofTheDay()
        return NavigationLink { SayingsView() } label: {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "quote.opening")
                    .font(.app(size: 17))
                    .foregroundStyle(Theme.lav)
                    .frame(width: 44, height: 44)
                    .background(Theme.lav.opacity(0.15), in: RoundedRectangle(cornerRadius: 14))
                VStack(alignment: .leading, spacing: 4) {
                    Eyebrow(text: t("Spruch des Tages", "Saying of the day"), color: Theme.lav)
                    Text(s.text(en))
                        .font(.app(size: 15, design: .serif))
                        .foregroundStyle(Theme.text)
                        .multilineTextAlignment(.leading)
                        .lineLimit(4)
                    Text(s.by(en)).font(.app(size: 12)).foregroundStyle(Theme.muted)
                }
                Spacer(minLength: 0)
            }
            .padding(12)
            .card(radius: 22)
        }
        .buttonStyle(.plain)
    }

    private var discover: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(t("Entdecken", "Discover"))
                .font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.muted)
                .padding(.top, 6)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                tile(t("Bibel lesen", "Read the Bible"), t("Ganze Bibel, offline", "Whole Bible, offline")) {
                    state.tab = .bibel
                }
                tile(t("Beten", "Pray"), t("Gebete zum Mitsprechen", "Prayers to pray along")) {
                    state.tab = .beten
                }
                NavigationLink { WallpaperView() } label: {
                    tileLabel(t("Wallpaper", "Wallpapers"), t("Für deinen Sperrbildschirm", "For your lock screen"))
                }.buttonStyle(.plain)
                NavigationLink { WidgetInfoView() } label: {
                    tileLabel("Widgets", t("Sperr- & Home-Bildschirm", "Lock & home screen"))
                }.buttonStyle(.plain)
                NavigationLink { SayingsView() } label: {
                    tileLabel(t("Sprüche", "Sayings"), t("\(Sayings.all.count) Worte zum Mitnehmen", "\(Sayings.all.count) words to take along"))
                }.buttonStyle(.plain)
            }
        }
    }

    private func tile(_ title: String, _ sub: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { tileLabel(title, sub) }.buttonStyle(.plain)
    }

    private func tileLabel(_ title: String, _ sub: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.app(size: 14.5, weight: .semibold)).foregroundStyle(Theme.text)
            Text(sub).font(.app(size: 12)).foregroundStyle(Theme.muted).lineLimit(2)
        }
        .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
        .padding(12)
        .card(radius: 18)
    }

    private func toggleBookmark() {
        var list = bookmarksRaw.split(separator: ",").map(String.init)
        if let i = list.firstIndex(of: verse.id) { list.remove(at: i) } else { list.append(verse.id) }
        bookmarksRaw = list.joined(separator: ",")
    }
}


/// Karte für den KI-Chat auf der Startseite.
struct AITeaser: View {
    @AppStorage("lang") private var lang = "de"
    var body: some View {
        let t = L3(lang)
        NavigationLink { ChatView(model: ChatModel.shared, inTab: true) } label: {
            HStack(spacing: 14) {
                Image(systemName: "sparkles").font(.app(size: 20)).foregroundStyle(Theme.onGold)
                    .frame(width: 44, height: 44).background(Theme.gold, in: RoundedRectangle(cornerRadius: 14))
                VStack(alignment: .leading, spacing: 2) {
                    Text(t("Bibel-KI", "Bible AI", "مساعد يسوع")).font(.app(size: 16, weight: .semibold)).foregroundStyle(Theme.text)
                    Text(t("Frag zu Bibel, Gebet und deinen Sorgen", "Ask about the Bible, prayer and your worries", "اسأل عن الكتاب المقدس والصلاة"))
                        .font(.app(size: 12)).foregroundStyle(Theme.muted)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(Theme.muted)
            }
            .padding(14).card(radius: 22)
        }
        .buttonStyle(.plain)
    }
}
