import SwiftUI

// MARK: - Neue Spiele (v1.9): Bibel-Memory, Wer bin ich?, Lückentext, Stimmt's?

/// Englisch (US) für die neuen Spiele
private let gameEN: [String: String] = [
    "Noah": "Noah",
    "Arche": "Ark",
    "Mose": "Moses",
    "Zehn Gebote": "Ten Commandments",
    "Goliat": "Goliath",
    "Löwengrube": "Lions' den",
    "Jona": "Jonah",
    "Großer Fisch": "Great fish",
    "Josef": "Joseph",
    "Bunter Rock": "Coat of many colors",
    "Zachäus": "Zacchaeus",
    "Maulbeerbaum": "Sycamore tree",
    "Elia": "Elijah",
    "Feuriger Wagen": "Chariot of fire",
    "Paulus": "Paul",
    "Damaskus": "Damascus",
    "Sterne zählen": "Counting the stars",
    "Lazarus": "Lazarus",
    "Aus dem Grab": "Out of the tomb",
    "Petrus": "Peter",
    "Hahnenschrei": "Rooster's crow",
    "Johannes der Täufer": "John the Baptist",
    "Jordan": "Jordan",
    "Rut": "Ruth",
    "Ährenfeld": "Barley field",
    "Maria": "Mary",
    "David": "David",
    "Daniel": "Daniel",
    "Abraham": "Abraham",
    "1. Mose 6": "Genesis 6",
    "2. Mose 20": "Exodus 20",
    "1. Samuel 17": "1 Samuel 17",
    "Daniel 6": "Daniel 6",
    "Jona 2": "Jonah 2",
    "1. Mose 37": "Genesis 37",
    "Lukas 19": "Luke 19",
    "2. Könige 2": "2 Kings 2",
    "Apostelgeschichte 9": "Acts 9",
    "1. Mose 15": "Genesis 15",
    "Johannes 11": "John 11",
    "Lukas 22": "Luke 22",
    "Markus 1": "Mark 1",
    "Rut 2": "Ruth 2",
    "2. Mose 3": "Exodus 3",
    "Jona 1": "Jonah 1",
    "Rut 1": "Ruth 1",
    "Lukas 1": "Luke 1",
    "Lukas 2": "Luke 2",
    "2. Mose 14": "Exodus 14",
    "Markus 3": "Mark 3",
    "1. Samuel 10": "1 Samuel 10",
    "Johannes 2": "John 2",
    "Matthäus 4": "Matthew 4",
    "Offenbarung 1": "Revelation 1",
    "Römer 1": "Romans 1",
    "Psalm 23": "Psalm 23",
    "2. Mose 19": "Exodus 19",
    "Ich wurde als Baby in einem Körbchen am Nil gefunden.": "As a baby I was found in a basket on the Nile.",
    "Gott sprach aus einem brennenden Dornbusch zu mir.": "God spoke to me from a burning bush.",
    "Ich führte das Volk Israel aus Ägypten.": "I led the people of Israel out of Egypt.",
    "Ich war Hirte und spielte Harfe.": "I was a shepherd and played the harp.",
    "Ich besiegte einen Riesen mit einer Schleuder.": "I defeated a giant with a sling.",
    "Später wurde ich König von Israel.": "Later I became king of Israel.",
    "Ich lebte in einer Zeit voller Gewalt.": "I lived in a time full of violence.",
    "Gott gab mir den Auftrag, ein großes Schiff zu bauen.": "God told me to build a huge boat.",
    "Nach der Flut sah ich den Regenbogen.": "After the flood I saw the rainbow.",
    "Ich war Fischer am See Genezareth.": "I was a fisherman on the Sea of Galilee.",
    "Ich ging Jesus auf dem Wasser entgegen.": "I walked on the water toward Jesus.",
    "Ich verleugnete Jesus dreimal, bevor der Hahn krähte.": "I denied Jesus three times before the rooster crowed.",
    "Zuerst verfolgte ich die Christen.": "At first I persecuted the Christians.",
    "Auf dem Weg nach Damaskus begegnete mir Jesus.": "On the road to Damascus I met Jesus.",
    "Ich schrieb viele Briefe, zum Beispiel an die Römer.": "I wrote many letters, for example to the Romans.",
    "Gott schickte mich nach Ninive.": "God sent me to Nineveh.",
    "Ich floh mit einem Schiff in die andere Richtung.": "I fled on a ship in the opposite direction.",
    "Ein großer Fisch verschluckte mich.": "A great fish swallowed me.",
    "Ich lebte als junger Mann in Babylon.": "As a young man I lived in Babylon.",
    "Ich deutete die Träume des Königs.": "I interpreted the king's dreams.",
    "Gott bewahrte mich in der Löwengrube.": "God protected me in the lions' den.",
    "Ich hatte elf Brüder.": "I had eleven brothers.",
    "Meine Brüder verkauften mich nach Ägypten.": "My brothers sold me into Egypt.",
    "Später wurde ich ein mächtiger Mann beim Pharao.": "Later I became a powerful man under Pharaoh.",
    "Ich war Oberzöllner in Jericho.": "I was the chief tax collector in Jericho.",
    "Ich war klein und stieg auf einen Baum.": "I was short and climbed a tree.",
    "Jesus kehrte in meinem Haus ein.": "Jesus came to stay at my house.",
    "Ich stammte aus Moab.": "I came from Moab.",
    "Ich sagte: Wo du hingehst, da will ich auch hingehen.": "I said: Where you go, I will go.",
    "Ich wurde die Urgroßmutter von König David.": "I became the great-grandmother of King David.",
    "Der Engel Gabriel besuchte mich.": "The angel Gabriel visited me.",
    "Ich war mit Josef verlobt.": "I was engaged to Joseph.",
    "Ich brachte Jesus in Bethlehem zur Welt.": "I gave birth to Jesus in Bethlehem.",
    "Gott rief mich, meine Heimat zu verlassen.": "God called me to leave my homeland.",
    "Gott versprach mir Nachkommen so zahlreich wie die Sterne.": "God promised me descendants as many as the stars.",
    "Mein Sohn hieß Isaak.": "My son was named Isaac.",
    "Raben brachten mir Brot und Fleisch.": "Ravens brought me bread and meat.",
    "Auf dem Berg Karmel fiel Feuer vom Himmel.": "On Mount Carmel fire fell from heaven.",
    "Ich fuhr in einem feurigen Wagen zum Himmel.": "I went up to heaven in a chariot of fire.",
    "Ich trug ein Gewand aus Kamelhaaren.": "I wore clothing made of camel's hair.",
    "Ich aß Heuschrecken und wilden Honig.": "I ate locusts and wild honey.",
    "Ich taufte Jesus im Jordan.": "I baptized Jesus in the Jordan.",
    "Jesus wurde in Nazareth geboren.": "Jesus was born in Nazareth.",
    "Er wurde in Bethlehem geboren und wuchs in Nazareth auf.": "He was born in Bethlehem and grew up in Nazareth.",
    "Mose führte das Volk Israel durch das Rote Meer.": "Moses led the people of Israel through the Red Sea.",
    "Gott teilte das Meer, und Israel ging trockenen Fußes hindurch.": "God parted the sea, and Israel walked through on dry ground.",
    "Jesus berief zwölf Jünger.": "Jesus called twelve disciples.",
    "Er wählte zwölf aus, die bei ihm sein sollten.": "He chose twelve to be with him.",
    "Jona wurde von einem Löwen verschluckt.": "Jonah was swallowed by a lion.",
    "Es war ein großer Fisch.": "It was a great fish.",
    "David war der erste König Israels.": "David was the first king of Israel.",
    "Der erste König war Saul.": "The first king was Saul.",
    "Bei der Hochzeit in Kana verwandelte Jesus Wasser in Wein.": "At the wedding in Cana, Jesus turned water into wine.",
    "Das war sein erstes Zeichen.": "That was his first sign.",
    "Petrus verleugnete Jesus zweimal.": "Peter denied Jesus twice.",
    "Es war dreimal, bevor der Hahn krähte.": "It was three times, before the rooster crowed.",
    "Jesus fastete 40 Tage in der Wüste.": "Jesus fasted 40 days in the wilderness.",
    "Danach wurde er vom Teufel versucht.": "Afterward he was tempted by the devil.",
    "Abraham baute die Arche.": "Abraham built the ark.",
    "Die Arche baute Noah.": "Noah built the ark.",
    "Lazarus war der Bruder von Maria und Marta.": "Lazarus was the brother of Mary and Martha.",
    "Jesus weckte ihn in Betanien vom Tod auf.": "Jesus raised him from the dead in Bethany.",
    "Zachäus war Fischer.": "Zacchaeus was a fisherman.",
    "Er war Oberzöllner in Jericho.": "He was the chief tax collector in Jericho.",
    "Die Offenbarung ist das letzte Buch der Bibel.": "Revelation is the last book of the Bible.",
    "Sie steht ganz am Ende des Neuen Testaments.": "It comes at the very end of the New Testament.",
    "Goliat war ein Philister.": "Goliath was a Philistine.",
    "Er war der Riese aus Gat im Heer der Philister.": "He was the giant from Gath in the Philistine army.",
    "Paulus schrieb einen Brief an die Römer.": "Paul wrote a letter to the Romans.",
    "Der Römerbrief ist einer seiner bekanntesten Briefe.": "Romans is one of his best-known letters.",
    "Psalm 23 beginnt mit „Der HERR ist mein Hirte“.": "Psalm 23 begins with “The Lord is my shepherd.”",
    "Der bekannte Hirtenpsalm stammt von David.": "This well-known shepherd psalm was written by David.",
    "Die Zehn Gebote empfing Mose auf dem Berg Karmel.": "Moses received the Ten Commandments on Mount Carmel.",
    "Er empfing sie auf dem Berg Sinai.": "He received them on Mount Sinai.",
    "Bibel-Memory": "Bible memory",
    "Wer bin ich?": "Who am I?",
    "Lückentext": "Fill the gap",
    "Stimmt's?": "True or false?",
    "Neue Runde": "New round",
    "Weiter": "Next",
    "Noch ein Hinweis": "Another hint",
    "Richtig!": "Correct!",
    "Leider falsch.": "Sorry, wrong.",
    "Das stimmt. ": "That's true. ",
    "Das stimmt nicht. ": "That's not true. ",
    "Stimmt": "True",
    "Stimmt nicht": "False",
    "Je weniger Hinweise du brauchst, desto mehr Punkte.": "The fewer hints you need, the more points you get."
]
private var gEn: Bool { (UserDefaults.standard.string(forKey: "lang") ?? "de") != "de" }
/// Übersetzt einen deutschen Spieltext, wenn die App auf Englisch steht.
private func G(_ de: String) -> String { gEn ? (gameEN[de] ?? de) : de }

