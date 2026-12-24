import SwiftUI

extension GrowTasks {
    static func streak(_ raw: String, now: Date = Date()) -> Int {
        GameStore.shared.streak
    }
}

/// Wöchentliche Herausforderung
struct WeeklyChallenge {
    let counter: String
    let goal: Int
    let de: String
    let en: String
    let xp: Int
    func title(_ en: Bool) -> String { en ? self.en : de }

    static let all: [WeeklyChallenge] = [
        WeeklyChallenge(counter: "read", goal: 7, de: "Lies diese Woche 7 Kapitel", en: "Read 7 chapters this week", xp: 150),
        WeeklyChallenge(counter: "pray", goal: 7, de: "Bete diese Woche 7-mal", en: "Pray 7 times this week", xp: 150),
        WeeklyChallenge(counter: "task", goal: 10, de: "Schaffe 10 Aufgaben diese Woche", en: "Complete 10 tasks this week", xp: 150),
        WeeklyChallenge(counter: "still", goal: 3, de: "3-mal Stille Zeit diese Woche", en: "3 quiet times this week", xp: 150),
        WeeklyChallenge(counter: "quiz", goal: 5, de: "Spiele diese Woche 5 Tagesquizze", en: "Play 5 daily quizzes this week", xp: 180)
    ]

    static var current: WeeklyChallenge {
        let w = GrowTasks.weekNumber()
        return all[((w % all.count) + all.count) % all.count]
    }

    /// Fortschritt dieser Woche (Zähler seit Wochenbeginn)
    static func progress(_ game: GameStore) -> Int {
        let c = current
        let key = "wk.\(GrowTasks.weekNumber()).\(c.counter)"
        let startKey = key + ".start"
        let d = UserDefaults.standard
        if d.object(forKey: startKey) == nil { d.set(game.count(c.counter), forKey: startKey) }
        return max(0, game.count(c.counter) - d.integer(forKey: startKey))
    }

    static func checkReward(_ game: GameStore) {
        let c = current
        if progress(game) >= c.goal {
            game.award(c.xp, once: "week.\(GrowTasks.weekNumber())")
        }
    }
}

struct GrowView: View {
    @AppStorage("lang") private var lang = "de"
    @AppStorage("doneTasks") private var doneRaw = "{}"
    @ObservedObject private var game = GameStore.shared
    @State private var openTask: GrowTask? = nil
    private var t: Loc { Loc(lang) }
    private var en: Bool { lang != "de" }

    private var todayKey: String { DayKey.of(Date()) }
    private var doneToday: [Int] { GrowTasks.decode(doneRaw)[todayKey] ?? [] }

