import SwiftUI

/// Bestätigen durch langes Halten – ein Kreuz füllt sich mit Licht.
struct HoldToConfirm: View {
    let enabled: Bool
    let label: String
    let onDone: () -> Void
    @State private var pressing = false
    @State private var done = false
    @Environment(\.accessibilityReduceMotion) private var reduce

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle().fill(Theme.gold.opacity(pressing ? 0.35 : 0.12))
                    .frame(width: 120, height: 120)
                    .blur(radius: pressing ? 14 : 0)
                Circle().stroke(Theme.line, lineWidth: 6).frame(width: 92, height: 92)
                Circle()
                    .trim(from: 0, to: (pressing || done) ? 1 : 0)
                    .stroke(Theme.gold, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .frame(width: 92, height: 92)
                    .animation(pressing ? .linear(duration: 1.6) : .easeOut(duration: 0.25), value: pressing)
                Group {
                    if done { Image(systemName: "checkmark").font(.app(size: 30, weight: .semibold)) } else { CrossIcon(size: 42) }
                }
                    .foregroundStyle(enabled ? Theme.gold : Theme.muted)
                    .scaleEffect(pressing && !reduce ? 1.15 : 1)
                    .animation(.easeInOut(duration: 0.4), value: pressing)
            }
            .frame(width: 130, height: 130)
            .contentShape(Circle())
            .onLongPressGesture(minimumDuration: 1.6, maximumDistance: 50) {
                guard enabled, !done else { return }
                withAnimation(.spring) { done = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { onDone() }
            } onPressingChanged: { p in
                pressing = p && enabled && !done
            }
            .opacity(enabled ? 1 : 0.45)
            .accessibilityElement()
            .accessibilityLabel(label)
            .accessibilityAddTraits(.isButton)
            .accessibilityAction {
                guard enabled, !done else { return }
                done = true
                onDone()
            }
            Text(done ? Loc(UserDefaults.standard.string(forKey: "lang") ?? "de")("Amen – geschafft!", "Amen – done!") : label)
                .font(.app(size: 13, weight: .semibold))
                .foregroundStyle(enabled ? Theme.text : Theme.muted)
                .multilineTextAlignment(.center)
        }
        .sensoryFeedback(.impact(weight: .light), trigger: pressing)
        .sensoryFeedback(.success, trigger: done)
    }
}

/// Eine Aufgabe öffnen, machen und dann bestätigen.
struct TaskSheet: View {
    let task: GrowTask
    /// Heute schon erledigt: ansehen ja, noch einmal abhaken nein
    var done = false
    let onDone: () -> Void
    @EnvironmentObject var bible: BibleStore
    @Environment(\.dismiss) private var dismiss
    @AppStorage("lang") private var lang = "de"
    @AppStorage("translation") private var translation = "de"
    @AppStorage("fontSize") private var fontSize = 20.0
    @AppStorage("ownPrayers") private var ownRaw = "[]"
    @AppStorage("journal") private var journalRaw = "[]"
    @AppStorage("bibleFont") private var bibleFontRaw = "serif"

    @State private var elapsed = 0
    @State private var readPassage: BiblePassage? = nil
    @State private var reachedEnd = false
    @State private var text = ""
    @State private var stillLeft = 0
    @State private var stillRunning = false
    @State private var covered = false
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var en: Bool { lang != "de" }
    private var t: Loc { Loc(lang) }
    private var source: String { Tr.en(translation) ? "en" : "de" }
    private var bibleEn: Bool { source == "en" }