/// Eine Antwortzeile (grün = richtig, rot = falsch gewählt).
private struct AnswerRow: View {
    let text: String
    let state: Int   // 0 neutral, 1 richtig, 2 falsch, 3 ausgewählt
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack {
                Text(text).font(.app(size: 16, weight: .semibold)).multilineTextAlignment(.leading)
                Spacer()
                if state == 1 { Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.sage) }
                if state == 2 { Image(systemName: "xmark.circle.fill").foregroundStyle(Theme.rose) }
            }
            .foregroundStyle(Theme.text)
            .padding(14)
            .background(state == 1 ? Theme.sage.opacity(0.18) : state == 2 ? Theme.rose.opacity(0.18) : .clear,
                        in: RoundedRectangle(cornerRadius: 16))
            .card(radius: 16)
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(state == 3 ? Theme.lav : .clear, lineWidth: 2))
        }
        .buttonStyle(.plain)
    }
}

// MARK: Bibel-Memory

struct MemoryGameView: View {
    @ObservedObject private var game = GameStore.shared
    private struct MCard: Identifiable { let id: Int; let pair: Int; let text: String; let person: Bool }
    static let allPairs: [(String, String, String)] = [
        ("Noah", "Arche", "1. Mose 6"), ("Mose", "Zehn Gebote", "2. Mose 20"), ("David", "Goliat", "1. Samuel 17"),
        ("Daniel", "Löwengrube", "Daniel 6"), ("Jona", "Großer Fisch", "Jona 2"), ("Josef", "Bunter Rock", "1. Mose 37"),
        ("Zachäus", "Maulbeerbaum", "Lukas 19"), ("Elia", "Feuriger Wagen", "2. Könige 2"), ("Paulus", "Damaskus", "Apostelgeschichte 9"),
        ("Abraham", "Sterne zählen", "1. Mose 15"), ("Lazarus", "Aus dem Grab", "Johannes 11"), ("Petrus", "Hahnenschrei", "Lukas 22"),
        ("Johannes der Täufer", "Jordan", "Markus 1"), ("Rut", "Ährenfeld", "Rut 2")
    ]
    @State private var pairs: [(String, String, String)] = []
    @State private var cards: [MCard] = []
    @State private var open: [Int] = []
    @State private var found: Set<Int> = []
    @State private var tries = 0
    @State private var locked = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(G("Bibel-Memory")).font(.app(size: 26, weight: .bold)).foregroundStyle(Theme.text)
                Text(gEn ? "Find the pairs: a person and what belongs to them · \(tries) tries" : "Finde die Paare: Person und was zu ihr gehört · \(tries) Versuche").font(.app(size: 14)).foregroundStyle(Theme.muted)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
                    ForEach(cards) { c in
                        let up = open.contains(c.id) || found.contains(c.pair)
                        Button { tap(c) } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(found.contains(c.pair) ? Theme.sage.opacity(0.2) : up ? Theme.gold.opacity(0.12) : Theme.gold.opacity(0.06))
                                RoundedRectangle(cornerRadius: 14).stroke(found.contains(c.pair) ? Theme.sage : Theme.gold.opacity(0.25))
                                if up {
                                    Text(c.text).font(.app(size: 14, weight: .semibold)).multilineTextAlignment(.center)
                                        .foregroundStyle(c.person ? Theme.gold : Theme.text).padding(6)
                                } else {
                                    CrossIcon(size: 24).foregroundStyle(Theme.gold)
                                }
                            }
                            .frame(height: 84)
                        }
                        .buttonStyle(.plain).disabled(found.contains(c.pair))
                    }
                }
                if !pairs.isEmpty && found.count == pairs.count {
                    VStack(alignment: .leading, spacing: 6) {
                        Label(gEn ? "All pairs found – in \(tries) tries!" : "Alle Paare gefunden – in \(tries) Versuchen!", systemImage: "checkmark.seal.fill")
                            .font(.app(size: 16, weight: .semibold)).foregroundStyle(Theme.sage)
                        ForEach(Array(pairs.enumerated()), id: \.offset) { _, p in
                            Text("\(G(p.0)) – \(G(p.1))  ·  \(G(p.2))").font(.app(size: 13)).foregroundStyle(Theme.muted)
                        }
                    }
                    .padding(14).frame(maxWidth: .infinity, alignment: .leading).card(radius: 16)
                    Button(G("Neue Runde")) { reset() }.buttonStyle(PrimaryButtonStyle())
                }
            }
            .padding(20)
            .tabBarSpace()
        }
        .background(AppBackground())
        .onAppear { if cards.isEmpty { reset() } }
    }

    private func reset() {
        pairs = Array(Self.allPairs.shuffled().prefix(6))
        var list: [MCard] = []
        for (i, p) in pairs.enumerated() {
            list.append(MCard(id: i * 2, pair: i, text: G(p.0), person: true))
            list.append(MCard(id: i * 2 + 1, pair: i, text: G(p.1), person: false))
        }
        cards = list.shuffled(); open = []; found = []; tries = 0; locked = false
    }

    private func tap(_ c: MCard) {
        guard !locked, !open.contains(c.id) else { return }
        open.append(c.id)
        guard open.count == 2 else { return }
        tries += 1
        let a = cards.first { $0.id == open[0] }!, b = cards.first { $0.id == open[1] }!
        if a.pair == b.pair {
            found.insert(a.pair); open = []
            if found.count == pairs.count { game.win() }
        } else {
            locked = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { open = []; locked = false }
        }
    }
}