    var body: some View {
        let tasks = GrowTasks.today()
        let doneCount = tasks.filter { doneToday.contains($0.id) }.count
        let ch = WeeklyChallenge.current
        let chProg = min(ch.goal, WeeklyChallenge.progress(game))

        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(t("Kleine Schritte, jeden Tag", "Small steps, every day"))
                            .font(.app(size: 13, weight: .medium)).foregroundStyle(Theme.muted)
                        Text(t("Näher zu Jesus finden", "Finding Jesus"))
                            .font(.app(size: 28, weight: .bold)).foregroundStyle(Theme.text)
                    }
                    Spacer()
                    StreakChip(days: game.streak)
                }
                .padding(.top, 12)

                rankCard.riseIn(0)

                HStack {
                    Text(t("Heute · \(doneCount) von \(tasks.count)", "Today · \(doneCount) of \(tasks.count)"))
                        .font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.muted)
                    Spacer()
                    Text(t("+\(GrowTasks.xpPerTask) je Aufgabe", "+\(GrowTasks.xpPerTask) each"))
                        .font(.app(size: 12, weight: .semibold)).foregroundStyle(Theme.sage)
                }
                VStack(spacing: 8) {
                    let nextID = tasks.first { !doneToday.contains($0.id) }?.id
                    ForEach(tasks) { task in
                        let done = doneToday.contains(task.id)
                        let isNext = task.id == nextID
                        Button { openTask = task } label: {
                            HStack(spacing: 12) {
                                Image(systemName: done ? "checkmark.circle.fill" : task.icon)
                                    .font(.app(size: done ? 26 : 18))
                                    .foregroundStyle(done ? Theme.sage : (isNext ? Theme.gold : Theme.muted))
                                    .frame(width: 30)
                                    .symbolEffect(.bounce, value: done)
                                VStack(alignment: .leading, spacing: 2) {
                                    if isNext {
                                        Text(t("ALS NÄCHSTES", "UP NEXT")).font(.app(size: 10, weight: .bold)).tracking(0.8)
                                            .foregroundStyle(Theme.gold)
                                    }
                                    Text(task.title(en)).font(.app(size: 15, weight: .semibold))
                                        .foregroundStyle(done ? Theme.muted : Theme.text)
                                        .strikethrough(done)
                                        .multilineTextAlignment(.leading)
                                    Text(task.sub(en)).font(.app(size: 12)).foregroundStyle(Theme.muted)
                                }
                                Spacer()
                                if done {
                                    Text(t("Geschafft", "Done")).font(.app(size: 11.5, weight: .bold)).foregroundStyle(Theme.sage)
                                } else {
                                    VStack(alignment: .trailing, spacing: 2) {
                                        Text("+\(GrowTasks.xpPerTask)").font(.app(size: 12, weight: .bold)).foregroundStyle(Theme.sage)
                                        Image(systemName: "chevron.right").font(.app(size: 12, weight: .semibold)).foregroundStyle(Theme.muted)
                                    }
                                }
                            }
                            .padding(.horizontal, 14).padding(.vertical, 12).frame(minHeight: 66)
                            .card(isNext ? Theme.goldSoft : Theme.card, stroke: isNext ? Theme.gold.opacity(0.45) : Theme.line, radius: 18)
                            .opacity(done ? 0.75 : 1)
                        }
                        .buttonStyle(.plain)
                        .sensoryFeedback(.success, trigger: done)
                    }
                    if doneCount == tasks.count {
                        Label(t("Alle 3 geschafft – zusammen 200 Senfkörner!", "All 3 done – 200 seeds in total!"), systemImage: "sparkles")
                            .font(.app(size: 13.5, weight: .semibold)).foregroundStyle(Theme.gold)
                            .frame(maxWidth: .infinity).padding(.vertical, 6)
                    }
                }
                .riseIn(0.1)

                QuizTeaser().riseIn(0.12)

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Eyebrow(text: t("Wochen-Challenge", "Weekly challenge"), color: Theme.lav)
                        Spacer()
                        Text("+\(ch.xp)").font(.app(size: 12, weight: .bold)).foregroundStyle(Theme.lav)
                    }
                    Text(ch.title(en)).font(.app(size: 17, weight: .semibold)).foregroundStyle(Theme.text)
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Theme.lav.opacity(0.18))
                            Capsule().fill(Theme.lav).frame(width: geo.size.width * CGFloat(chProg) / CGFloat(max(1, ch.goal)))
                                .animation(.easeOut(duration: 0.8), value: chProg)
                        }
                    }
                    .frame(height: 8)
                    Text("\(chProg) / \(ch.goal)").font(.app(size: 12)).foregroundStyle(Theme.muted)
                }
                .padding(18)
                .card(Theme.lavBg, stroke: Theme.lavLine, radius: 24)
                .riseIn(0.15)

                Text(t("Werkzeuge", "Tools"))
                    .font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.muted)
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                    tool("Stille Zeit", "Quiet time", "leaf", Theme.sage) { SilenceView() }
                    tool("Gebetstagebuch", "Prayer journal", "heart.text.square", Theme.rose) { PrayerJournalView() }
                    tool("Leseplan", "Reading plan", "calendar", Theme.lav) { ReadingPlanView() }
                    tool("Quiz des Tages", "Daily quiz", "questionmark.bubble", Theme.lav) { DailyQuizView() }
                    tool("Propheten-Quiz", "Prophet quiz", "scroll", Theme.gold) { ProphetQuizView() }
                    tool("Bibel-Quiz", "Bible quiz", "flame", Theme.rose) { BigQuizView() }
                    tool("Spiele", "Games", "gamecontroller", Theme.gold) { GamesView() }
                    tool("Alle 40 Stufen", "All 40 ranks", "stairs", Theme.gold) { RanksView() }
                    tool("Belohnungen", "Rewards", "gift", Theme.gold) { RewardsView() }
                    tool("Statistik", "Statistics", "chart.bar", Theme.sage) { StatsView() }
                }
                .riseIn(0.2)
            }
            .padding(.horizontal, 20)
            .tabBarSpace()
        }
        .scrollIndicators(.hidden)
        .background(AppBackground())
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { WeeklyChallenge.checkReward(game) }
        .sheet(item: $openTask) { task in
            TaskSheet(task: task, done: doneToday.contains(task.id)) { complete(task) }
        }
    }

    static func number(_ n: Int, _ en: Bool) -> String { n.formatted(.number.locale(Locale(identifier: en ? "en_US" : "de_DE"))) }

    private var rankCard: some View {
        let r = game.rank
        let next = game.nextRank
        return NavigationLink { RanksView() } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Eyebrow(text: t("Stufe \(r.level) von 40", "Rank \(r.level) of 40"), color: Theme.sage)
                        Text(r.name(en)).font(.app(size: 24, weight: .bold)).foregroundStyle(Theme.text)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 0) {
                        Text("🌱 " + Self.number(game.xp, en)).font(.app(size: 21, weight: .bold)).foregroundStyle(Theme.gold)
                            .contentTransition(.numericText())
                        Text(t("Senfkörner insgesamt", "seeds in total")).font(.app(size: 11)).foregroundStyle(Theme.muted)
                        Text(t("(\(Self.number(game.seeds, en)) zum Einlösen)", "(\(Self.number(game.seeds, en)) to spend)")).font(.app(size: 11)).foregroundStyle(Theme.muted)
                    }
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Theme.sage.opacity(0.2))
                        Capsule().fill(LinearGradient(colors: [Theme.sage, Theme.gold], startPoint: .leading, endPoint: .trailing))
                            .frame(width: max(8, geo.size.width * game.progress))
                            .animation(.easeOut(duration: 1), value: game.progress)
                    }
                }
                .frame(height: 9)
                if game.finalReady {
                    Text(t("Abschlusstest für „\(Ranks.rank(game.faith == .islam ? 20 : 40, faith: game.faith).de)“ ist bereit!", "Final test for \"\(Ranks.rank(game.faith == .islam ? 20 : 40, faith: game.faith).en)\" is ready!"))
                        .font(.app(size: 12, weight: .semibold)).foregroundStyle(Theme.gold)
                } else if let next {
                    Text(t("Noch \(Self.number(next.xp - game.xp, en)) bis „\(next.name(false))“", "\(Self.number(next.xp - game.xp, en)) to go until \"\(next.name(true))\""))
                        .font(.app(size: 12)).foregroundStyle(Theme.muted)
                    Text(game.todaySeeds >= GameStore.dayLimit
                         ? t("Heute alle \(GameStore.dayLimit) Senfkörner geschafft – morgen geht es weiter.", "All \(GameStore.dayLimit) seeds for today collected – come back tomorrow.")
                         : t("Heute \(game.todaySeeds) von \(GameStore.dayLimit) Senfkörnern", "Today \(game.todaySeeds) of \(GameStore.dayLimit) seeds"))
                        .font(.app(size: 12, weight: .medium)).foregroundStyle(Theme.gold)
                } else {
                    Text(t("Höchste Stufe erreicht – Prophet!", "Highest rank reached – Prophet!"))
                        .font(.app(size: 12, weight: .semibold)).foregroundStyle(Theme.gold)
                }
                RankStrip(level: r.level)
                    .padding(.top, 4)
            }
            .padding(18)
            .card(Theme.sageBg, stroke: Theme.sageLine, radius: 26)
        }
        .buttonStyle(.plain)
    }

    private func tool<D: View>(_ de: String, _ enT: String, _ icon: String, _ color: Color, @ViewBuilder dest: @escaping () -> D) -> some View {
        NavigationLink { dest() } label: {
            HStack(spacing: 10) {
                Image(systemName: icon).font(.app(size: 16)).foregroundStyle(color)
                    .frame(width: 36, height: 36)
                    .background(color.opacity(0.15), in: RoundedRectangle(cornerRadius: 11))
                Text(t(de, enT)).font(.app(size: 14, weight: .semibold)).foregroundStyle(Theme.text)
                    .lineLimit(2).minimumScaleFactor(0.85)
                Spacer(minLength: 0)
            }
            .padding(10)
            .frame(minHeight: 58)
            .card(radius: 18)
        }
        .buttonStyle(.plain)
    }

    private func complete(_ task: GrowTask) {
        var map = GrowTasks.decode(doneRaw)
        var list = map[todayKey] ?? []
        guard !list.contains(task.id) else { return }
        list.append(task.id)
        map[todayKey] = list
        withAnimation(.spring) { doneRaw = GrowTasks.encode(map) }
        game.award(GrowTasks.xpPerTask, once: "task.\(todayKey).\(task.id)", counter: "task")
        if GrowTasks.today().allSatisfy({ list.contains($0.id) }) {
            game.award(20, once: "allday.\(todayKey)")
        }
        game.checkStreakBadge()
        WeeklyChallenge.checkReward(game)
    }
}

