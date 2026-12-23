import SwiftUI
import UIKit

// MARK: - Alle 20 Stufen

struct RanksView: View {
    @State private var selectedRank: Rank? = nil
    @ObservedObject private var game = GameStore.shared
    @AppStorage("lang") private var lang = "de"

    var body: some View {
        let t = Loc(lang), en = lang != "de"
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text(t("Dein Weg", "Your path")).font(.app(size: 28, weight: .bold)).foregroundStyle(Theme.text)
                Text(game.faith == .islam
                     ? t("Der Weg zu Muhammad: 20 Stufen vom Suchenden bis „Auf dem geraden Weg“. Koran, Gebet, Dhikr und gute Taten bringen dich weiter.",
                         "The path to Muhammad: 20 ranks from seeker to \"On the straight path\". Quran, prayer, dhikr and good deeds move you forward.")
                     : t("20 Stufen vom Suchenden bis zum Propheten. Lesen, beten, Aufgaben – alles bringt dich weiter.",
                         "20 ranks from seeker to prophet. Reading, praying, tasks – everything moves you forward."))
                    .font(.app(size: 13)).foregroundStyle(Theme.muted)
                FinalTestCard()
                VStack(spacing: 0) {
                    ForEach(Ranks.all) { r in
                        let done = r.level < game.level
                        let cur = r.level == game.level
                        HStack(spacing: 12) {
                            ZStack {
                                Circle().fill(done ? Theme.gold : (cur ? Color.clear : Theme.card2))
                                if cur { Circle().stroke(Theme.gold, lineWidth: 2.5) }
                                Text("\(r.level)").font(.app(size: 12, weight: .bold))
                                    .foregroundStyle(done ? Theme.onGold : (cur ? Theme.gold : Theme.muted))
                            }
                            .frame(width: 34, height: 34)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(r.name(en) + (cur ? t(" · du bist hier", " · you are here") : ""))
                                    .font(.app(size: 15, weight: cur ? .bold : .semibold))
                                    .foregroundStyle(done || cur ? Theme.text : Theme.muted)
                                Text(r.desc(en)).font(.app(size: 12)).foregroundStyle(Theme.muted)
                            }
                            Spacer()
                            if !(done || cur) {
                                Text("\(r.xp)").font(.app(size: 11, weight: .semibold)).foregroundStyle(Theme.muted)
                            } else {
                                Image(systemName: done ? "checkmark" : "location.fill").font(.app(size: 12, weight: .bold)).foregroundStyle(Theme.gold)
                            }
                        }
                        .padding(.vertical, 9)
                        .contentShape(Rectangle())
                        .onTapGesture { selectedRank = r }
                        if r.level < 20 { Divider().overlay(Theme.line) }
                    }
                }
                .padding(.horizontal, 14).padding(.vertical, 4)
                .card(radius: 22)
            }
            .padding(.horizontal, 20)
            .tabBarSpace()
        }
        .background(AppBackground())
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $selectedRank) { r in RankInfoSheet(rank: r) }
    }
}

// MARK: - Belohnungen

struct RewardsView: View {
    @ObservedObject private var game = GameStore.shared
    @AppStorage("lang") private var lang = "de"
    @AppStorage("accentTheme") private var accent = "gold"
    @AppStorage("bibleFont") private var bibleFont = "serif"
    @AppStorage("game.candleColor") private var candle = "gold"
    @AppStorage("appIcon") private var appIcon = "icon.klassik"
    @State private var code = ""
    @State private var codeResult: Bool? = nil
    @State private var message: String? = nil

    var body: some View {
        let t = Loc(lang), en = lang != "de"
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text(t("Belohnungen", "Rewards")).font(.app(size: 28, weight: .bold)).foregroundStyle(Theme.text)
                    Spacer()
                    Label("\(game.seeds)", systemImage: "leaf.fill")
                        .font(.app(size: 15, weight: .bold)).foregroundStyle(Theme.gold)
                        .padding(.horizontal, 12).frame(height: 36)
                        .card(Theme.goldSoft, radius: 18)
                }
                Text(game.unlockedAll
                     ? t("Alles ist freigeschaltet. Viel Freude!", "Everything is unlocked. Enjoy!")
                     : t("Mit Stufen schaltet sich alles von selbst frei – oder du kaufst es früher mit Senfkörnern.",
                         "Ranks unlock everything automatically – or buy it earlier with mustard seeds."))
                    .font(.app(size: 13)).foregroundStyle(Theme.muted)