// MARK: Wer bin ich?

struct WhoAmIView: View {
    @ObservedObject private var game = GameStore.shared
    static let people: [(name: String, ref: String, hints: [String])] = [
        ("Mose", "2. Mose 3", ["Ich wurde als Baby in einem Körbchen am Nil gefunden.", "Gott sprach aus einem brennenden Dornbusch zu mir.", "Ich führte das Volk Israel aus Ägypten."]),
        ("David", "1. Samuel 17", ["Ich war Hirte und spielte Harfe.", "Ich besiegte einen Riesen mit einer Schleuder.", "Später wurde ich König von Israel."]),
        ("Noah", "1. Mose 6", ["Ich lebte in einer Zeit voller Gewalt.", "Gott gab mir den Auftrag, ein großes Schiff zu bauen.", "Nach der Flut sah ich den Regenbogen."]),
        ("Petrus", "Lukas 22", ["Ich war Fischer am See Genezareth.", "Ich ging Jesus auf dem Wasser entgegen.", "Ich verleugnete Jesus dreimal, bevor der Hahn krähte."]),
        ("Paulus", "Apostelgeschichte 9", ["Zuerst verfolgte ich die Christen.", "Auf dem Weg nach Damaskus begegnete mir Jesus.", "Ich schrieb viele Briefe, zum Beispiel an die Römer."]),
        ("Jona", "Jona 1", ["Gott schickte mich nach Ninive.", "Ich floh mit einem Schiff in die andere Richtung.", "Ein großer Fisch verschluckte mich."]),
        ("Daniel", "Daniel 6", ["Ich lebte als junger Mann in Babylon.", "Ich deutete die Träume des Königs.", "Gott bewahrte mich in der Löwengrube."]),
        ("Josef", "1. Mose 37", ["Ich hatte elf Brüder.", "Meine Brüder verkauften mich nach Ägypten.", "Später wurde ich ein mächtiger Mann beim Pharao."]),
        ("Zachäus", "Lukas 19", ["Ich war Oberzöllner in Jericho.", "Ich war klein und stieg auf einen Baum.", "Jesus kehrte in meinem Haus ein."]),
        ("Rut", "Rut 1", ["Ich stammte aus Moab.", "Ich sagte: Wo du hingehst, da will ich auch hingehen.", "Ich wurde die Urgroßmutter von König David."]),
        ("Maria", "Lukas 1", ["Der Engel Gabriel besuchte mich.", "Ich war mit Josef verlobt.", "Ich brachte Jesus in Bethlehem zur Welt."]),
        ("Abraham", "1. Mose 15", ["Gott rief mich, meine Heimat zu verlassen.", "Gott versprach mir Nachkommen so zahlreich wie die Sterne.", "Mein Sohn hieß Isaak."]),
        ("Elia", "2. Könige 2", ["Raben brachten mir Brot und Fleisch.", "Auf dem Berg Karmel fiel Feuer vom Himmel.", "Ich fuhr in einem feurigen Wagen zum Himmel."]),
        ("Johannes der Täufer", "Markus 1", ["Ich trug ein Gewand aus Kamelhaaren.", "Ich aß Heuschrecken und wilden Honig.", "Ich taufte Jesus im Jordan."])
    ]
    @State private var order: [Int] = []
    @State private var q = 0
    @State private var hints = 1
    @State private var score = 0
    @State private var picked: String? = nil
    @State private var sel: String? = nil
    @State private var choices: [String] = []

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(G("Wer bin ich?")).font(.app(size: 26, weight: .bold)).foregroundStyle(Theme.text)
                if order.isEmpty { EmptyView() }
                else if q >= order.count {
                    VStack(alignment: .leading, spacing: 6) {
                        Label(gEn ? "Done – \(score) of \(order.count * 3) points" : "Fertig – \(score) von \(order.count * 3) Punkten", systemImage: "checkmark.seal.fill")
                            .font(.app(size: 17, weight: .semibold)).foregroundStyle(Theme.sage)
                        Text(G("Je weniger Hinweise du brauchst, desto mehr Punkte.")).font(.app(size: 13)).foregroundStyle(Theme.muted)
                    }
                    .padding(14).frame(maxWidth: .infinity, alignment: .leading).card(radius: 16)
                    Button(G("Neue Runde")) { reset() }.buttonStyle(PrimaryButtonStyle())
                } else {
                    let p = Self.people[order[q]]
                    Text(gEn ? "Person \(q + 1) of \(order.count) · \(score) points" : "Person \(q + 1) von \(order.count) · \(score) Punkte").font(.app(size: 14)).foregroundStyle(Theme.muted)
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(0..<(picked == nil ? hints : 3), id: \.self) { i in
                            Text("\(i + 1). \(G(p.hints[i]))").font(.app(size: 17, design: .serif)).foregroundStyle(Theme.text)
                        }
                        if picked == nil && hints < 3 {
                            Button(G("Noch ein Hinweis")) { hints += 1 }
                                .font(.app(size: 14, weight: .semibold)).foregroundStyle(Theme.gold)
                        }
                    }
                    .padding(16).frame(maxWidth: .infinity, alignment: .leading).card(radius: 18)
                    ForEach(choices, id: \.self) { c in
                        AnswerRow(text: G(c), state: picked == nil ? (c == sel ? 3 : 0) : c == p.name ? 1 : c == picked ? 2 : 0) {
                            guard picked == nil else { return }
                            sel = c
                        }
                    }
                    if let s = sel, picked == nil {
                        ConfirmButton { picked = s; sel = nil; if s == p.name { score += 4 - hints } }
                    }
                    if picked != nil {
                        ReadPassageButton(source: G(p.ref))
                        Button(G("Weiter")) { next() }.buttonStyle(PrimaryButtonStyle())
                    }
                }
            }
            .padding(20)
            .tabBarSpace()
        }
        .background(AppBackground())
        .onAppear { if order.isEmpty { reset() } }
    }

    private func makeChoices() {
        guard q < order.count else { return }
        let name = Self.people[order[q]].name
        let others = Self.people.map { $0.name }.filter { $0 != name }.shuffled().prefix(3)
        choices = ([name] + others).sorted()
    }
    private func reset() {
        order = Array(Self.people.indices.shuffled().prefix(5)); q = 0; hints = 1; score = 0; picked = nil; sel = nil; makeChoices()
    }
    private func next() {
        q += 1; hints = 1; picked = nil; makeChoices()
        if q >= order.count && score >= 8 { game.win(2) }
    }
}