    // Inhalte
    private var verses: [String] {
        guard task.type == "read", task.parts.count == 2 else { return [] }
        return bible.chapter(source, book: task.parts[0], chapter: task.parts[1])
    }
    private var prayer: Prayer? {
        guard task.type == "pray" else { return nil }
        let cat = PrayerCategory(rawValue: String(task.kind.dropFirst(5))) ?? .grund
        let list = Prayers.of(cat)
        guard !list.isEmpty else { return nil }
        return list[weekdayIndex() % list.count]
    }
    private var words: Int {
        switch task.type {
        case "read": return verses.joined(separator: " ").split(separator: " ").count
        case "pray": return (prayer?.text(en) ?? "").split(separator: " ").count
        default: return 0
        }
    }
    /// Mindestzeit in Sekunden – je nach Textlänge (ca. 300 Wörter pro Minute).
    private var minSeconds: Int {
        switch task.type {
        case "read": return min(180, max(20, words / 5))
        case "pray": return min(60, max(10, words / 4))
        case "verse": return 25
        case "act": return 3
        default: return 0
        }
    }
    private var ready: Bool {
        switch task.type {
        case "read": return elapsed >= minSeconds && (reachedEnd || verses.isEmpty)
        case "pray", "verse", "act": return elapsed >= minSeconds
        case "write": return text.trimmingCharacters(in: .whitespacesAndNewlines).count >= 20
        case "journal": return text.trimmingCharacters(in: .whitespacesAndNewlines).count >= 5
        case "still": return stillRunning == false && stillLeft == 0 && elapsed > 0
        default: return true
        }
    }
    private var holdLabel: String {
        switch task.type {
        case "read": return ready ? t("Halten: Ich habe es gelesen", "Hold: I have read it")
                                  : t("Lies bis zum Ende · noch \(max(0, minSeconds - elapsed)) Sek.", "Read to the end · \(max(0, minSeconds - elapsed)) s left")
        case "pray": return ready ? t("Halten zum Amen", "Hold to say Amen") : t("Bete in Ruhe mit · \(max(0, minSeconds - elapsed)) Sek.", "Pray along · \(max(0, minSeconds - elapsed)) s")
        case "write": return ready ? t("Halten zum Speichern", "Hold to save") : t("Schreib mindestens einen Satz", "Write at least one sentence")
        case "journal": return ready ? t("Halten zum Eintragen", "Hold to add") : t("Schreib dein Anliegen", "Write your request")
        case "still": return ready ? t("Halten: Stille beendet", "Hold: silence complete") : t("Starte die Stille", "Start the silence")
        case "verse": return ready ? t("Halten: Ich kenne den Vers", "Hold: I know the verse") : t("Lies und präg ihn dir ein · \(max(0, minSeconds - elapsed)) Sek.", "Read and memorise · \(max(0, minSeconds - elapsed)) s")
        default: return ready ? t("Halten: Ich habe es getan", "Hold: I have done it") : ""
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    content
                    readOn
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 40)
            }
            .background(AppBackground())
            .sheet(item: $readPassage) { p in PassageSheet(passage: p) }
            .safeAreaInset(edge: .bottom) {
                Group {
                    if done { Label(t("Geschafft! Bis morgen kannst du es dir so oft ansehen, wie du willst.", "Done! You can look at it as often as you like until tomorrow."), systemImage: "checkmark.seal.fill").font(.app(size: 14, weight: .semibold)).foregroundStyle(Theme.sage).multilineTextAlignment(.center).padding(.horizontal, 22).padding(.vertical, 8) }
                    else { HoldToConfirm(enabled: ready, label: holdLabel) { finish() } }
                }
                .padding(.top, 10).padding(.bottom, 6)
                .frame(maxWidth: .infinity)
                .background(.ultraThinMaterial)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { Button(done ? t("Fertig", "Done") : t("Später", "Later")) { dismiss() } }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear {
            bible.load(source)
            if task.type == "still" { stillLeft = (task.parts.first ?? 3) * 60 }
        }
        .onReceive(timer) { _ in
            if task.type == "still" {
                if stillRunning {
                    if stillLeft > 0 { stillLeft -= 1 } else { stillRunning = false; AmbientSound.shared.stop(); AmbientSound.shared.bell() }
                    elapsed += 1
                }
            } else {
                elapsed += 1
            }
        }
        .onDisappear { AmbientSound.shared.stop() }
        .presentationDragIndicator(.visible)
    }

