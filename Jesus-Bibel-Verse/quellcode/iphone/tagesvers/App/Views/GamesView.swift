import SwiftUI

// MARK: - Kleine christliche Spiele (Vers-Puzzle, Bibelbücher ordnen, Licht der Welt)

struct GameVerse { let de: String; let en: String; let refDe: String; let refEn: String }

enum GameVerses {
    static let all: [GameVerse] = [
        GameVerse(de: "Der HERR ist mein Hirte; mir wird nichts mangeln.", en: "The Lord is my shepherd; I shall not want.", refDe: "Psalm 23,1", refEn: "Psalm 23:1"),
        GameVerse(de: "Ihr seid das Licht der Welt.", en: "Ye are the light of the world.", refDe: "Matthäus 5,14", refEn: "Matthew 5:14"),
        GameVerse(de: "Ich vermag alles durch den, der mich mächtig macht, Christus.", en: "I can do all things through Christ which strengtheneth me.", refDe: "Philipper 4,13", refEn: "Philippians 4:13"),
        GameVerse(de: "Ich bin der Weg und die Wahrheit und das Leben.", en: "I am the way, the truth, and the life.", refDe: "Johannes 14,6", refEn: "John 14:6"),
        GameVerse(de: "Kommet her zu mir alle, die ihr mühselig und beladen seid; ich will euch erquicken.", en: "Come unto me, all ye that labour and are heavy laden, and I will give you rest.", refDe: "Matthäus 11,28", refEn: "Matthew 11:28"),
        GameVerse(de: "Nun aber bleibt Glaube, Hoffnung, Liebe, diese drei; aber die Liebe ist die größte unter ihnen.", en: "And now abideth faith, hope, charity, these three; but the greatest of these is charity.", refDe: "1. Korinther 13,13", refEn: "1 Corinthians 13:13"),
        GameVerse(de: "Verlaß dich auf den HERRN von ganzem Herzen und verlaß dich nicht auf deinen Verstand.", en: "Trust in the Lord with all thine heart; and lean not unto thine own understanding.", refDe: "Sprüche 3,5", refEn: "Proverbs 3:5"),
        GameVerse(de: "Also hat Gott die Welt geliebt, daß er seinen eingeborenen Sohn gab.", en: "For God so loved the world, that he gave his only begotten Son.", refDe: "Johannes 3,16", refEn: "John 3:16")
    ]
}

struct GamesView: View {
    @AppStorage("lang") private var lang = "de"
    @EnvironmentObject private var state: AppState
    var body: some View {
        let t = Loc(lang)
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(t("Spiele", "Games")).font(.app(size: 28, weight: .bold)).foregroundStyle(Theme.text)
                Text(t("Spielerisch die Bibel kennenlernen. Je gewonnenem Spiel 1–2 Senfkörner (je nach Schwierigkeit), bis zu 10 am Tag.", "Get to know the Bible playfully. 1–2 seeds per win depending on difficulty, up to 10 a day."))
                    .font(.app(size: 13)).foregroundStyle(Theme.muted)
                Button { state.tab = .tier } label: {
                    MenuRow(icon: "🐑", title: t("Arche-Freunde", "Ark Friends"), sub: t("Pflege dein Tier und lerne auf Spaziergängen Jesus kennen", "Care for your pet and get to know Jesus on your walks"))
                }
                .buttonStyle(.plain)
                link(t("Vers-Puzzle", "Verse puzzle"), t("Setze einen Bibelvers Wort für Wort zusammen", "Put a Bible verse together word by word"), "puzzlepiece.fill") { VersePuzzleView() }
                link(t("Bücher der Bibel ordnen", "Order the books of the Bible"), t("Tippe die Bücher in der richtigen Reihenfolge an", "Tap the books in the right order"), "books.vertical.fill") { BooksOrderView() }
                link("Bibel-Memory", t("Finde die Paare: Person und was zu ihr gehört", "Find the pairs: person and what belongs to them"), "square.grid.3x3.fill") { MemoryGameView() }
                link(t("Wer bin ich?", "Who am I?"), t("Errate die biblische Person mit wenig Hinweisen", "Guess the biblical person with few hints"), "person.fill.questionmark") { WhoAmIView() }
                link(t("Lückentext", "Fill the gap"), t("Welches Wort fehlt im Bibelvers?", "Which word is missing in the verse?"), "text.cursor") { GapTextView() }
                link(t("Stimmt's?", "True or false?"), t("Richtig oder falsch – mit Bibelstelle zum Nachlesen", "True or false – with a verse to read"), "checkmark.circle.badge.questionmark") { TrueFalseView() }
                link(t("Bibel-Wortsuche", "Bible word search"), t("Finde 6 biblische Wörter im Buchstabengitter", "Find 6 Bible words in the letter grid"), "magnifyingglass") { WordSearchView() }
                link(t("Wer sagte das?", "Who said it?"), t("Ordne das Bibelwort der richtigen Person zu", "Match the Bible quote to the right person"), "quote.bubble.fill") { WhoSaidView() }
                link(t("Licht der Welt", "Light of the world"), t("Zünde Kerzen an – jede bringt einen Vers ans Licht", "Light candles – each one reveals a verse"), "flame.fill") { CandleClickerView() }
            }
            .padding(20).tabBarSpace()
        }
        .background(AppBackground())
    }

    private func link<D: View>(_ title: String, _ sub: String, _ icon: String, @ViewBuilder dest: @escaping () -> D) -> some View {
        NavigationLink { dest() } label: {
            HStack(spacing: 14) {
                Image(systemName: icon).font(.app(size: 22)).foregroundStyle(Theme.gold)
                    .frame(width: 48, height: 48).background(Theme.gold.opacity(0.14), in: RoundedRectangle(cornerRadius: 14))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.app(size: 16, weight: .semibold)).foregroundStyle(Theme.text)
                    Text(sub).font(.app(size: 12)).foregroundStyle(Theme.muted)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(Theme.muted)
            }
            .padding(14).card(radius: 20)
        }
        .buttonStyle(.plain)
    }
}

