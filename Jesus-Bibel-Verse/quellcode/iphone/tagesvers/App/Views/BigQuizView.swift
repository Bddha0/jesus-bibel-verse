import SwiftUI

/// Großes Quiz: alle Fragen der App, nach Schwierigkeit – noch nicht gewusste Fragen kommen zuerst.
enum BigQuiz: String, CaseIterable, Identifiable {
    case leicht, jesus, schwer, mix
    var id: String { rawValue }
    func title(_ en: Bool) -> String {
        switch self {
        case .leicht: return en ? "Bible basics" : "Bibel-Grundwissen"
        case .jesus: return en ? "Jesus & the prophets" : "Jesus & die Propheten"
        case .schwer: return en ? "For experts – hard" : "Für Bibelkenner – schwer"
        case .mix: return en ? "Everything mixed" : "Alles gemischt"
        }
    }
    var icon: String { ["leicht": "leaf", "jesus": "scroll", "schwer": "flame", "mix": "shuffle"][rawValue] ?? "questionmark" }

    private static func load(_ file: String, _ base: Int) -> [QuizQuestion] {
        guard let url = Bundle.main.url(forResource: file, withExtension: "json"), let d = try? Data(contentsOf: url),
              let l = try? JSONDecoder().decode([ProphetQuestion].self, from: d) else { return [] }
        return l.map { QuizQuestion(id: base + $0.id, de: $0.q, en: $0.q_en, optDe: $0.o, optEn: $0.o_en, correct: 0, whereDe: $0.r, whereEn: $0.r_en) }
    }
    private static let easy = load("daily_quiz", 10_000), prophets = load("prophet_quiz", 20_000), hard = load("quiz_hard", 30_000)
    var pool: [QuizQuestion] {
        switch self {
        case .leicht: return Self.easy
        case .jesus: return Self.prophets
        case .schwer: return Self.hard
        case .mix: return Self.easy + Self.prophets + Self.hard
        }
    }
    static var known: Set<Int> {
        get { Set(UserDefaults.standard.array(forKey: "bigquiz.known") as? [Int] ?? []) }
        set { UserDefaults.standard.set(Array(newValue), forKey: "bigquiz.known") }
    }
    func round() -> [QuizQuestion] {
        let k = Self.known, p = pool.shuffled()
        return Array((p.filter { !k.contains($0.id) } + p.filter { k.contains($0.id) }).prefix(10))
    }
}

struct BigQuizView: View {
    @AppStorage("lang") private var lang = "de"
    @State private var mode: BigQuiz? = nil
    @State private var questions: [QuizQuestion] = []
    @State private var index = 0
    @State private var right = 0
    @State private var picked: Int? = nil
    @State private var order: [Int] = [0, 1, 2, 3]
    @State private var known = BigQuiz.known
    private var en: Bool { lang != "de" }