// MARK: Lückentext

struct GapTextView: View {
    @ObservedObject private var game = GameStore.shared
    @State private var verses: [GameVerse] = []
    @State private var q = 0
    @State private var score = 0
    @State private var words: [String] = []
    @State private var gap = 0
    @State private var answer = ""
    @State private var options: [String] = []
    @State private var picked: String? = nil
    @State private var sel: String? = nil

    private static func clean(_ w: String) -> String { w.trimmingCharacters(in: CharacterSet(charactersIn: ".,;:!?„“\"()")) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(G("Lückentext")).font(.app(size: 26, weight: .bold)).foregroundStyle(Theme.text)
                if verses.isEmpty { EmptyView() }
                else if q >= verses.count {
                    Label(gEn ? "\(score) of \(verses.count) correct" : "\(score) von \(verses.count) richtig", systemImage: "checkmark.seal.fill")
                        .font(.app(size: 17, weight: .semibold)).foregroundStyle(Theme.sage)
                        .padding(14).frame(maxWidth: .infinity, alignment: .leading).card(radius: 16)
                    Button(G("Neue Runde")) { reset() }.buttonStyle(PrimaryButtonStyle())
                } else {
                    Text(gEn ? "Verse \(q + 1) of \(verses.count) · Which word is missing?" : "Vers \(q + 1) von \(verses.count) · Welches Wort fehlt?").font(.app(size: 14)).foregroundStyle(Theme.muted)
                    VStack(alignment: .leading, spacing: 8) {
                        Text(verseText).font(.app(size: 19, design: .serif)).foregroundStyle(Theme.text)
                        Text(gEn ? verses[q].refEn : verses[q].refDe).font(.app(size: 13, weight: .semibold)).foregroundStyle(Theme.gold)
                    }
                    .padding(16).frame(maxWidth: .infinity, alignment: .leading).card(radius: 18)
                    ForEach(options, id: \.self) { o in
                        AnswerRow(text: o, state: picked == nil ? (o == sel ? 3 : 0) : o == answer ? 1 : o == picked ? 2 : 0) {
                            guard picked == nil else { return }
                            sel = o
                        }
                    }
                    if let s = sel, picked == nil {
                        ConfirmButton { picked = s; sel = nil; if s == answer { score += 1 } }
                    }
                    if picked != nil {
                        Button(G("Weiter")) {
                            q += 1; picked = nil
                            if q < verses.count { prepare() } else if score >= 4 { game.win() }
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    }
                }
            }
            .padding(20)
            .tabBarSpace()
        }
        .background(AppBackground())
        .onAppear { if verses.isEmpty { reset() } }
    }

    private var verseText: AttributedString {
        var out = AttributedString("„")
        for (i, w) in words.enumerated() {
            if i > 0 { out += AttributedString(" ") }
            if i == gap {
                var part = AttributedString(picked == nil ? "_____" : w)
                part.foregroundColor = picked == nil ? Theme.gold : (picked == answer ? Theme.sage : Theme.gold)
                part.font = .app(size: 19, weight: .bold, design: .serif)
                out += part
            } else { out += AttributedString(w) }
        }
        out += AttributedString("“")
        return out
    }

    private func reset() { verses = Array(GameVerses.all.shuffled().prefix(5)); q = 0; score = 0; picked = nil; sel = nil; prepare() }
    private func prepare() {
        words = (gEn ? verses[q].en : verses[q].de).split(separator: " ").map(String.init)
        let cand = words.indices.filter { Self.clean(words[$0]).count >= 4 }
        gap = cand.randomElement() ?? 0
        answer = Self.clean(words[gap])
        let pool = Set(GameVerses.all.flatMap { (gEn ? $0.en : $0.de).split(separator: " ").map { Self.clean(String($0)) } }.filter { $0.count >= 4 && $0.lowercased() != answer.lowercased() })
        options = ([answer] + Array(pool).shuffled().prefix(3)).shuffled()
    }
}

