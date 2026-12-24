import SwiftUI

// MARK: - Daten für Wortsuche und „Wer sagte das?“ (Resources/games_extra.json)

struct ExtraGameData: Decodable {
    struct Quote: Decodable, Hashable { let de: String; let en: String; let p: String; let p_en: String; let r: String; let r_en: String }
    struct Words: Decodable { let de: [String]; let en: [String] }
    let quotes: [Quote]
    let words: Words

    static let shared: ExtraGameData? = {
        guard let url = Bundle.main.url(forResource: "games_extra", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(ExtraGameData.self, from: data)
    }()
}

private var xEn: Bool { (UserDefaults.standard.string(forKey: "lang") ?? "de") != "de" }

// MARK: - Bibel-Wortsuche

struct WordSearchView: View {
    @ObservedObject private var game = GameStore.shared
    private let n = 10
    @State private var grid: [[Character]] = []
    @State private var placed: [(word: String, cells: [[Int]], found: Bool)] = []
    @State private var first: [Int]? = nil
    @State private var wrong: [Int]? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(xEn ? "Bible word search" : "Bibel-Wortsuche").font(.app(size: 26, weight: .bold)).foregroundStyle(Theme.text)
                Text(xEn ? "Tap the first and then the last letter of a word. Words run right, down or diagonally."
                         : "Tippe den ersten und dann den letzten Buchstaben eines Wortes an. Wörter laufen nach rechts, nach unten oder schräg.")
                    .font(.app(size: 13)).foregroundStyle(Theme.muted)
                if !grid.isEmpty {
                    let found = Set(placed.filter { $0.found }.flatMap { $0.cells.map { $0[0] * n + $0[1] } })
                    VStack(spacing: 4) {
                        ForEach(0..<n, id: \.self) { r in
                            HStack(spacing: 4) {
                                ForEach(0..<n, id: \.self) { c in
                                    let isPick = first == [r, c], isHit = found.contains(r * n + c), isWrong = wrong == [r, c]
                                    Button { tap(r, c) } label: {
                                        Color.clear.aspectRatio(1, contentMode: .fit).frame(maxWidth: .infinity)
                                            .overlay(Text(String(grid[r][c])).font(.system(size: 18, weight: .bold, design: .rounded)))
                                            .foregroundStyle(isPick ? Theme.lavBg : Theme.text)
                                            .background(isPick ? Theme.gold : isHit ? Theme.sage.opacity(0.35) : isWrong ? Theme.rose.opacity(0.35) : Theme.text.opacity(0.06),
                                                        in: RoundedRectangle(cornerRadius: 7))
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel(String(grid[r][c]))
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity).padding(8).card(radius: 18).padding(.horizontal, -8)
                    FlowChips(items: placed.map { ($0.found ? "✓ " : "") + $0.word }, done: placed.map { $0.found })
                    if placed.allSatisfy({ $0.found }) {
                        Label(xEn ? "All words found!" : "Alle Wörter gefunden!", systemImage: "checkmark.seal.fill")
                            .font(.app(size: 17, weight: .semibold)).foregroundStyle(Theme.sage)
                            .padding(14).frame(maxWidth: .infinity, alignment: .leading).card(radius: 16)
                        Button(xEn ? "New grid" : "Neues Gitter") { build() }.buttonStyle(PrimaryButtonStyle())
                    }
                }
            }
            .padding(20)
            .tabBarSpace()
        }
        .background(AppBackground())
        .onAppear { if grid.isEmpty { build() } }
    }

    private func tap(_ r: Int, _ c: Int) {
        guard let f = first else { first = [r, c]; wrong = nil; return }
        first = nil
        if let i = placed.firstIndex(where: { !$0.found && $0.cells.first == f && $0.cells.last == [r, c] }) {
            placed[i].found = true
            if placed.allSatisfy({ $0.found }) { game.win(2) }
        } else { wrong = [r, c] }
    }

    private func build() {
        let words = ((xEn ? ExtraGameData.shared?.words.en : ExtraGameData.shared?.words.de) ?? ["JESUS", "BIBEL", "AMEN"])
            .filter { $0.count <= n }.shuffled()
        var g = Array(repeating: Array(repeating: Character(" "), count: n), count: n)
        var out: [(word: String, cells: [[Int]], found: Bool)] = []
        let dirs = [(0, 1), (1, 0), (1, 1)]
        for w in words where out.count < 6 {
            let letters = Array(w)
            for _ in 0..<80 {
                let (dr, dc) = dirs.randomElement()!
                let r0 = Int.random(in: 0...(n - 1 - dr * (letters.count - 1)))
                let c0 = Int.random(in: 0...(n - 1 - dc * (letters.count - 1)))
                let cells = letters.indices.map { [r0 + dr * $0, c0 + dc * $0] }
                if cells.enumerated().allSatisfy({ g[$0.element[0]][$0.element[1]] == " " || g[$0.element[0]][$0.element[1]] == letters[$0.offset] }) {
                    for (i, cell) in cells.enumerated() { g[cell[0]][cell[1]] = letters[i] }
                    out.append((w, cells, false)); break
                }
            }
        }
        let ab = Array(xEn ? "ABCDEFGHIJKLMNOPRSTUWY" : "ABCDEFGHIKLMNOPRSTUWÄÖÜ")
        for r in 0..<n { for c in 0..<n where g[r][c] == " " { g[r][c] = ab.randomElement()! } }
        grid = g; placed = out; first = nil; wrong = nil
    }
}

private struct FlowChips: View {
    let items: [String]
    let done: [Bool]
    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: 8)], spacing: 8) {
            ForEach(Array(items.enumerated()), id: \.offset) { i, w in
                Text(w).font(.app(size: 14, weight: .semibold))
                    .foregroundStyle(done[i] ? Theme.sage : Theme.text)
                    .padding(.vertical, 8).frame(maxWidth: .infinity).card(radius: 12)
            }
        }
    }
}