                section(t("App-Icon", "App icon")) {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 12) {
                        ForEach(Rewards.icons) { r in
                            let c = Rewards.iconColors(r.id)
                            rewardTile(r, selected: appIcon == r.id) {
                                if r.id == "icon.klassik" {
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(LinearGradient(colors: [c.0, c.1], startPoint: .topLeading, endPoint: .bottomTrailing))
                                        .frame(width: 56, height: 56)
                                        .overlay(Image(systemName: "cross.fill").font(.app(size: 24)).foregroundStyle(c.2))
                                } else {
                                    Image("iconprev_" + String(r.id.dropFirst(5)))
                                        .resizable().scaledToFill()
                                        .frame(width: 56, height: 56)
                                        .clipShape(RoundedRectangle(cornerRadius: 14))
                                }
                            } use: { setIcon(r) }
                        }
                    }
                }

                section(t("Kerzen für „Licht der Welt“", "Candles for \"Light of the world\"")) {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 12) {
                        ForEach(CandleColor.allCases, id: \.self) { c in
                            let open = game.isUnlocked(level: c.level)
                            Button { if open { candle = c.rawValue } } label: {
                                VStack(spacing: 6) {
                                    Image(systemName: open ? "flame.fill" : "lock.fill")
                                        .font(.app(size: 24))
                                        .foregroundStyle(open ? c.color : Theme.muted)
                                        .frame(width: 52, height: 52)
                                        .background(Theme.card2, in: Circle())
                                        .overlay(Circle().stroke(candle == c.rawValue ? Theme.gold : .clear, lineWidth: 2))
                                    Text(c.title(en)).font(.app(size: 11)).foregroundStyle(Theme.text)
                                    Text(open ? (candle == c.rawValue ? t("Aktiv", "Active") : t("Wählen", "Choose")) : t("ab Stufe \(c.level)", "from rank \(c.level)"))
                                        .font(.app(size: 10)).foregroundStyle(Theme.muted)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                section(t("Abzeichen", "Badges")) {
                    let b = game.badges
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 12) {
                        ForEach(b) { x in
                            VStack(spacing: 6) {
                                Image(systemName: x.icon)
                                    .font(.app(size: 20))
                                    .foregroundStyle(x.done ? Theme.gold : Theme.muted.opacity(0.6))
                                    .frame(width: 48, height: 48)
                                    .background(x.done ? Theme.goldSoft : Theme.card2, in: Circle())
                                Text(x.name(en)).font(.app(size: 10.5)).multilineTextAlignment(.center)
                                    .foregroundStyle(x.done ? Theme.text : Theme.muted)
                                    .lineLimit(2)
                            }
                        }
                    }
                }

                section(t("Freischalt-Code", "Unlock code")) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 8) {
                            TextField(t("Code eingeben", "Enter code"), text: $code)
                                .textInputAutocapitalization(.characters)
                                .autocorrectionDisabled()
                                .padding(.horizontal, 16).frame(height: 46)
                                .background(Theme.bg, in: Capsule())
                                .overlay(Capsule().stroke(Theme.line))
                            Button(t("Einlösen", "Redeem")) {
                                let ok = game.redeem(code)
                                withAnimation { codeResult = ok }
                                if ok { code = "" }
                            }
                            .buttonStyle(PrimaryButtonStyle())
                            .frame(width: 120)
                        }
                        if let r = codeResult {
                            Text(r ? t("Alles freigeschaltet!", "Everything unlocked!") : t("Dieser Code stimmt nicht.", "That code is not right."))
                                .font(.app(size: 13, weight: .semibold))
                                .foregroundStyle(r ? Theme.sage : Theme.rose)
                        }
                    }
                }

                if let message {
                    Text(message).font(.app(size: 12)).foregroundStyle(Theme.muted)
                }
            }
            .padding(.horizontal, 20)
            .tabBarSpace()
        }
        .background(AppBackground())
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.success, trigger: game.unlockedAll)
    }

    private func section<C: View>(_ title: String, @ViewBuilder _ content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.text)
            content()
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(radius: 22)
    }

    private func rewardTile<P: View>(_ r: Reward, selected: Bool, @ViewBuilder preview: () -> P, use: @escaping () -> Void) -> some View {
        let t = Loc(lang), en = lang != "de"
        let open = game.isUnlocked(r)
        return Button {
            if open { withAnimation(.snappy) { use() } }
            else if game.buy(r) { withAnimation(.snappy) { use() } }
            else {
                message = r.price > 0
                    ? t("„\(r.de)“: ab Stufe \(r.level) oder für \(r.price) Senfkörner.", "\"\(r.en)\": from rank \(r.level) or for \(r.price) seeds.")
                    : t("„\(r.de)“: ab Stufe \(r.level) „\(Ranks.rank(r.level).de)“.", "\"\(r.en)\": from rank \(r.level).")
            }
        } label: {
            VStack(spacing: 6) {
                ZStack {
                    preview()
                    if !open {
                        RoundedRectangle(cornerRadius: 14).fill(.black.opacity(0.45)).frame(width: 56, height: 56)
                        Image(systemName: "lock.fill").foregroundStyle(.white)
                    }
                }
                .overlay(alignment: .topTrailing) {
                    if selected {
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.gold)
                            .background(Circle().fill(Theme.card)).offset(x: 6, y: -6)
                    }
                }
                Text(r.name(en)).font(.app(size: 11.5, weight: .semibold)).foregroundStyle(Theme.text)
                Text(open ? (selected ? t("Aktiv", "Active") : t("Frei", "Unlocked"))
                          : (r.price > 0 ? t("\(r.price) Körner", "\(r.price) seeds") : t("Stufe \(r.level)", "Rank \(r.level)")))
                    .font(.app(size: 10.5)).foregroundStyle(open ? Theme.sage : Theme.muted)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func setIcon(_ r: Reward) {
        let name = Rewards.iconName(r.id)
        guard UIApplication.shared.supportsAlternateIcons else {
            message = Loc(lang)("Dein iPhone erlaubt hier keinen Icon-Wechsel.", "Your iPhone doesn't allow changing the icon here.")
            return
        }
        UIApplication.shared.setAlternateIconName(name) { error in
            DispatchQueue.main.async {
                if error == nil { appIcon = r.id }
                else { message = Loc(lang)("Icon konnte nicht gewechselt werden.", "Couldn't change the icon.") }
            }
        }
    }
}

// MARK: - Statistik

struct StatsView: View {
    @ObservedObject private var game = GameStore.shared
    @AppStorage("lang") private var lang = "de"

    var body: some View {
        let t = Loc(lang)
        let items: [(String, String, Int)] = [
            ("book", t("Kapitel gelesen", "Chapters read"), game.count("read")),
            ("hands.and.sparkles", t("Gebete", "Prayers"), game.count("pray")),
            ("checkmark.seal", t("Aufgaben geschafft", "Tasks done"), game.count("task")),
            ("leaf", t("Stille Zeiten", "Quiet times"), game.count("still")),
            ("calendar", t("Leseplan-Tage", "Plan days"), game.count("plan")),
            ("heart.text.square", t("Gebete erhört", "Prayers answered"), game.count("answered")),
            ("flame", t("Tage in Folge", "Day streak"), game.streak),
            ("sun.max", t("Aktive Tage", "Active days"), game.activeDays.count)
        ]
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(t("Statistik", "Statistics")).font(.app(size: 28, weight: .bold)).foregroundStyle(Theme.text)
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                    ForEach(items.indices, id: \.self) { i in
                        let it = items[i]
                        VStack(alignment: .leading, spacing: 8) {
                            Image(systemName: it.0).font(.app(size: 18)).foregroundStyle(Theme.gold)
                            Text("\(it.2)").font(.app(size: 28, weight: .bold)).foregroundStyle(Theme.text)
                            Text(it.1).font(.app(size: 12)).foregroundStyle(Theme.muted)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .card(radius: 20)
                    }
                }
                HStack {
                    Text(t("Erfahrung gesamt", "Total experience")).foregroundStyle(Theme.muted)
                    Spacer()
                    Text("\(game.xp)").bold().foregroundStyle(Theme.text)
                }
                .font(.app(size: 14))
                .padding(16).card(radius: 18)
            }
            .padding(.horizontal, 20)
            .tabBarSpace()
        }
        .background(AppBackground())
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Stufenaufstieg feiern

struct LevelUpOverlay: View {
    let rank: Rank
    let onClose: () -> Void
    @AppStorage("lang") private var lang = "de"
    @State private var spin = false
    @State private var show = false
    @Environment(\.accessibilityReduceMotion) private var reduce

    var body: some View {
        let t = Loc(lang), en = lang != "de"
        ZStack {
            Color.black.opacity(0.75).ignoresSafeArea()
                .onTapGesture { onClose() }
            ZStack {
                ForEach(0..<12, id: \.self) { i in
                    Capsule()
                        .fill(LinearGradient(colors: [Theme.gold.opacity(0.55), .clear], startPoint: .bottom, endPoint: .top))
                        .frame(width: 10, height: 200)
                        .offset(y: -110)
                        .rotationEffect(.degrees(Double(i) * 30))
                }
            }
            .rotationEffect(.degrees(spin ? 360 : 0))
            .animation(reduce ? nil : .linear(duration: 24).repeatForever(autoreverses: false), value: spin)
            .opacity(show ? 1 : 0)

            VStack(spacing: 14) {
                Image(systemName: rank.level >= 20 ? "crown.fill" : "sparkles")
                    .font(.app(size: 54)).foregroundStyle(Theme.gold)
                    .symbolEffect(.bounce, value: show)
                Text(t("Neue Stufe!", "New rank!"))
                    .font(.app(size: 14, weight: .bold)).tracking(1.5).foregroundStyle(Theme.gold)
                Text(rank.name(en))
                    .font(.app(size: 40, weight: .bold, design: .serif)).foregroundStyle(.white)
                Text(rank.desc(en)).font(.app(size: 16)).foregroundStyle(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                Text(t("Stufe \(rank.level) von 20", "Rank \(rank.level) of 20"))
                    .font(.app(size: 13)).foregroundStyle(.white.opacity(0.6))
                Button(t("Weiter", "Continue")) { onClose() }
                    .buttonStyle(PrimaryButtonStyle())
                    .frame(width: 180)
                    .padding(.top, 8)
            }
            .padding(30)
            .scaleEffect(show ? 1 : 0.7)
            .opacity(show ? 1 : 0)
        }
        .onAppear {
            spin = true
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) { show = true }
        }
        .sensoryFeedback(.success, trigger: show)
    }
}


// MARK: - Erklärung zu jeder Stufe (mit Vorbild aus der Bibel)

struct RankInfo {
    let meaning: String
    let person: String
    let story: String
    let ref: String
}

enum RankInfos {
    static let de: [Int: RankInfo] = [
        1: RankInfo(meaning: "Ein Suchender fragt nach Gott und möchte ihn kennenlernen – mit offenen Fragen und offenem Herzen.", person: "Zachäus", story: "Der Zöllner wollte Jesus unbedingt sehen und kletterte dafür auf einen Baum. Jesus sah ihn und kehrte bei ihm ein.", ref: "Lukas 19,1-10"),
        2: RankInfo(meaning: "Ein Hörender nimmt sich Zeit, Gottes Wort zuzuhören, statt nur beschäftigt zu sein.", person: "Maria von Bethanien", story: "Sie setzte sich zu Jesu Füßen und hörte ihm zu, während ihre Schwester Marta viel arbeitete.", ref: "Lukas 10,38-42"),
        3: RankInfo(meaning: "Ein Fischer lässt sich rufen und folgt Jesus nach – mitten aus dem Alltag.", person: "Petrus und Andreas", story: "Jesus rief die beiden Fischer am See Genezareth: Er wolle sie zu Menschenfischern machen. Sie verließen ihre Netze.", ref: "Matthäus 4,18-20"),
        4: RankInfo(meaning: "Ein Hirte sorgt für andere, schützt sie und geht ihnen nach.", person: "David", story: "Als junger Hirte hütete David die Schafe seines Vaters und schützte sie vor Löwe und Bär.", ref: "1. Samuel 17,34-35"),
        5: RankInfo(meaning: "Ein Schüler lernt von einem Vorbild im Glauben und bleibt dabei.", person: "Timotheus", story: "Timotheus kannte die Schrift von Kind auf und lernte als Begleiter von Paulus.", ref: "2. Timotheus 3,14-15"),
        6: RankInfo(meaning: "Ein Jünger folgt Jesus nach und lebt in seiner Gemeinschaft.", person: "Die Zwölf", story: "Jesus rief zwölf Menschen zu sich, damit sie bei ihm seien und er sie aussende.", ref: "Markus 3,13-19"),
        7: RankInfo(meaning: "Ein Diener hilft anderen, ohne groß sein zu wollen.", person: "Jesus selbst", story: "Beim letzten Abendmahl wusch Jesus seinen Jüngern die Füße – ein Vorbild für das Dienen.", ref: "Johannes 13,1-15"),
        8: RankInfo(meaning: "Ein Türhüter ist lieber an der kleinsten Stelle bei Gott als woanders groß.", person: "Die Söhne Korach", story: "Im Psalm heißt es: Lieber an der Tür im Haus Gottes stehen als lange bei den Gottlosen wohnen.", ref: "Psalm 84,11"),
        9: RankInfo(meaning: "Ein Sänger lobt Gott mit Musik und Liedern.", person: "Asaf", story: "David bestellte Asaf und andere Leviten, um vor der Bundeslade zu singen und Gott zu loben.", ref: "1. Chronik 16,4-7"),
        10: RankInfo(meaning: "Ein Schreiber bewahrt Gottes Wort und schreibt es auf, damit andere es lesen können.", person: "Baruch", story: "Baruch schrieb alle Worte auf, die Gott dem Propheten Jeremia gesagt hatte.", ref: "Jeremia 36,4"),
        11: RankInfo(meaning: "Ein Schriftgelehrter studiert Gottes Wort gründlich und lebt danach.", person: "Esra", story: "Esra richtete sein Herz darauf, das Gesetz des Herrn zu erforschen, es zu tun und zu lehren.", ref: "Esra 7,10"),
        12: RankInfo(meaning: "Ein Diakon kümmert sich ganz praktisch um Menschen in Not.", person: "Stephanus", story: "Stephanus wurde mit sechs anderen gewählt, um die Versorgung der Witwen zu übernehmen – voll Glauben und Heiligem Geist.", ref: "Apostelgeschichte 6,1-7"),
        13: RankInfo(meaning: "Ein Lehrer hilft anderen, den Glauben besser zu verstehen.", person: "Priszilla und Aquila", story: "Das Ehepaar nahm den Prediger Apollos zu sich und erklärte ihm den Weg Gottes noch genauer.", ref: "Apostelgeschichte 18,24-26"),
        14: RankInfo(meaning: "Ein Ältester trägt Verantwortung in der Gemeinde und ist ein Vorbild.", person: "Die Ältesten der Gemeinden", story: "Petrus ermahnt die Ältesten, die Gemeinde gern und als Vorbild zu leiten, nicht aus Zwang.", ref: "1. Petrus 5,1-3"),
        15: RankInfo(meaning: "Ein Richter sucht Gerechtigkeit und schafft Frieden.", person: "Debora", story: "Die Prophetin Debora richtete Israel unter einer Palme, und die Menschen kamen zu ihr, um Recht zu finden.", ref: "Richter 4,4-5"),
        16: RankInfo(meaning: "Ein Priester tritt im Gebet vor Gott für andere ein.", person: "Aaron", story: "Gott bestimmte Aaron zum Priester. Später schreibt Petrus, dass alle Glaubenden eine königliche Priesterschaft sind.", ref: "1. Petrus 2,9"),
        17: RankInfo(meaning: "Ein Evangelist erzählt anderen die gute Nachricht von Jesus.", person: "Philippus", story: "Philippus erklärte einem Kämmerer aus Äthiopien die Schrift und taufte ihn.", ref: "Apostelgeschichte 8,26-40"),
        18: RankInfo(meaning: "Ein Apostel ist ein Gesandter, der die Botschaft von Jesus in die Welt trägt.", person: "Paulus", story: "Paulus nannte sich „Knecht Jesu Christi, berufen zum Apostel“ und reiste durch viele Länder.", ref: "Römer 1,1"),
        19: RankInfo(meaning: "Ein Hüter des Glaubens bleibt treu – auch in schweren Zeiten.", person: "Paulus am Ende seines Lebens", story: "Kurz vor seinem Tod schrieb Paulus: Ich habe einen guten Kampf gekämpft, den Lauf vollendet, Glauben gehalten.", ref: "2. Timotheus 4,7"),
        20: RankInfo(meaning: "Ein Prophet hört auf Gott und ist bereit, sich von ihm senden zu lassen.", person: "Jesaja", story: "Als Gott fragte, wen er senden solle, antwortete Jesaja: „Hier bin ich; sende mich!“", ref: "Jesaja 6,8")
    ]
}

struct RankInfoSheet: View {
    let rank: Rank
    @AppStorage("lang") private var lang = "de"
    var body: some View {
        let t = Loc(lang)
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(t("Stufe \(rank.level)", "Rank \(rank.level)")).font(.app(size: 13, weight: .semibold)).foregroundStyle(Theme.gold)
                Text(rank.name(lang != "de")).font(.app(size: 28, weight: .bold)).foregroundStyle(Theme.text)
                if let i = RankInfos.de[rank.level] {
                    Text(i.meaning).font(.app(size: 16)).foregroundStyle(Theme.text)
                    VStack(alignment: .leading, spacing: 6) {
                        Label(t("Vorbild aus der Bibel: \(i.person)", "Example from the Bible: \(i.person)"), systemImage: "person.fill")
                            .font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.gold)
                        Text(i.story).font(.app(size: 15)).foregroundStyle(Theme.text)
                        ReadPassageButton(source: i.ref)
                    }
                    .padding(16).frame(maxWidth: .infinity, alignment: .leading).card(Theme.goldSoft, stroke: Theme.gold.opacity(0.3), radius: 20)
                }
                Text(t("Ab \(rank.xp) Punkten", "From \(rank.xp) points")).font(.app(size: 13)).foregroundStyle(Theme.muted)
            }
            .padding(24)
        }
        .presentationDetents([.medium, .large])
        .presentationBackground(Theme.bg)
    }
}