    var body: some View {
        let t = Loc(lang)
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if mode == nil { menu(t) }
                else if index < questions.count { question(t, questions[index]) }
                else { result(t) }
            }
            .padding(.horizontal, 20)
            .tabBarSpace()
        }
        .scrollIndicators(.hidden)
        .background(AppBackground())
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: picked)
    }

    @ViewBuilder private func menu(_ t: Loc) -> some View {
        Text(t("Großes Quiz", "Big quiz")).font(.app(size: 28, weight: .bold)).foregroundStyle(Theme.text)
        Text(t("Alle Fragen der App – mit Bibelstelle zum Nachlesen. Fragen, die du noch nicht wusstest, kommen zuerst.",
               "All questions in the app – each with a Bible passage to look up. Questions you have not known yet come first."))
            .font(.app(size: 14)).foregroundStyle(Theme.muted)
        ForEach(BigQuiz.allCases) { s in
            let pool = s.pool
            let k = pool.filter { known.contains($0.id) }.count
            Button { start(s) } label: {
                HStack(spacing: 14) {
                    Image(systemName: s.icon).font(.app(size: 20)).foregroundStyle(Theme.gold)
                        .frame(width: 48, height: 48).background(Theme.gold.opacity(0.15), in: RoundedRectangle(cornerRadius: 14))
                    VStack(alignment: .leading, spacing: 5) {
                        Text(s.title(en)).font(.app(size: 16, weight: .semibold)).foregroundStyle(Theme.text)
                        Text(t("\(pool.count) Fragen · \(k) schon gewusst", "\(pool.count) questions · \(k) known")).font(.app(size: 12.5)).foregroundStyle(Theme.muted)
                        ProgressView(value: Double(k), total: Double(max(1, pool.count))).tint(Theme.gold)
                    }
                    Image(systemName: "chevron.right").font(.app(size: 13, weight: .semibold)).foregroundStyle(Theme.muted)
                }
                .padding(14).card(radius: 20)
            }
            .buttonStyle(.plain)
        }
        Text(t("10 Fragen pro Runde · 1 Senfkorn je richtige Antwort, höchstens 20 am Tag", "10 questions per round · 1 seed per right answer, 20 a day at most"))
            .font(.app(size: 12)).foregroundStyle(Theme.muted)
    }

    @ViewBuilder private func question(_ t: Loc, _ q: QuizQuestion) -> some View {
        HStack {
            Text("\(index + 1) / \(questions.count)").font(.app(size: 13, weight: .semibold)).foregroundStyle(Theme.muted)
            Spacer()
            Text("\(right) ✓").font(.app(size: 13, weight: .bold)).foregroundStyle(Theme.gold)
        }
        ProgressView(value: Double(index), total: Double(questions.count)).tint(Theme.gold)
        Text(q.q(en)).font(.app(size: 21, weight: .bold)).foregroundStyle(Theme.text).fixedSize(horizontal: false, vertical: true)
        ForEach(order, id: \.self) { i in
            let ok = picked != nil && i == q.correct
            let bad = picked == i && i != q.correct
            Button { answer(q, i) } label: {
                HStack {
                    Text(q.options(en)[i]).font(.app(size: 16, weight: .medium)).multilineTextAlignment(.leading)
                    Spacer()
                    if ok { Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.sage) }
                    if bad { Image(systemName: "xmark.circle.fill").foregroundStyle(Theme.rose) }
                }
                .foregroundStyle(Theme.text)
                .padding(14).frame(minHeight: 54)
                .card(ok ? Theme.sage.opacity(0.18) : (bad ? Theme.rose.opacity(0.15) : Theme.card), stroke: ok ? Theme.sage : Theme.line, radius: 16)
            }
            .buttonStyle(.plain)
            .disabled(picked != nil)
        }
        if picked != nil {
            ReadPassageButton(source: q.source(en))
            Button { next() } label: {
                Text(index + 1 < questions.count ? t("Weiter", "Next") : t("Auswerten", "See result")).frame(maxWidth: .infinity)
            }
            .buttonStyle(PrimaryButtonStyle())
        }
    }

    @ViewBuilder private func result(_ t: Loc) -> some View {
        VStack(spacing: 14) {
            Text(right >= 9 ? "🏆" : right >= 6 ? "🌟" : "🌱").font(.system(size: 64))
            Text(t("\(right) von \(questions.count) richtig", "\(right) of \(questions.count) correct")).font(.app(size: 26, weight: .bold)).foregroundStyle(Theme.text)
            Text(right >= 9 ? t("Stark! Du kennst deine Bibel.", "Great! You know your Bible.")
                 : right >= 6 ? t("Gut gemacht – weiter so.", "Well done – keep going.")
                 : t("Jede Frage bringt dich weiter. Lies die Stellen in Ruhe nach.", "Every question helps you grow. Take your time to read the passages."))
                .font(.app(size: 15)).foregroundStyle(Theme.muted).multilineTextAlignment(.center)
            Button { if let s = mode { start(s) } } label: { Text(t("Nächste Runde", "Next round")).frame(maxWidth: .infinity) }.buttonStyle(PrimaryButtonStyle())
            Button(t("Zurück zur Auswahl", "Back to selection")) { mode = nil }.foregroundStyle(Theme.gold)
        }
        .frame(maxWidth: .infinity).padding(.top, 40)
    }

    private func start(_ s: BigQuiz) {
        mode = s; questions = s.round(); index = 0; right = 0; picked = nil; order = [0, 1, 2, 3].shuffled()
    }
    private func answer(_ q: QuizQuestion, _ i: Int) {
        guard picked == nil else { return }
        picked = i
        if i == q.correct { right += 1; known.insert(q.id) } else { known.remove(q.id) }
        BigQuiz.known = known
    }
    private func next() {
        picked = nil; order.shuffle(); index += 1
        guard index >= questions.count else { return }
        let key = "bigq.\(DayKey.of(Date()))", d = UserDefaults.standard, had = d.integer(forKey: key), pts = min(right, 20 - had)
        if pts > 0 {
            GameStore.shared.award(pts, once: "\(key).\(had)", counter: "quiz")
            d.set(had + pts, forKey: key)
        }
    }
}