/// Vers-Puzzle: Wörter in die richtige Reihenfolge bringen.
struct VersePuzzleView: View {
    @AppStorage("lang") private var lang = "de"
    @ObservedObject private var game = GameStore.shared
    @State private var verseIndex = Int.random(in: 0..<GameVerses.all.count)
    @State private var pool: [(Int, String)] = []
    @State private var placed: [(Int, String)] = []
    @State private var wrong = false

    private var verse: GameVerse { GameVerses.all[verseIndex] }
    private var words: [String] { (lang == "de" ? verse.de : verse.en).split(separator: " ").map(String.init) }
    private var solved: Bool { placed.count == words.count }

    var body: some View {
        let t = Loc(lang)
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(t("Vers-Puzzle", "Verse puzzle")).font(.app(size: 26, weight: .bold)).foregroundStyle(Theme.text)
                Text(lang == "de" ? verse.refDe : verse.refEn).font(.app(size: 14, weight: .semibold)).foregroundStyle(Theme.gold)
                FlowWords(items: placed.map { $0.1 }, filled: true) { _ in }
                    .frame(minHeight: 80, alignment: .topLeading)
                    .padding(12).frame(maxWidth: .infinity, alignment: .leading).card(radius: 18)
                if solved {
                    Label(t("Richtig! Gut gemacht.", "Correct! Well done."), systemImage: "checkmark.seal.fill")
                        .font(.app(size: 16, weight: .semibold)).foregroundStyle(Theme.sage)
                    Button(t("Nächster Vers", "Next verse")) { verseIndex = (verseIndex + 1) % GameVerses.all.count; reset() }
                        .buttonStyle(PrimaryButtonStyle())
                } else {
                    FlowWords(items: pool.map { $0.1 }, filled: false) { i in tap(i) }
                    if wrong { Text(t("Nicht ganz – versuch ein anderes Wort.", "Not quite – try another word.")).font(.app(size: 13)).foregroundStyle(Theme.rose) }
                }
            }
            .padding(20)
            .tabBarSpace()
        }
        .background(AppBackground())
        .onAppear { if pool.isEmpty && placed.isEmpty { reset() } }
        .sensoryFeedback(.success, trigger: solved)
    }

    private func reset() {
        placed = []
        pool = Array(words.enumerated()).shuffled()
        wrong = false
    }

    private func tap(_ i: Int) {
        guard i < pool.count else { return }
        let item = pool[i]
        if item.0 == placed.count || words[item.0] == words[placed.count] {
            placed.append((placed.count, words[placed.count]))
            pool.remove(at: i)
            wrong = false
            if placed.count == words.count {
                game.win()
            }
        } else {
            wrong = true
        }
    }
}