/// Belohnung: Farbe der Kerze im Spiel „Licht der Welt“
enum CandleColor: String, CaseIterable {
    case gold, weiss, rot, blau, gruen, lila, rose, tuerkis, silber, kupfer, himmel, rubin, bernstein, perle, smaragd, osterlicht, advent, feuer
    var level: Int {
        switch self {
        case .gold: return 1
        case .weiss: return 2
        case .rot: return 4
        case .blau: return 6
        case .gruen: return 9
        case .lila: return 12
        case .rose: return 3
        case .tuerkis: return 5
        case .silber: return 7
        case .kupfer: return 8
        case .himmel: return 10
        case .rubin: return 11
        case .bernstein: return 13
        case .perle: return 14
        case .smaragd: return 15
        case .osterlicht: return 16
        case .advent: return 17
        case .feuer: return 18
        }
    }
    var color: Color {
        switch self {
        case .gold: return Color(hex: 0xF2C14E)
        case .weiss: return Color(hex: 0xF5F1E6)
        case .rot: return Color(hex: 0xE8584A)
        case .blau: return Color(hex: 0x6FB7F2)
        case .gruen: return Color(hex: 0x6EE7A0)
        case .lila: return Color(hex: 0xC59BF5)
        case .rose: return Color(hex: 0xF5A9C0)
        case .tuerkis: return Color(hex: 0x5FD6D0)
        case .silber: return Color(hex: 0xD6DAE2)
        case .kupfer: return Color(hex: 0xE8A877)
        case .himmel: return Color(hex: 0xA9D4FF)
        case .rubin: return Color(hex: 0xF0607E)
        case .bernstein: return Color(hex: 0xFFB547)
        case .perle: return Color(hex: 0xEEE8F5)
        case .smaragd: return Color(hex: 0x3FD69A)
        case .osterlicht: return Color(hex: 0xFFF2B0)
        case .advent: return Color(hex: 0x9F86D9)
        case .feuer: return Color(hex: 0xFF7A3D)
        }
    }
    func title(_ en: Bool) -> String {
        switch self {
        case .gold: return en ? "Gold" : "Gold"
        case .weiss: return en ? "White" : "Weiß"
        case .rot: return en ? "Red" : "Rot"
        case .blau: return en ? "Blue" : "Blau"
        case .gruen: return en ? "Green" : "Grün"
        case .lila: return en ? "Purple" : "Lila"
        case .rose: return en ? "Rosé" : "Rosé"
        case .tuerkis: return en ? "Turquoise" : "Türkis"
        case .silber: return en ? "Silver" : "Silber"
        case .kupfer: return en ? "Copper" : "Kupfer"
        case .himmel: return en ? "Sky blue" : "Himmelblau"
        case .rubin: return en ? "Ruby" : "Rubin"
        case .bernstein: return en ? "Amber" : "Bernstein"
        case .perle: return en ? "Pearl" : "Perle"
        case .smaragd: return en ? "Emerald" : "Smaragd"
        case .osterlicht: return en ? "Easter light" : "Osterlicht"
        case .advent: return en ? "Advent violet" : "Advent-Violett"
        case .feuer: return en ? "Pentecost fire" : "Pfingstfeuer"
        }
    }
    static var current: CandleColor { CandleColor(rawValue: UserDefaults.standard.string(forKey: "game.candleColor") ?? "gold") ?? .gold }
}
