import SwiftUI
import UIKit

// MARK: - Alle 40 Stufen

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
                     : t("40 Stufen vom Suchenden bis zum Propheten. Lesen, beten, Aufgaben – alles bringt dich weiter. Bis zum Propheten sind es 40.000 Senfkörner, mit den drei Tagesaufgaben etwa 6 bis 7 Monate.",
                         "40 ranks from seeker to prophet. Reading, praying, tasks – everything moves you forward. Prophet takes 40,000 seeds – about 6 to 7 months with the three daily tasks."))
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
                        if r.level < 40 { Divider().overlay(Theme.line) }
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
                Image(systemName: rank.level >= 40 ? "crown.fill" : "sparkles")
                    .font(.app(size: 54)).foregroundStyle(Theme.gold)
                    .symbolEffect(.bounce, value: show)
                Text(t("Neue Stufe!", "New rank!"))
                    .font(.app(size: 14, weight: .bold)).tracking(1.5).foregroundStyle(Theme.gold)
                Text(rank.name(en))
                    .font(.app(size: 40, weight: .bold, design: .serif)).foregroundStyle(.white)
                Text(rank.desc(en)).font(.app(size: 16)).foregroundStyle(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                Text(t("Stufe \(rank.level) von 40", "Rank \(rank.level) of 40"))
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
        2: RankInfo(meaning: "Wer fragt, will wirklich verstehen. Jesus schickt niemanden mit seinen Fragen weg.", person: "Nikodemus", story: "Nikodemus kam in der Nacht zu Jesus und stellte ihm seine Fragen. Jesus nahm sich Zeit und sprach mit ihm über das neue Leben aus Gott.", ref: "Johannes 3,1-3"),
        3: RankInfo(meaning: "Ein Hörender nimmt sich Zeit, Gottes Wort zuzuhören, statt nur beschäftigt zu sein.", person: "Maria von Bethanien", story: "Sie setzte sich zu Jesu Füßen und hörte ihm zu, während ihre Schwester Marta viel arbeitete.", ref: "Lukas 10,38-42"),
        4: RankInfo(meaning: "Ein Geheilter hat erlebt, dass Jesus hilft – und geht nun mit ihm.", person: "Bartimäus", story: "Der blinde Bartimäus rief laut nach Jesus, obwohl andere ihn zum Schweigen bringen wollten. Jesus machte ihn sehend, und er folgte ihm auf dem Weg.", ref: "Markus 10,46-52"),
        5: RankInfo(meaning: "Ein Fischer lässt sich rufen und folgt Jesus nach – mitten aus dem Alltag.", person: "Petrus und Andreas", story: "Jesus rief die beiden Fischer am See Genezareth: Er wolle sie zu Menschenfischern machen. Sie verließen ihre Netze.", ref: "Matthäus 4,18-20"),
        6: RankInfo(meaning: "Ein Sämann gibt weiter, was er bekommen hat, und überlässt Gott das Wachsen.", person: "Der Sämann im Gleichnis", story: "Jesus erzählt von einem Sämann: Manches fällt auf den Weg, manches unter Dornen – aber auf gutem Land bringt der Samen viel Frucht.", ref: "Matthäus 13,3-8"),
        7: RankInfo(meaning: "Ein Hirte sorgt für andere, schützt sie und geht ihnen nach.", person: "David", story: "Als junger Hirte hütete David die Schafe seines Vaters und schützte sie vor Löwe und Bär.", ref: "1. Samuel 17,34-35"),
        8: RankInfo(meaning: "Ein Pilger geht los, auch wenn er das Ziel noch nicht sieht, weil Gott mitgeht.", person: "Abraham", story: "Gott rief Abraham aus seiner Heimat fort. Er ging, ohne zu wissen, wohin er kommen würde, und vertraute auf Gottes Zusage.", ref: "Hebräer 11,8-10"),
        9: RankInfo(meaning: "Ein Schüler lernt von einem Vorbild im Glauben und bleibt dabei.", person: "Timotheus", story: "Timotheus kannte die Schrift von Kind auf und lernte als Begleiter von Paulus.", ref: "2. Timotheus 3,14-15"),
        10: RankInfo(meaning: "Ein Beter schüttet Gott sein Herz aus – im Kummer genauso wie in der Freude.", person: "Hanna", story: "Hanna weinte im Heiligtum und betete still um ein Kind. Gott hörte sie, und sie nannte ihren Sohn Samuel.", ref: "1. Samuel 1,10-20"),
        11: RankInfo(meaning: "Ein Jünger folgt Jesus nach und lebt in seiner Gemeinschaft.", person: "Die Zwölf", story: "Jesus rief zwölf Menschen zu sich, damit sie bei ihm seien und er sie aussende.", ref: "Markus 3,13-19"),
        12: RankInfo(meaning: "Ein Gastgeber öffnet Haus und Herz. So wird ein Zuhause zum Ort des Glaubens.", person: "Lydia", story: "Die Purpurhändlerin Lydia hörte Paulus zu, ließ sich taufen und lud die Boten in ihr Haus ein.", ref: "Apostelgeschichte 16,14-15"),
        13: RankInfo(meaning: "Ein Diener hilft anderen, ohne groß sein zu wollen.", person: "Jesus selbst", story: "Beim letzten Abendmahl wusch Jesus seinen Jüngern die Füße – ein Vorbild für das Dienen.", ref: "Johannes 13,1-15"),
        14: RankInfo(meaning: "Ein Helfer geht nicht vorbei. Er fragt, wer ihn gerade braucht.", person: "Der barmherzige Samariter", story: "Zwei gingen an dem Verletzten vorbei. Der Samariter blieb stehen, verband seine Wunden und bezahlte seine Pflege.", ref: "Lukas 10,30-37"),
        15: RankInfo(meaning: "Ein Türhüter ist lieber an der kleinsten Stelle bei Gott als woanders groß.", person: "Die Söhne Korach", story: "Im Psalm heißt es: Lieber an der Tür im Haus Gottes stehen als lange bei den Gottlosen wohnen.", ref: "Psalm 84,11"),
        16: RankInfo(meaning: "Ein Lichtträger hält seinen Glauben wach und macht es um sich herum heller.", person: "Die klugen Jungfrauen", story: "Fünf Jungfrauen nahmen Öl für ihre Lampen mit. Als der Bräutigam mitten in der Nacht kam, brannte ihr Licht.", ref: "Matthäus 25,1-10"),
        17: RankInfo(meaning: "Ein Sänger lobt Gott mit Musik und Liedern.", person: "Asaf", story: "David bestellte Asaf und andere Leviten, um vor der Bundeslade zu singen und Gott zu loben.", ref: "1. Chronik 16,4-7"),
        18: RankInfo(meaning: "Ein Baumeister packt mit an und macht anderen Mut, nicht aufzugeben.", person: "Nehemia", story: "Nehemia sah die zerstörten Mauern Jerusalems, betete und rief alle zum Aufbau. In 52 Tagen war die Mauer fertig.", ref: "Nehemia 2,17-18"),
        19: RankInfo(meaning: "Ein Schreiber bewahrt Gottes Wort und schreibt es auf, damit andere es lesen können.", person: "Baruch", story: "Baruch schrieb alle Worte auf, die Gott dem Propheten Jeremia gesagt hatte.", ref: "Jeremia 36,4"),
        20: RankInfo(meaning: "Ein Bote erzählt weiter, was er selbst erlebt hat.", person: "Maria Magdalena", story: "Maria Magdalena sah den Auferstandenen als Erste. Sie lief zu den Jüngern und sagte ihnen: Ich habe den Herrn gesehen.", ref: "Johannes 20,11-18"),
        21: RankInfo(meaning: "Ein Schriftgelehrter studiert Gottes Wort gründlich und lebt danach.", person: "Esra", story: "Esra richtete sein Herz darauf, das Gesetz des Herrn zu erforschen, es zu tun und zu lehren.", ref: "Esra 7,10"),
        22: RankInfo(meaning: "Ein Wächter achtet auf sich und auf andere und warnt, wenn Gefahr droht.", person: "Hesekiel", story: "Gott setzte Hesekiel als Wächter über das Haus Israel. Er sollte hören, was Gott sagt, und es weitergeben.", ref: "Hesekiel 3,17"),
        23: RankInfo(meaning: "Ein Diakon kümmert sich ganz praktisch um Menschen in Not.", person: "Stephanus", story: "Stephanus wurde mit sechs anderen gewählt, um die Versorgung der Witwen zu übernehmen – voll Glauben und Heiligem Geist.", ref: "Apostelgeschichte 6,1-7"),
        24: RankInfo(meaning: "Ein Tröster hört zu, bleibt da und richtet auf.", person: "Barnabas", story: "Die Apostel nannten Josef „Barnabas“, Sohn des Trostes. Er half den Armen und stellte sich an die Seite von Paulus.", ref: "Apostelgeschichte 4,36-37"),
        25: RankInfo(meaning: "Ein Lehrer hilft anderen, den Glauben besser zu verstehen.", person: "Priszilla und Aquila", story: "Das Ehepaar nahm den Prediger Apollos zu sich und erklärte ihm den Weg Gottes noch genauer.", ref: "Apostelgeschichte 18,24-26"),
        26: RankInfo(meaning: "Ein Friedensstifter findet Worte, die Streit beenden.", person: "Abigail", story: "David wollte im Zorn zuschlagen. Abigail ging ihm klug entgegen und bewahrte ihn davor, Blut zu vergießen.", ref: "1. Samuel 25,32-33"),
        27: RankInfo(meaning: "Ein Ältester trägt Verantwortung in der Gemeinde und ist ein Vorbild.", person: "Die Ältesten der Gemeinden", story: "Petrus ermahnt die Ältesten, die Gemeinde gern und als Vorbild zu leiten, nicht aus Zwang.", ref: "1. Petrus 5,1-3"),
        28: RankInfo(meaning: "Ein Kämpfer des Glaubens verlässt sich nicht auf die eigene Stärke, sondern auf Gott.", person: "Gideon", story: "Mit nur 300 Mann zog Gideon los. Gott wollte zeigen, dass die Rettung nicht von der Menge abhängt.", ref: "Richter 7,7"),
        29: RankInfo(meaning: "Ein Richter sucht Gerechtigkeit und schafft Frieden.", person: "Debora", story: "Die Prophetin Debora richtete Israel unter einer Palme, und die Menschen kamen zu ihr, um Recht zu finden.", ref: "Richter 4,4-5"),
        30: RankInfo(meaning: "Ein Weiser fragt zuerst, was gut und recht ist, und dann, was ihm nützt.", person: "Salomo", story: "Salomo durfte sich etwas wünschen. Er bat nicht um Reichtum, sondern um ein gehorsames Herz, das Gut und Böse unterscheidet.", ref: "1. Könige 3,9"),
        31: RankInfo(meaning: "Ein Priester tritt im Gebet vor Gott für andere ein.", person: "Aaron", story: "Gott bestimmte Aaron zum Priester. Später schreibt Petrus, dass alle Glaubenden eine königliche Priesterschaft sind.", ref: "1. Petrus 2,9"),
        32: RankInfo(meaning: "Ein Fürsprecher nutzt seinen Platz, um andere zu schützen – auch wenn es Mut kostet.", person: "Ester", story: "Ester ging ungerufen zum König und riskierte ihr Leben, um ihr Volk zu retten.", ref: "Ester 4,14-16"),
        33: RankInfo(meaning: "Ein Evangelist erzählt anderen die gute Nachricht von Jesus.", person: "Philippus", story: "Philippus erklärte einem Kämmerer aus Äthiopien die Schrift und taufte ihn.", ref: "Apostelgeschichte 8,26-40"),
        34: RankInfo(meaning: "Ein Bekenner sagt offen, wer Jesus für ihn ist.", person: "Simon Petrus", story: "Jesus fragte: Wer sagt denn ihr, dass ich sei? Petrus antwortete: Du bist Christus, des lebendigen Gottes Sohn.", ref: "Matthäus 16,15-16"),
        35: RankInfo(meaning: "Ein Apostel ist ein Gesandter, der die Botschaft von Jesus in die Welt trägt.", person: "Paulus", story: "Paulus nannte sich „Knecht Jesu Christi, berufen zum Apostel“ und reiste durch viele Länder.", ref: "Römer 1,1"),
        36: RankInfo(meaning: "Ein Zeuge stellt nicht sich selbst in die Mitte, sondern Jesus.", person: "Johannes der Täufer", story: "Johannes kam, um von dem Licht zu zeugen. Er sagte über Jesus: Er muss wachsen, ich aber muss abnehmen.", ref: "Johannes 1,6-8"),
        37: RankInfo(meaning: "Ein Hüter des Glaubens bleibt treu – auch in schweren Zeiten.", person: "Paulus am Ende seines Lebens", story: "Kurz vor seinem Tod schrieb Paulus: Ich habe einen guten Kampf gekämpft, den Lauf vollendet, Glauben gehalten.", ref: "2. Timotheus 4,7"),
        38: RankInfo(meaning: "Eine Säule trägt mit, still und verlässlich.", person: "Jakobus, Petrus und Johannes", story: "Paulus nennt die drei „Säulen“ der ersten Gemeinde. Sie reichten ihm die Hand und teilten sich die Arbeit.", ref: "Galater 2,9"),
        39: RankInfo(meaning: "Ein Freund Gottes redet mit ihm wie mit einem Vertrauten und hört auf ihn.", person: "Mose", story: "Der HERR redete mit Mose von Angesicht zu Angesicht, wie ein Mann mit seinem Freund redet.", ref: "2. Mose 33,11"),
        40: RankInfo(meaning: "Ein Prophet hört auf Gott und ist bereit, sich von ihm senden zu lassen.", person: "Jesaja", story: "Als Gott fragte, wen er senden solle, antwortete Jesaja: „Hier bin ich; sende mich!“", ref: "Jesaja 6,8")
    ]
    static let en: [Int: RankInfo] = [
        1: RankInfo(meaning: "A seeker asks about God and wants to know him – with open questions and an open heart.", person: "Zacchaeus", story: "The tax collector really wanted to see Jesus and climbed a tree. Jesus saw him and came to his house.", ref: "Luke 19:1-10"),
        2: RankInfo(meaning: "Whoever asks truly wants to understand. Jesus sends no one away with their questions.", person: "Nicodemus", story: "Nicodemus came to Jesus by night with his questions. Jesus took time and spoke with him about new life from God.", ref: "John 3:1-3"),
        3: RankInfo(meaning: "A listener takes time to hear God’s word instead of only being busy.", person: "Mary of Bethany", story: "While Martha was busy serving, Mary sat at Jesus’ feet and listened. Jesus said she had chosen the good part.", ref: "Luke 10:38-42"),
        4: RankInfo(meaning: "A healed one has experienced Jesus’ help – and now walks with him.", person: "Bartimaeus", story: "Blind Bartimaeus cried out to Jesus although others told him to be quiet. Jesus gave him sight, and he followed him on the way.", ref: "Mark 10:46-52"),
        5: RankInfo(meaning: "A fisherman lets himself be called and follows Jesus – right out of everyday life.", person: "Peter and Andrew", story: "Jesus called two brothers from their nets to become fishers of men. They followed him at once.", ref: "Matthew 4:18-20"),
        6: RankInfo(meaning: "A sower passes on what he has received and leaves the growing to God.", person: "The sower in the parable", story: "Jesus tells of a sower: some seed falls by the wayside, some among thorns – but on good ground it bears much fruit.", ref: "Matthew 13:3-8"),
        7: RankInfo(meaning: "A shepherd cares for others, protects them and goes after them.", person: "David", story: "As a young shepherd David protected his father’s sheep from lion and bear and trusted in God.", ref: "1 Samuel 17:34-35"),
        8: RankInfo(meaning: "A pilgrim sets out without yet seeing the goal, because God goes along.", person: "Abraham", story: "God called Abraham away from his home. He went without knowing where he would arrive, trusting God’s promise.", ref: "Hebrews 11:8-10"),
        9: RankInfo(meaning: "A student learns from an example in the faith and stays with it.", person: "Timothy", story: "Timothy knew the holy scriptures from childhood and learned from Paul. Paul encouraged him to continue in them.", ref: "2 Timothy 3:14-15"),
        10: RankInfo(meaning: "One who prays pours out the heart to God – in sorrow as well as in joy.", person: "Hannah", story: "Hannah wept in the sanctuary and silently prayed for a child. God heard her, and she named her son Samuel.", ref: "1 Samuel 1:10-20"),
        11: RankInfo(meaning: "A disciple follows Jesus and lives in his fellowship.", person: "The Twelve", story: "Jesus called twelve men to be with him and sent them out to preach.", ref: "Mark 3:13-19"),
        12: RankInfo(meaning: "A host opens house and heart. That is how a home becomes a place of faith.", person: "Lydia", story: "Lydia, a seller of purple, listened to Paul, was baptized and invited the messengers into her house.", ref: "Acts 16:14-15"),
        13: RankInfo(meaning: "A servant asks how he can help others, not how he can look great.", person: "Jesus himself", story: "Jesus washed his disciples’ feet and said: I have given you an example.", ref: "John 13:1-15"),
        14: RankInfo(meaning: "A helper does not walk by, but asks who needs him now.", person: "The good Samaritan", story: "Two passed by the injured man. The Samaritan stopped, bound up his wounds and paid for his care.", ref: "Luke 10:30-37"),
        15: RankInfo(meaning: "A doorkeeper is happy to be near God – even in a small place.", person: "The sons of Korah", story: "They sang that they would rather be a doorkeeper in the house of God than live among the wicked.", ref: "Psalm 84:10"),
        16: RankInfo(meaning: "A light bearer keeps faith awake and brightens the world around.", person: "The wise virgins", story: "Five virgins took oil with their lamps. When the bridegroom came in the middle of the night, their light was burning.", ref: "Matthew 25:1-10"),
        17: RankInfo(meaning: "A singer praises God with heart and voice, in good and hard days.", person: "Asaph", story: "David appointed Asaph to praise God with music. Many psalms bear his name.", ref: "1 Chronicles 16:4-7"),
        18: RankInfo(meaning: "A builder lends a hand and encourages others not to give up.", person: "Nehemiah", story: "Nehemiah saw Jerusalem’s broken walls, prayed and called everyone to rebuild. The wall was finished in 52 days.", ref: "Nehemiah 2:17-18"),
        19: RankInfo(meaning: "A scribe keeps God’s word and passes it on faithfully.", person: "Baruch", story: "Baruch wrote down everything that God said to Jeremiah.", ref: "Jeremiah 36:4"),
        20: RankInfo(meaning: "A messenger tells what he or she has experienced.", person: "Mary Magdalene", story: "Mary Magdalene was the first to see the risen Jesus. She went to the disciples and told them that she had seen the Lord.", ref: "John 20:11-18"),
        21: RankInfo(meaning: "A scholar studies the scriptures, lives by them and teaches them.", person: "Ezra", story: "Ezra had prepared his heart to seek the law of the Lord, to do it and to teach it.", ref: "Ezra 7:10"),
        22: RankInfo(meaning: "A watchman looks out for himself and for others and warns when danger comes.", person: "Ezekiel", story: "God made Ezekiel a watchman over the house of Israel. He was to hear what God says and pass it on.", ref: "Ezekiel 3:17"),
        23: RankInfo(meaning: "A deacon serves the church in practical ways, full of faith.", person: "Stephen", story: "Stephen was chosen with six others to care for the poor. He was full of faith and the Holy Spirit.", ref: "Acts 6:1-7"),
        24: RankInfo(meaning: "A comforter listens, stays and lifts others up.", person: "Barnabas", story: "The apostles called Joseph “Barnabas”, son of consolation. He helped the poor and stood by Paul.", ref: "Acts 4:36-37"),
        25: RankInfo(meaning: "A teacher explains the way of God in love and patience.", person: "Priscilla and Aquila", story: "They took Apollos in and explained the way of God to him more exactly.", ref: "Acts 18:24-26"),
        26: RankInfo(meaning: "A peacemaker finds words that end strife.", person: "Abigail", story: "David was about to strike in anger. Abigail wisely went to meet him and kept him from shedding blood.", ref: "1 Samuel 25:32-33"),
        27: RankInfo(meaning: "An elder looks after others, not by force but as an example.", person: "The elders of the churches", story: "Peter asks the elders to feed God’s flock willingly and to be examples.", ref: "1 Peter 5:1-3"),
        28: RankInfo(meaning: "A fighter of faith does not rely on his own strength but on God.", person: "Gideon", story: "Gideon set out with only 300 men. God wanted to show that rescue does not depend on numbers.", ref: "Judges 7:7"),
        29: RankInfo(meaning: "A judge decides wisely and listens to God first.", person: "Deborah", story: "Under a palm tree Deborah judged Israel. She gave courage when others hesitated.", ref: "Judges 4:4-5"),
        30: RankInfo(meaning: "The wise ask first what is good and right, and only then what benefits them.", person: "Solomon", story: "Solomon could wish for anything. He did not ask for riches, but for an understanding heart to discern good and bad.", ref: "1 Kings 3:9"),
        31: RankInfo(meaning: "A priest stands before God for others and prays for them.", person: "Aaron", story: "Aaron bore the names of the tribes on his heart. Peter says that all Christians are a royal priesthood.", ref: "1 Peter 2:9"),
        32: RankInfo(meaning: "An advocate uses his position to protect others – even when it takes courage.", person: "Esther", story: "Esther went to the king uncalled and risked her life to save her people.", ref: "Esther 4:14-16"),
        33: RankInfo(meaning: "An evangelist tells others the good news in a way they understand.", person: "Philip", story: "Philip explained the scriptures to the Ethiopian on the road and baptized him.", ref: "Acts 8:26-40"),
        34: RankInfo(meaning: "A confessor says openly who Jesus is to him.", person: "Simon Peter", story: "Jesus asked his disciples who they said he was. Peter answered: Thou art the Christ, the Son of the living God.", ref: "Matthew 16:15-16"),
        35: RankInfo(meaning: "An apostle is sent by Jesus to carry the gospel into the world.", person: "Paul", story: "Paul, once a persecutor, was called by Jesus and brought the gospel to many nations.", ref: "Romans 1:1"),
        36: RankInfo(meaning: "A witness does not put himself at the center, but Jesus.", person: "John the Baptist", story: "John came to bear witness of the Light. He said of Jesus: He must increase, but I must decrease.", ref: "John 1:6-8"),
        37: RankInfo(meaning: "A keeper of the faith stays faithful to the end.", person: "Paul at the end of his life", story: "Paul wrote: I have fought a good fight, I have finished my course, I have kept the faith.", ref: "2 Timothy 4:7"),
        38: RankInfo(meaning: "A pillar helps to carry, quietly and reliably.", person: "James, Peter and John", story: "Paul calls the three “pillars” of the first church. They gave him the right hand of fellowship and shared the work.", ref: "Galatians 2:9"),
        39: RankInfo(meaning: "A friend of God talks with him as with a trusted companion and listens to him.", person: "Moses", story: "The Lord spoke to Moses face to face, as a man speaks to his friend.", ref: "Exodus 33:11"),
        40: RankInfo(meaning: "A prophet hears God’s voice and passes on his word with courage.", person: "Isaiah", story: "When God asked whom he should send, Isaiah answered: Here am I; send me.", ref: "Isaiah 6:8")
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
                if let i = (lang == "de" ? RankInfos.de : RankInfos.en)[rank.level] {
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
        case .weiss: return 3
        case .rot: return 7
        case .blau: return 11
        case .gruen: return 17
        case .lila: return 23
        case .rose: return 5
        case .tuerkis: return 9
        case .silber: return 13
        case .kupfer: return 15
        case .himmel: return 19
        case .rubin: return 21
        case .bernstein: return 25
        case .perle: return 27
        case .smaragd: return 29
        case .osterlicht: return 31
        case .advent: return 33
        case .feuer: return 35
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