    /// Direkt weiterlesen: nächstes Kapitel bzw. die Bibelstelle der Aufgabe
    @ViewBuilder
    private var readOn: some View {
        if task.type == "read", task.parts.count == 2 {
            Button { readPassage = BiblePassage(book: task.parts[0], chapter: task.parts[1] + 1, verse: nil) } label: {
                Label(t("Direkt weiterlesen – nächstes Kapitel", "Keep reading – next chapter"), systemImage: "book.pages")
                    .font(.app(size: 15, weight: .semibold)).frame(maxWidth: .infinity)
            }
            .buttonStyle(SecondaryAmenStyle())
            .padding(.top, 4)
        } else if task.type != "read", BiblePassage.find(in: task.sub(en), en: en) != nil {
            ReadPassageButton(source: task.sub(en))
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(task.sub(en), systemImage: task.icon)
                .font(.app(size: 12.5, weight: .semibold)).foregroundStyle(Theme.gold)
            Text(task.title(en))
                .font(.app(size: 26, weight: .bold, design: .serif)).foregroundStyle(Theme.text)
            Text("+\(GrowTasks.xpPerTask) " + t("Senfkörner", "mustard seeds"))
                .font(.app(size: 12, weight: .semibold)).foregroundStyle(Theme.sage)
        }
        .padding(.top, 8)
    }

    @ViewBuilder
    private var content: some View {
        switch task.type {
        case "read":
            if verses.isEmpty {
                ProgressView().frame(maxWidth: .infinity).padding(.top, 40)
            } else {
                let design = (BibleFont(rawValue: bibleFontRaw) ?? .serif).design
                LazyVStack(alignment: .leading, spacing: 12) {
                    ForEach(Array(verses.enumerated()), id: \.offset) { i, v in
                        (Text(VerseMap.label(source, task.parts[0], task.parts[1], i + 1) + " ").font(.app(size: fontSize * 0.6, weight: .bold)).foregroundColor(Theme.gold)
                         + Text(v).font(.app(size: fontSize, design: design)).foregroundColor(Theme.text))
                            .lineSpacing(fontSize * 0.3)
                            .onAppear { if i == verses.count - 1 { reachedEnd = true } }
                    }
                }
                Text(bibleEn ? "King James Version" : "Luther 1912")
                    .font(.app(size: 11.5)).foregroundStyle(Theme.muted)
            }
        case "pray":
            if let p = prayer {
                VStack(alignment: .leading, spacing: 10) {
                    Eyebrow(text: p.title(en))
                    Text(p.text(en)).font(.app(size: 21, design: .serif)).lineSpacing(6).foregroundStyle(Theme.text)
                    // Quelle antippen → Bibelstelle direkt lesen
                    if BiblePassage.find(in: p.source(en), en: en) != nil { ReadPassageButton(source: p.source(en)) }
                    else { Text(p.source(en)).font(.app(size: 12)).foregroundStyle(Theme.muted) }
                }
                .padding(18).card(radius: 22)
                Button { Speaker.shared.speak(p.text(en), en: en) } label: {
                    Label(t("Vorlesen", "Read aloud"), systemImage: "speaker.wave.2")
                }
                .buttonStyle(.bordered).tint(Theme.gold)
            }
        case "write":
            Text(t("Sprich mit Gott, wie mit einem Freund. Dein Gebet wird unter „Beten → Meine Gebete“ gespeichert.",
                   "Talk to God as to a friend. Your prayer is saved under \"Pray → My prayers\"."))
                .font(.app(size: 14)).foregroundStyle(Theme.muted)
            TextEditor(text: $text)
                .font(.app(size: 18, design: .serif))
                .scrollContentBackground(.hidden)
                .frame(minHeight: 220)
                .padding(12).card(radius: 18)
        case "journal":
            Text(t("Was liegt dir auf dem Herzen? Du findest es später im Gebetstagebuch.",
                   "What is on your heart? You will find it later in your prayer journal."))
                .font(.app(size: 14)).foregroundStyle(Theme.muted)
            TextField(t("Mein Anliegen …", "My request …"), text: $text, axis: .vertical)
                .lineLimit(3...8)
                .font(.app(size: 17))
                .padding(14).card(radius: 18)
        case "still":
            VStack(spacing: 16) {
                ZStack {
                    Circle().fill(Theme.sage.opacity(0.12)).frame(width: 220, height: 220)
                    Circle().fill(Theme.sage.opacity(0.25))
                        .frame(width: 190, height: 190)
                        .scaleEffect(stillRunning ? (stillLeft % 10 < 5 ? 1.0 : 0.65) : 0.8)
                        .animation(.easeInOut(duration: 5), value: stillLeft % 10 < 5)
                    Text(String(format: "%d:%02d", stillLeft / 60, stillLeft % 60))
                        .font(.app(size: 40, weight: .semibold, design: .rounded)).monospacedDigit()
                        .foregroundStyle(Theme.text)
                }
                Text(t("Sei still und erkenne, dass ich Gott bin.", "Be still, and know that I am God."))
                    .font(.app(size: 15, design: .serif)).foregroundStyle(Theme.muted)
                if !stillRunning && stillLeft > 0 {
                    Button {
                        stillRunning = true
                        AmbientSound.shared.start(kind: UserDefaults.standard.integer(forKey: "silenceSound"))
                    } label: { Label(t("Stille starten", "Start silence"), systemImage: "play.fill") }
                        .buttonStyle(PrimaryButtonStyle()).frame(maxWidth: 240)
                }
            }
            .frame(maxWidth: .infinity)
        case "verse":
            let v = VerseStore.verse(for: Date())
            VStack(alignment: .leading, spacing: 10) {
                Text(v.text(bibleEn))
                    .font(.app(size: 24, design: .serif)).foregroundStyle(Theme.text)
                    .blur(radius: covered ? 9 : 0)
                    .animation(.easeInOut, value: covered)
                Text(v.reference(bibleEn)).font(.app(size: 13)).foregroundStyle(Theme.muted)
            }
            .padding(18).card(radius: 22)
            Button { covered.toggle() } label: {
                Label(covered ? t("Aufdecken", "Reveal") : t("Verdecken und aufsagen", "Cover and recite"),
                      systemImage: covered ? "eye" : "eye.slash")
            }
            .buttonStyle(.bordered).tint(Theme.gold)
            Text(t("Lies den Vers dreimal, verdecke ihn und sag ihn auswendig auf.", "Read it three times, cover it and say it by heart."))
                .font(.app(size: 13)).foregroundStyle(Theme.muted)
        default:
            VStack(alignment: .leading, spacing: 12) {
                Text(task.detail(en)).font(.app(size: 18, design: .serif)).foregroundStyle(Theme.text)
                Divider().overlay(Theme.line)
                Label(t("Mach es heute im Alltag – und bestätige es danach hier.", "Do it today in daily life – then confirm it here."),
                      systemImage: "info.circle")
                    .font(.app(size: 13)).foregroundStyle(Theme.muted)
            }
            .padding(18).card(radius: 22)
        }
    }