// MARK: Stimmt's?

struct TrueFalseView: View {
    @ObservedObject private var game = GameStore.shared
    static let all: [(text: String, value: Bool, why: String, ref: String)] = [
        ("Jesus wurde in Nazareth geboren.", false, "Er wurde in Bethlehem geboren und wuchs in Nazareth auf.", "Lukas 2"),
        ("Mose führte das Volk Israel durch das Rote Meer.", true, "Gott teilte das Meer, und Israel ging trockenen Fußes hindurch.", "2. Mose 14"),
        ("Jesus berief zwölf Jünger.", true, "Er wählte zwölf aus, die bei ihm sein sollten.", "Markus 3"),
        ("Jona wurde von einem Löwen verschluckt.", false, "Es war ein großer Fisch.", "Jona 2"),
        ("David war der erste König Israels.", false, "Der erste König war Saul.", "1. Samuel 10"),
        ("Bei der Hochzeit in Kana verwandelte Jesus Wasser in Wein.", true, "Das war sein erstes Zeichen.", "Johannes 2"),
        ("Petrus verleugnete Jesus zweimal.", false, "Es war dreimal, bevor der Hahn krähte.", "Lukas 22"),
        ("Jesus fastete 40 Tage in der Wüste.", true, "Danach wurde er vom Teufel versucht.", "Matthäus 4"),
        ("Abraham baute die Arche.", false, "Die Arche baute Noah.", "1. Mose 6"),
        ("Lazarus war der Bruder von Maria und Marta.", true, "Jesus weckte ihn in Betanien vom Tod auf.", "Johannes 11"),
        ("Zachäus war Fischer.", false, "Er war Oberzöllner in Jericho.", "Lukas 19"),
        ("Die Offenbarung ist das letzte Buch der Bibel.", true, "Sie steht ganz am Ende des Neuen Testaments.", "Offenbarung 1"),
        ("Goliat war ein Philister.", true, "Er war der Riese aus Gat im Heer der Philister.", "1. Samuel 17"),
        ("Paulus schrieb einen Brief an die Römer.", true, "Der Römerbrief ist einer seiner bekanntesten Briefe.", "Römer 1"),
        ("Psalm 23 beginnt mit „Der HERR ist mein Hirte“.", true, "Der bekannte Hirtenpsalm stammt von David.", "Psalm 23"),
        ("Die Zehn Gebote empfing Mose auf dem Berg Karmel.", false, "Er empfing sie auf dem Berg Sinai.", "2. Mose 19")
    ]
    @State private var order: [Int] = []
    @State private var q = 0
    @State private var score = 0
    @State private var answer: Bool? = nil
    @State private var sel: Bool? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(G("Stimmt's?")).font(.app(size: 26, weight: .bold)).foregroundStyle(Theme.text)
                if order.isEmpty { EmptyView() }
                else if q >= order.count {
                    Label(gEn ? "\(score) of \(order.count) correct" : "\(score) von \(order.count) richtig", systemImage: "checkmark.seal.fill")
                        .font(.app(size: 17, weight: .semibold)).foregroundStyle(Theme.sage)
                        .padding(14).frame(maxWidth: .infinity, alignment: .leading).card(radius: 16)
                    Button(G("Neue Runde")) { reset() }.buttonStyle(PrimaryButtonStyle())
                } else {
                    let s = Self.all[order[q]]
                    Text(gEn ? "Statement \(q + 1) of \(order.count) · \(score) correct" : "Aussage \(q + 1) von \(order.count) · \(score) richtig").font(.app(size: 14)).foregroundStyle(Theme.muted)
                    Text(G(s.text)).font(.app(size: 21, design: .serif)).foregroundStyle(Theme.text)
                        .multilineTextAlignment(.center).frame(maxWidth: .infinity)
                        .padding(.vertical, 26).padding(.horizontal, 16).card(radius: 20)
                    if let a = answer {
                        let right = a == s.value
                        VStack(alignment: .leading, spacing: 6) {
                            Label(G(right ? "Richtig!" : "Leider falsch."), systemImage: right ? "checkmark.circle.fill" : "xmark.circle.fill")
                                .font(.app(size: 16, weight: .semibold)).foregroundStyle(right ? Theme.sage : Theme.rose)
                            Text(G(s.value ? "Das stimmt. " : "Das stimmt nicht. ") + G(s.why)).font(.app(size: 15)).foregroundStyle(Theme.text)
                        }
                        .padding(14).frame(maxWidth: .infinity, alignment: .leading).card(radius: 16)
                        ReadPassageButton(source: G(s.ref))
                        Button(G("Weiter")) {
                            q += 1; answer = nil
                            if q >= order.count && score >= 6 { game.win() }
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    } else {
                        HStack(spacing: 10) {
                            ForEach([true, false], id: \.self) { v in
                                Button { sel = v } label: {
                                    Label(G(v ? "Stimmt" : "Stimmt nicht"), systemImage: v ? "checkmark" : "xmark").frame(maxWidth: .infinity)
                                        .font(.app(size: 16, weight: .semibold)).foregroundStyle(Theme.text)
                                        .padding(.vertical, 14).card(radius: 16)
                                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(sel == v ? Theme.lav : .clear, lineWidth: 2))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        if let a = sel {
                            ConfirmButton { sel = nil; pick(a, s.value) }
                        }
                    }
                }
            }
            .padding(20)
            .tabBarSpace()
        }
        .background(AppBackground())
        .onAppear { if order.isEmpty { reset() } }
    }

    private func pick(_ a: Bool, _ v: Bool) { answer = a; if a == v { score += 1 } }
    private func reset() {
        sel = nil
        order = Array(Self.all.indices.shuffled().prefix(8)); q = 0; score = 0; answer = nil }
}