// MARK: - Wer sagte das?

struct WhoSaidView: View {
    @ObservedObject private var game = GameStore.shared
    @State private var round: [ExtraGameData.Quote] = []
    @State private var q = 0
    @State private var score = 0
    @State private var options: [String] = []
    @State private var picked: String? = nil
    @State private var sel: String? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(xEn ? "Who said it?" : "Wer sagte das?").font(.app(size: 26, weight: .bold)).foregroundStyle(Theme.text)
                if round.isEmpty { EmptyView() }
                else if q >= round.count {
                    Label(xEn ? "\(score) of \(round.count) correct" : "\(score) von \(round.count) richtig", systemImage: "checkmark.seal.fill")
                        .font(.app(size: 17, weight: .semibold)).foregroundStyle(Theme.sage)
                        .padding(14).frame(maxWidth: .infinity, alignment: .leading).card(radius: 16)
                    Button(xEn ? "New round" : "Neue Runde") { reset() }.buttonStyle(PrimaryButtonStyle())
                } else {
                    let it = round[q], right = xEn ? it.p_en : it.p
                    Text(xEn ? "Quote \(q + 1) of \(round.count) · \(score) correct" : "Zitat \(q + 1) von \(round.count) · \(score) richtig")
                        .font(.app(size: 14)).foregroundStyle(Theme.muted)
                    Text("„\(xEn ? it.en : it.de)“").font(.app(size: 21, design: .serif)).foregroundStyle(Theme.text)
                        .multilineTextAlignment(.center).frame(maxWidth: .infinity)
                        .padding(.vertical, 26).padding(.horizontal, 16).card(radius: 20)
                    ForEach(options, id: \.self) { o in
                        Button {
                            guard picked == nil else { return }
                            sel = o
                        } label: {
                            HStack {
                                Text(o).font(.app(size: 16, weight: .semibold))
                                Spacer()
                                if picked != nil && o == right { Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.sage) }
                                else if picked == o { Image(systemName: "xmark.circle.fill").foregroundStyle(Theme.rose) }
                            }
                            .foregroundStyle(Theme.text).padding(14).card(radius: 16)
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(sel == o ? Theme.lav : .clear, lineWidth: 2))
                        }
                        .buttonStyle(.plain)
                    }
                    if let s = sel, picked == nil {
                        ConfirmButton { picked = s; sel = nil; if s == right { score += 1 } }
                    }
                    if picked != nil {
                        ReadPassageButton(source: xEn ? it.r_en : it.r)
                        Button(xEn ? "Next" : "Weiter") {
                            q += 1; picked = nil
                            if q >= round.count { if score >= 6 { game.win(2) } } else { makeOptions() }
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    }
                }
            }
            .padding(20)
            .tabBarSpace()
        }
        .background(AppBackground())
        .onAppear { if round.isEmpty { reset() } }
    }

    private func reset() {
        sel = nil
        round = Array((ExtraGameData.shared?.quotes ?? []).shuffled().prefix(8)); q = 0; score = 0; picked = nil
        if !round.isEmpty { makeOptions() }
    }
    private func makeOptions() {
        let all = ExtraGameData.shared?.quotes ?? []
        let right = xEn ? round[q].p_en : round[q].p
        let people = Array(Set(all.map { xEn ? $0.p_en : $0.p })).filter { $0 != right }.shuffled()
        options = ([right] + people.prefix(3)).shuffled()
    }
}