    private func finish() {
        let g = GameStore.shared
        let day = DayKey.of(Date())
        switch task.type {
        case "read":
            if task.parts.count == 2 {
                g.award(10, once: "read.\(day).\(task.parts[0]).\(task.parts[1])", counter: "read")
            }
        case "pray":
            g.award(5, once: "pray.\(day).task", counter: "pray")
        case "write":
            var list = (try? JSONDecoder().decode([OwnPrayer].self, from: Data(ownRaw.utf8))) ?? []
            let firstLine = text.split(separator: "\n").first.map(String.init) ?? t("Mein Gebet", "My prayer")
            list.append(OwnPrayer(title: String(firstLine.prefix(40)), text: text))
            if let d = try? JSONEncoder().encode(list) { ownRaw = String(decoding: d, as: UTF8.self) }
        case "journal":
            var list = (try? JSONDecoder().decode([JournalEntry].self, from: Data(journalRaw.utf8))) ?? []
            list.append(JournalEntry(text: text, date: Date(), answered: false, answeredDate: nil))
            if let d = try? JSONEncoder().encode(list) { journalRaw = String(decoding: d, as: UTF8.self) }
        case "still":
            g.award(15, once: "still.\(day).task", counter: "still")
        default:
            break
        }
        onDone()
        dismiss()
    }
}