/// Wort-Chips, die umbrechen.
struct FlowWords: View {
    let items: [String]
    let filled: Bool
    let onTap: (Int) -> Void
    var body: some View {
        let cols = [GridItem(.adaptive(minimum: 70), spacing: 8)]
        LazyVGrid(columns: cols, alignment: .leading, spacing: 8) {
            ForEach(Array(items.enumerated()), id: \.offset) { i, w in
                Button { onTap(i) } label: {
                    Text(w).font(.app(size: 15, weight: .medium))
                        .foregroundStyle(filled ? Theme.onGold : Theme.text)
                        .padding(.horizontal, 10).padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .background(filled ? Theme.gold : Theme.card2, in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// Bücher der Bibel in die richtige Reihenfolge tippen.
struct BooksOrderView: View {
    @AppStorage("lang") private var lang = "de"
    @ObservedObject private var game = GameStore.shared
    @State private var start = Int.random(in: 1...60)
    @State private var shuffled: [Int] = []
    @State private var next = 0
    @State private var wrong: Int? = nil

    private var target: [Int] { Array(start..<(start + 6)) }

    var body: some View {
        let t = Loc(lang)
        let en = lang != "de"
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(t("Bücher ordnen", "Order the books")).font(.app(size: 26, weight: .bold)).foregroundStyle(Theme.text)
                Text(t("Tippe diese 6 Bücher in der Reihenfolge an, in der sie in der Bibel stehen.", "Tap these 6 books in the order they appear in the Bible."))
                    .font(.app(size: 14)).foregroundStyle(Theme.muted)
                ForEach(shuffled, id: \.self) { b in
                    let done = target.firstIndex(of: b).map { $0 < next } ?? false
                    Button {
                        if b == target[min(next, target.count - 1)] { next += 1; wrong = nil
                            if next == target.count { game.win(2) }
                        } else { wrong = b }
                    } label: {
                        HStack {
                            Text(BookNames.name(b, en: en)).font(.app(size: 16, weight: .semibold))
                            Spacer()
                            if done { Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.sage) }
                            if wrong == b { Image(systemName: "xmark.circle.fill").foregroundStyle(Theme.rose) }
                        }
                        .foregroundStyle(done ? Theme.muted : Theme.text)
                        .padding(14).card(radius: 16)
                    }
                    .buttonStyle(.plain).disabled(done)
                }
                if next == target.count {
                    Label(t("Super – alles in der richtigen Reihenfolge!", "Great – all in the right order!"), systemImage: "checkmark.seal.fill")
                        .foregroundStyle(Theme.sage).font(.app(size: 16, weight: .semibold))
                    Button(t("Neue Runde", "New round")) { start = Int.random(in: 1...60); reset() }.buttonStyle(PrimaryButtonStyle())
                }
            }
            .padding(20)
            .tabBarSpace()
        }
        .background(AppBackground())
        .onAppear { if shuffled.isEmpty { reset() } }
    }

    private func reset() { shuffled = target.shuffled(); next = 0; wrong = nil }
}

/// Klicker: Kerzen anzünden – alle 10 Kerzen erscheint ein Bibelvers.
struct CandleClickerView: View {
    @AppStorage("lang") private var lang = "de"
    @AppStorage("game.candles") private var candles = 0
    @ObservedObject private var game = GameStore.shared

    var body: some View {
        let t = Loc(lang)
        let v = GameVerses.all[(candles / 10) % GameVerses.all.count]
        VStack(spacing: 20) {
            Text(t("Licht der Welt", "Light of the world")).font(.app(size: 26, weight: .bold)).foregroundStyle(Theme.text)
            Text(t("\(candles) Kerzen angezündet", "\(candles) candles lit")).font(.app(size: 15)).foregroundStyle(Theme.muted)
            Text(t("Je 10 Kerzen 1 Senfkorn, bis zu 10 am Tag", "1 seed per 10 candles, up to 10 a day")).font(.app(size: 13, weight: .semibold)).foregroundStyle(Theme.gold)
            Button {
                candles += 1
                if candles % 10 == 0 { game.win() } // je 10 Kerzen 1 Senfkorn, höchstens 10 am Tag
                WidgetSync.soon()
            } label: {
                ZStack {
                    Circle().fill(Theme.gold.opacity(0.15)).frame(width: 200, height: 200)
                    Image(systemName: "flame.fill").font(.app(size: 90)).foregroundStyle(CandleColor.current.color)
                        .symbolEffect(.bounce, value: candles)
                }
            }
            .buttonStyle(.plain)
            .sensoryFeedback(.impact(weight: .light), trigger: candles)
            HStack(spacing: 6) {
                ForEach(0..<10, id: \.self) { i in
                    Image(systemName: i < candles % 10 ? "flame.fill" : "flame")
                        .foregroundStyle(i < candles % 10 ? CandleColor.current.color : Theme.muted)
                }
            }
            if candles >= 10 {
                VStack(spacing: 6) {
                    Text("„\(lang == "de" ? v.de : v.en)“").font(.app(size: 17, design: .serif)).foregroundStyle(Theme.text).multilineTextAlignment(.center)
                    Text(lang == "de" ? v.refDe : v.refEn).font(.app(size: 13, weight: .semibold)).foregroundStyle(Theme.gold)
                }
                .padding(16).card(radius: 18)
            }
            Spacer()
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppBackground())
    }
}