/// Kleine Leiste: vorherige, aktuelle und kommende Stufen
struct RankStrip: View {
    let level: Int
    @AppStorage("lang") private var lang = "de"
    var body: some View {
        let start = max(1, min(15, level - 2))
        let range = Array(start...min(20, start + 5))
        HStack(alignment: .top, spacing: 0) {
            ForEach(range, id: \.self) { l in
                let r = Ranks.rank(l)
                VStack(spacing: 5) {
                    ZStack {
                        Circle().fill(l < level ? Theme.gold : (l == level ? Theme.bg : Theme.line))
                            .frame(width: l == level ? 22 : 15, height: l == level ? 22 : 15)
                        if l == level { Circle().stroke(Theme.gold, lineWidth: 3).frame(width: 22, height: 22) }
                    }
                    .frame(height: 22)
                    Text(r.name(lang != "de"))
                        .font(.app(size: 9.5, weight: l == level ? .bold : .medium))
                        .foregroundStyle(l <= level ? Theme.text : Theme.muted)
                        .lineLimit(2).multilineTextAlignment(.center)
                        .minimumScaleFactor(0.8)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .background(alignment: .top) {
            Rectangle().fill(Theme.line).frame(height: 2).padding(.horizontal, 24).padding(.top, 10)
        }
    }
}

struct StreakChip: View {
    let days: Int
    @State private var info = false
    @AppStorage("lang") private var lang = "de"
    var body: some View {
        Button { info = true } label: { chip }
            .buttonStyle(.plain)
            .sheet(isPresented: $info) {
                let t = Loc(lang)
                VStack(spacing: 14) {
                    Image(systemName: "flame.fill").font(.app(size: 52)).foregroundStyle(Theme.gold)
                    Text(t("\(days) Tage in Folge", "\(days) days in a row")).font(.app(size: 26, weight: .bold)).foregroundStyle(Theme.text)
                    Text(t("Deine Glaubens-Flamme zählt, an wie vielen Tagen hintereinander du die App geöffnet und etwas gelesen, gebetet oder eine Aufgabe gemacht hast. Komm morgen wieder, damit sie weiter brennt!",
                           "Your faith flame counts how many days in a row you opened the app and read, prayed or did a task. Come back tomorrow to keep it burning!"))
                        .font(.app(size: 15)).foregroundStyle(Theme.muted).multilineTextAlignment(.center)
                    Text(t("„Lasset uns aber Gutes tun und nicht müde werden.“ – Galater 6,9 (Luther 1912)", "\"Let us not be weary in well doing.\" – Galatians 6:9 (KJV)"))
                        .font(.app(size: 14, design: .serif)).italic().foregroundStyle(Theme.gold).multilineTextAlignment(.center)
                }
                .padding(28)
                .presentationDetents([.medium])
                .presentationBackground(Theme.bg)
            }
    }

    private var chip: some View {
        HStack(spacing: 5) {
            Image(systemName: "flame.fill").foregroundStyle(Theme.gold)
                .symbolEffect(.pulse)
            Text("\(days)").font(.app(size: 15, weight: .bold)).foregroundStyle(Theme.gold)
                .contentTransition(.numericText())
        }
        .padding(.horizontal, 12).frame(height: 38)
        .card(radius: 19)
        .accessibilityLabel((UserDefaults.standard.string(forKey: "lang") ?? "de") == "de" ? "\(days) Tage in Folge" : "\(days) days in a row")
    }
}


/// Karte „Quiz des Tages“ – für beide Bereiche.
struct QuizTeaser: View {
    @ObservedObject private var game = GameStore.shared
    @AppStorage("lang") private var lang = "de"
    var body: some View {
        let t = Loc(lang)
        let done = game.hasAwarded("quiz.\(DayKey.of(Date()))")
        NavigationLink { DailyQuizView() } label: {
            HStack(spacing: 14) {
                Image(systemName: done ? "checkmark.seal.fill" : "questionmark.bubble.fill")
                    .font(.app(size: 22)).foregroundStyle(done ? Theme.sage : Theme.lav)
                    .frame(width: 46, height: 46)
                    .background((done ? Theme.sage : Theme.lav).opacity(0.15), in: RoundedRectangle(cornerRadius: 14))
                VStack(alignment: .leading, spacing: 2) {
                    Text(t("Quiz des Tages", "Quiz of the day")).font(.app(size: 15.5, weight: .semibold)).foregroundStyle(Theme.text)
                    Text(done ? t("Heute geschafft – morgen neue Fragen", "Done today – new questions tomorrow")
                              : t("5 Fragen · bis zu +25 · übt für den Abschlusstest", "5 questions · up to +25 · practice for the final test"))
                        .font(.app(size: 12)).foregroundStyle(Theme.muted)
                }
                Spacer()
                Image(systemName: "chevron.right").font(.app(size: 13, weight: .semibold)).foregroundStyle(Theme.muted)
            }
            .padding(14)
            .card(radius: 20)
        }
        .buttonStyle(.plain)
    }
}
