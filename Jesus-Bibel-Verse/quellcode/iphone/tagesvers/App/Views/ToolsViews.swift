import SwiftUI
import UIKit
import AVFoundation
import AudioToolbox
import UserNotifications

// MARK: - Ruhige Klänge (werden live erzeugt, keine Dateien nötig)

final class AmbientSound {
    static let shared = AmbientSound()
    private var engine: AVAudioEngine?

    /// kind: 0 = Stille, 1 = Regen, 2 = Wind, 3 = Meer
    func start(kind: Int) {
        stop()
        guard kind > 0 else { return }
        let e = AVAudioEngine()
        let sr = e.outputNode.outputFormat(forBus: 0).sampleRate
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sr > 0 ? sr : 44100, channels: 1) else { return }
        var brown: Float = 0
        var pink: Float = 0
        var phase: Double = 0
        let rate = format.sampleRate
        let node = AVAudioSourceNode(format: format) { _, _, frameCount, audioBufferList -> OSStatus in
            let abl = UnsafeMutableAudioBufferListPointer(audioBufferList)
            for frame in 0..<Int(frameCount) {
                let white = Float.random(in: -1...1)
                brown = (brown + 0.02 * white) / 1.02
                pink = 0.97 * pink + 0.03 * white
                phase += 1.0 / rate
                var v: Float
                switch kind {
                case 1: v = pink * 2.2 + white * 0.05
                case 2: v = brown * 3.0 * Float(0.55 + 0.45 * sin(phase * 0.35))
                default: v = brown * 3.2 * Float(0.35 + 0.65 * max(0, sin(phase * 0.6)))
                }
                v *= 0.45
                for buffer in abl {
                    let p = UnsafeMutableBufferPointer<Float>(buffer)
                    if frame < p.count { p[frame] = v }
                }
            }
            return noErr
        }
        e.attach(node)
        e.connect(node, to: e.mainMixerNode, format: format)
        e.mainMixerNode.outputVolume = 0.8
        try? AVAudioSession.sharedInstance().setCategory(.playback, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        do { try e.start(); engine = e } catch { engine = nil }
    }

    func stop() {
        engine?.stop()
        engine = nil
    }

    func bell() { AudioServicesPlaySystemSound(1013) }
}

// MARK: - Stille Zeit

struct SilenceView: View {
    @ObservedObject private var game = GameStore.shared
    @AppStorage("lang") private var lang = "de"
    @AppStorage("silenceSound") private var sound = 1
    @State private var minutes = 5
    @State private var remaining = 0
    @State private var running = false
    @State private var breatheIn = false
    @State private var finished = false
    @Environment(\.accessibilityReduceMotion) private var reduce
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        let t = Loc(lang)
        let sounds = [t("Stille", "Silence"), t("Regen", "Rain"), t("Wind", "Wind"), t("Meer", "Sea")]
        ScrollView {
            VStack(spacing: 22) {
                VStack(spacing: 4) {
                    Text(t("Stille Zeit", "Quiet time")).font(.app(size: 28, weight: .bold)).foregroundStyle(Theme.text)
                    Text(t("Sei still und erkenne, dass ich Gott bin. – Psalm 46,11", "Be still, and know that I am God. – Psalm 46:10"))
                        .font(.app(size: 14, design: .serif)).foregroundStyle(Theme.muted).multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 8)

                ZStack {
                    Circle().fill(Theme.sage.opacity(0.10)).frame(width: 260, height: 260)
                    Circle().fill(Theme.sage.opacity(0.22))
                        .frame(width: 230, height: 230)
                        .scaleEffect(running && !reduce ? (breatheIn ? 1.0 : 0.62) : 0.8)
                        .animation(running && !reduce ? .easeInOut(duration: 5) : .default, value: breatheIn)
                    VStack(spacing: 6) {
                        Text(running ? timeString(remaining) : "\(minutes):00")
                            .font(.app(size: 44, weight: .semibold, design: .rounded)).foregroundStyle(Theme.text)
                            .monospacedDigit()
                        Text(running ? (breatheIn ? t("einatmen …", "breathe in …") : t("ausatmen …", "breathe out …")) : t("bereit", "ready"))
                            .font(.app(size: 14)).foregroundStyle(Theme.muted)
                    }
                }
                .frame(height: 270)

                if !running {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(t("Dauer", "Length")).font(.app(size: 13, weight: .semibold)).foregroundStyle(Theme.muted)
                        HStack(spacing: 8) {
                            ForEach([3, 5, 10, 15], id: \.self) { m in
                                option("\(m) Min.", m == minutes) { minutes = m }
                            }
                        }
                        Text(t("Klang", "Sound")).font(.app(size: 13, weight: .semibold)).foregroundStyle(Theme.muted)
                        HStack(spacing: 8) {
                            ForEach(0..<4, id: \.self) { i in
                                option(sounds[i], sound == i) { sound = i }
                            }
                        }
                    }
                    .padding(16)
                    .card(radius: 22)
                }

                Button {
                    running ? stop(done: false) : start()
                } label: {
                    Label(running ? t("Beenden", "Stop") : t("Starten", "Start"), systemImage: running ? "stop.fill" : "play.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryButtonStyle())

                if finished {
                    Label(t("Schön, dass du dir Zeit genommen hast. +15", "Lovely that you took the time. +15"), systemImage: "checkmark.seal.fill")
                        .font(.app(size: 14, weight: .semibold)).foregroundStyle(Theme.sage)
                }
            }
            .padding(.horizontal, 20)
            .tabBarSpace()
        }
        .background(AppBackground())
        .navigationBarTitleDisplayMode(.inline)
        .onReceive(timer) { _ in
            guard running else { return }
            if remaining > 0 {
                remaining -= 1
                if remaining % 5 == 0 { breatheIn.toggle() }
            } else {
                stop(done: true)
            }
        }
        .onDisappear { AmbientSound.shared.stop(); UIApplication.shared.isIdleTimerDisabled = false }
    }

    /// Vier gleich breite Knöpfe – die Reihe bleibt immer innerhalb der Seitenränder
    private func option(_ title: String, _ on: Bool, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.app(size: 13.5, weight: on ? .semibold : .medium))
                .lineLimit(1).minimumScaleFactor(0.6)
                .padding(.horizontal, 4)
                .frame(maxWidth: .infinity, minHeight: 42)
                .foregroundStyle(on ? Theme.onGold : Theme.text)
                .background(on ? Theme.gold : Theme.card2, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private func timeString(_ s: Int) -> String { String(format: "%d:%02d", s / 60, s % 60) }

    private func start() {
        remaining = minutes * 60
        finished = false
        running = true
        breatheIn = true
        UIApplication.shared.isIdleTimerDisabled = true
        AmbientSound.shared.start(kind: sound)
    }

    private func stop(done: Bool) {
        running = false
        AmbientSound.shared.stop()
        UIApplication.shared.isIdleTimerDisabled = false
        if done {
            AmbientSound.shared.bell()
            game.award(15, once: "still.\(DayKey.of(Date())).\(minutes)", counter: "still")
            WeeklyChallenge.checkReward(game)
            withAnimation { finished = true }
        }
    }
}

// MARK: - Gebetstagebuch

struct JournalEntry: Identifiable, Codable, Hashable {
    var id = UUID()
    var text: String
    var date: Date
    var answered: Bool
    var answeredDate: Date?
}

struct PrayerJournalView: View {
    @ObservedObject private var game = GameStore.shared
    @AppStorage("lang") private var lang = "de"
    @AppStorage("journal") private var raw = "[]"
    @State private var newText = ""
    @State private var showAnswered = false

    private var entries: [JournalEntry] {
        (try? JSONDecoder().decode([JournalEntry].self, from: Data(raw.utf8))) ?? []
    }

    var body: some View {
        let t = Loc(lang)
        let list = entries.filter { $0.answered == showAnswered }.sorted { $0.date > $1.date }
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(t("Gebetstagebuch", "Prayer journal")).font(.app(size: 28, weight: .bold)).foregroundStyle(Theme.text)
                Text(t("Schreib auf, wofür du betest – und hak ab, wenn Gott geantwortet hat.",
                       "Write down what you pray for – and tick it off when God has answered."))
                    .font(.app(size: 13)).foregroundStyle(Theme.muted)

                HStack(spacing: 8) {
                    TextField(t("Neues Anliegen …", "New request …"), text: $newText, axis: .vertical)
                        .lineLimit(1...4)
                        .padding(.horizontal, 14).padding(.vertical, 12)
                        .card(radius: 18)
                    Button { add() } label: { Image(systemName: "plus") }
                        .buttonStyle(RoundIconButtonStyle())
                        .disabled(newText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        .accessibilityLabel(t("Hinzufügen", "Add"))
                }

                Picker("", selection: $showAnswered) {
                    Text(t("Offen", "Open")).tag(false)
                    Text(t("Erhört", "Answered")).tag(true)
                }
                .pickerStyle(.segmented)

                if list.isEmpty {
                    Text(showAnswered ? t("Noch nichts abgehakt.", "Nothing ticked off yet.") : t("Noch keine Anliegen.", "No requests yet."))
                        .font(.app(size: 14)).foregroundStyle(Theme.muted).padding(.vertical, 12)
                }
                ForEach(list) { e in
                    HStack(alignment: .top, spacing: 12) {
                        Button { toggle(e) } label: {
                            Image(systemName: e.answered ? "checkmark.circle.fill" : "circle")
                                .font(.app(size: 24)).foregroundStyle(e.answered ? Theme.sage : Theme.muted)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(e.answered ? t("Wieder öffnen", "Reopen") : t("Als erhört markieren", "Mark answered"))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(e.text).font(.app(size: 15)).foregroundStyle(Theme.text)
                            Text(e.date.formatted(date: .abbreviated, time: .omitted) +
                                 (e.answeredDate.map { " → " + $0.formatted(date: .abbreviated, time: .omitted) } ?? ""))
                                .font(.app(size: 11.5)).foregroundStyle(Theme.muted)
                        }
                        Spacer()
                    }
                    .padding(14)
                    .card(radius: 18)
                    .contextMenu {
                        Button(role: .destructive) { delete(e) } label: { Label(t("Löschen", "Delete"), systemImage: "trash") }
                    }
                }
            }
            .padding(.horizontal, 20)
            .tabBarSpace()
        }
        .background(AppBackground())
        .navigationBarTitleDisplayMode(.inline)
    }

    private func save(_ list: [JournalEntry]) {
        if let d = try? JSONEncoder().encode(list) { raw = String(decoding: d, as: UTF8.self) }
    }

    private func add() {
        let txt = newText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !txt.isEmpty else { return }
        var list = entries
        list.append(JournalEntry(text: txt, date: Date(), answered: false, answeredDate: nil))
        withAnimation { save(list) }
        newText = ""
        game.award(5, once: "journal.\(DayKey.of(Date()))")
    }

    private func toggle(_ e: JournalEntry) {
        var list = entries
        guard let i = list.firstIndex(where: { $0.id == e.id }) else { return }
        list[i].answered.toggle()
        list[i].answeredDate = list[i].answered ? Date() : nil
        withAnimation { save(list) }
        if list[i].answered { game.award(10, once: "answered.\(e.id.uuidString)", counter: "answered") }
    }

    private func delete(_ e: JournalEntry) {
        withAnimation { save(entries.filter { $0.id != e.id }) }
    }
}

// MARK: - Leseplan

struct ReadingPlan: Identifiable, Hashable {
    let id: String
    let de: String
    let en: String
    let books: ClosedRange<Int>
    let days: Int
    func name(_ en: Bool) -> String { en ? self.en : de }

    static let all: [ReadingPlan] = [
        ReadingPlan(id: "year", de: "Die ganze Bibel in einem Jahr", en: "The whole Bible in a year", books: 1...66, days: 365),
        ReadingPlan(id: "nt90", de: "Neues Testament in 90 Tagen", en: "New Testament in 90 days", books: 40...66, days: 90),
        ReadingPlan(id: "gospels", de: "Die vier Evangelien in 30 Tagen", en: "The four Gospels in 30 days", books: 40...43, days: 30),
        ReadingPlan(id: "psalms", de: "Psalmen in 30 Tagen", en: "Psalms in 30 days", books: 19...19, days: 30)
    ]
}

struct ReadingPlanView: View {
    @EnvironmentObject var state: AppState
    @EnvironmentObject var bible: BibleStore
    @ObservedObject private var game = GameStore.shared
    @AppStorage("lang") private var lang = "de"
    @AppStorage("planID") private var planID = ""
    @AppStorage("planStart") private var planStart = 0.0
    @AppStorage("planDone") private var planDone = ""

    private var plan: ReadingPlan? { ReadingPlan.all.first { $0.id == planID } }
    private var doneDays: Set<Int> { Set(planDone.split(separator: ",").compactMap { Int($0) }) }
    private var dayIndex: Int {
        let start = Date(timeIntervalSince1970: planStart)
        let d = Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: start),
                                                to: Calendar.current.startOfDay(for: Date())).day ?? 0
        return max(0, d)
    }

    private func chapters(_ p: ReadingPlan) -> [(Int, Int)] {
        var out: [(Int, Int)] = []
        for b in p.books {
            let n = bible.chapterCount("de", book: b)
            for c in 1...max(1, n) { out.append((b, c)) }
        }
        return out
    }

    private func todays(_ p: ReadingPlan, day: Int) -> [(Int, Int)] {
        let all = chapters(p)
        guard !all.isEmpty else { return [] }
        let per = Int((Double(all.count) / Double(p.days)).rounded(.up))
        let from = min(all.count, day * per)
        let to = min(all.count, from + per)
        return Array(all[from..<to])
    }

    var body: some View {
        let t = Loc(lang), en = lang != "de"
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(t("Leseplan", "Reading plan")).font(.app(size: 28, weight: .bold)).foregroundStyle(Theme.text)
                if let p = plan {
                    let day = min(dayIndex, p.days - 1)
                    let list = todays(p, day: day)
                    VStack(alignment: .leading, spacing: 10) {
                        Eyebrow(text: p.name(en), color: Theme.lav)
                        Text(t("Tag \(day + 1) von \(p.days)", "Day \(day + 1) of \(p.days)"))
                            .font(.app(size: 22, weight: .bold)).foregroundStyle(Theme.text)
                        ProgressView(value: Double(doneDays.count), total: Double(p.days)).tint(Theme.lav)
                        Text(t("\(doneDays.count) Tage geschafft", "\(doneDays.count) days done"))
                            .font(.app(size: 12)).foregroundStyle(Theme.muted)
                    }
                    .padding(18)
                    .card(Theme.lavBg, stroke: Theme.lavLine, radius: 24)

                    Text(t("Heute lesen", "Read today")).font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.muted)
                    ForEach(Array(list.enumerated()), id: \.offset) { _, bc in
                        Button {
                            state.book = bc.0; state.chapter = bc.1; state.highlight = nil; state.tab = .bibel
                        } label: {
                            HStack {
                                Image(systemName: "book").foregroundStyle(Theme.lav)
                                Text("\(BookNames.name(bc.0, en: en)) \(bc.1)").font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.text)
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(Theme.muted)
                            }
                            .padding(.horizontal, 14).frame(minHeight: 54)
                            .card(radius: 16)
                        }
                        .buttonStyle(.plain)
                    }
                    Button {
                        var s = doneDays; s.insert(day)
                        planDone = s.sorted().map(String.init).joined(separator: ",")
                        game.award(25, once: "plan.\(p.id).\(day)", counter: "plan")
                    } label: {
                        Label(doneDays.contains(day) ? t("Heute geschafft", "Done today") : t("Heute gelesen – abhaken", "Read today – tick off"),
                              systemImage: doneDays.contains(day) ? "checkmark.seal.fill" : "checkmark")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(doneDays.contains(day))

                    Button(t("Anderen Plan wählen", "Choose another plan")) { planID = "" }
                        .font(.app(size: 13, weight: .semibold)).foregroundStyle(Theme.muted)
                        .frame(maxWidth: .infinity).padding(.top, 6)
                } else {
                    Text(t("Wähle einen Plan. Jeden Tag bekommst du ein paar Kapitel – und +25 Senfkörner.",
                           "Choose a plan. Every day you get a few chapters – and +25 seeds."))
                        .font(.app(size: 13)).foregroundStyle(Theme.muted)
                    ForEach(ReadingPlan.all) { p in
                        Button {
                            planID = p.id
                            planStart = Calendar.current.startOfDay(for: Date()).timeIntervalSince1970
                            planDone = ""
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "calendar").font(.app(size: 18)).foregroundStyle(Theme.lav)
                                    .frame(width: 40, height: 40).background(Theme.lav.opacity(0.15), in: RoundedRectangle(cornerRadius: 12))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(p.name(en)).font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.text)
                                        .multilineTextAlignment(.leading)
                                    Text(t("\(p.days) Tage", "\(p.days) days")).font(.app(size: 12)).foregroundStyle(Theme.muted)
                                }
                                Spacer()
                            }
                            .padding(12)
                            .card(radius: 18)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, 20)
            .tabBarSpace()
        }
        .background(AppBackground())
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { bible.load("de") }
    }
}

// MARK: - Wie oft neue Verse?

enum VerseFrequency: String, CaseIterable {
    case jederBlick, halbeStunde, stunde, dreimal, taeglich
    func title(_ en: Bool) -> String {
        switch self {
        case .jederBlick: return en ? "Every glance" : "Bei jedem Blick"
        case .halbeStunde: return en ? "Every 30 minutes" : "Alle 30 Minuten"
        case .stunde: return en ? "Every hour" : "Jede Stunde"
        case .dreimal: return en ? "Morning · Noon · Evening" : "Morgens · Mittags · Abends"
        case .taeglich: return en ? "Once a day" : "Einmal am Tag"
        }
    }
    func sub(_ en: Bool) -> String {
        switch self {
        case .jederBlick: return en ? "As often as iOS allows · about every 15 min" : "So oft iOS es erlaubt · etwa alle 15 Min."
        case .dreimal: return en ? "Three new verses a day" : "3 neue Verse am Tag"
        case .taeglich: return en ? "One verse for the whole day" : "Ein Vers für den ganzen Tag"
        default: return ""
        }
    }
    func widgetName(_ en: Bool) -> String {
        switch self {
        case .jederBlick: return en ? "Every 15 minutes" : "Alle 15 Minuten"
        case .halbeStunde: return en ? "Every 30 minutes" : "Alle 30 Minuten"
        case .stunde: return en ? "Every hour" : "Jede Stunde"
        case .dreimal: return en ? "Morning · Noon · Evening" : "Morgens · Mittags · Abends"
        case .taeglich: return en ? "Once a day" : "Einmal am Tag"
        }
    }
}

struct FrequencyView: View {
    @AppStorage("lang") private var lang = "de"
    @AppStorage("verseFreq") private var freqRaw = "taeglich"
    @AppStorage("freqNotify") private var notify = false
    @AppStorage("freqMorning") private var morning = 7 * 60
    @AppStorage("freqNoon") private var noon = 12 * 60 + 30
    @AppStorage("freqEvening") private var evening = 20 * 60

    var body: some View {
        let t = Loc(lang), en = lang != "de"
        let freq = VerseFrequency(rawValue: freqRaw) ?? .taeglich
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(t("Wie oft neue Verse?", "How often new verses?")).font(.app(size: 26, weight: .bold)).foregroundStyle(Theme.text)

                VStack(spacing: 0) {
                    ForEach(VerseFrequency.allCases, id: \.self) { f in
                        Button { freqRaw = f.rawValue; reschedule() } label: {
                            HStack(spacing: 12) {
                                Image(systemName: f == freq ? "largecircle.fill.circle" : "circle")
                                    .font(.app(size: 22)).foregroundStyle(f == freq ? Theme.gold : Theme.muted)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(f.title(en)).font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.text)
                                    if !f.sub(en).isEmpty { Text(f.sub(en)).font(.app(size: 12)).foregroundStyle(Theme.muted) }
                                }
                                Spacer()
                            }
                            .padding(.horizontal, 14).frame(minHeight: 58)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        if f != .taeglich { Divider().overlay(Theme.line) }
                    }
                }
                .card(radius: 22)

                if freq == .dreimal {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(t("Uhrzeiten", "Times")).font(.app(size: 13, weight: .semibold)).foregroundStyle(Theme.muted)
                        timeRow(t("Morgens", "Morning"), $morning)
                        timeRow(t("Mittags", "Noon"), $noon)
                        timeRow(t("Abends", "Evening"), $evening)
                    }
                    .padding(14).card(radius: 22)
                }

                Toggle(isOn: Binding(get: { notify }, set: { notify = $0; reschedule() })) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(t("Auch als Mitteilung", "Also as a notification")).font(.app(size: 15, weight: .semibold))
                        Text(t("Der neue Vers erscheint kurz als Nachricht", "The new verse pops up as a notification")).font(.app(size: 12)).foregroundStyle(Theme.muted)
                    }
                }
                .tint(Theme.sage)
                .padding(14).card(radius: 22)

                VStack(alignment: .leading, spacing: 6) {
                    Label(t("Fürs Widget", "For the widget"), systemImage: "square.grid.2x2").font(.app(size: 14, weight: .semibold)).foregroundStyle(Theme.text)
                    Text(t("Lange auf das Widget drücken → „Widget bearbeiten“ → „Neuer Vers“: \(freq.widgetName(false)). iOS lässt Widgets höchstens etwa alle 15 Minuten wechseln.",
                           "Long-press the widget → \"Edit Widget\" → \"New verse\": \(freq.widgetName(true)). iOS refreshes widgets at most about every 15 minutes."))
                        .font(.app(size: 12.5)).foregroundStyle(Theme.muted)
                }
                .padding(14).card(Theme.goldSoft, radius: 20)
            }
            .padding(.horizontal, 20)
            .tabBarSpace()
        }
        .background(AppBackground())
        .navigationBarTitleDisplayMode(.inline)
    }

    private func timeRow(_ label: String, _ value: Binding<Int>) -> some View {
        let date = Binding<Date>(
            get: { Calendar.current.date(bySettingHour: value.wrappedValue / 60, minute: value.wrappedValue % 60, second: 0, of: Date()) ?? Date() },
            set: { d in
                let c = Calendar.current.dateComponents([.hour, .minute], from: d)
                value.wrappedValue = (c.hour ?? 0) * 60 + (c.minute ?? 0)
                reschedule()
            })
        return DatePicker(label, selection: date, displayedComponents: .hourAndMinute)
            .font(.app(size: 15))
    }

    /// Plant Mitteilungen passend zur gewählten Häufigkeit (max. 60 im Voraus – iOS-Grenze).
    private func reschedule() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: (0..<64).map { "freq-\($0)" })
        guard notify else { return }
        let freq = VerseFrequency(rawValue: freqRaw) ?? .taeglich
        let en = lang != "de"
        let m = morning, n = noon, e = evening
        center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
            guard granted else { return }
            var dates: [Date] = []
            let now = Date()
            let cal = Calendar.current
            switch freq {
            case .jederBlick, .halbeStunde, .stunde:
                let step = freq == .stunde ? 60 : 30
                var d = now
                while dates.count < 48 {
                    d = d.addingTimeInterval(TimeInterval(step * 60))
                    let h = cal.component(.hour, from: d)
                    if h >= 7 && h < 22 { dates.append(d) }
                }
            case .dreimal, .taeglich:
                let times = freq == .dreimal ? [m, n, e] : [m]
                for day in 0..<20 {
                    guard let base = cal.date(byAdding: .day, value: day, to: cal.startOfDay(for: now)) else { continue }
                    for tm in times {
                        let d = base.addingTimeInterval(TimeInterval(tm * 60))
                        if d > now { dates.append(d) }
                    }
                }
            }
            for (i, d) in dates.prefix(60).enumerated() {
                let verse = VerseStore.verse(for: d, slotMinutes: 240)
                let content = UNMutableNotificationContent()
                content.title = en ? "Your verse" : "Dein Vers"
                content.body = "\(verse.kern(en)) – \(verse.reference(en))"
                let comps = cal.dateComponents([.year, .month, .day, .hour, .minute], from: d)
                let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
                center.add(UNNotificationRequest(identifier: "freq-\(i)", content: content, trigger: trigger))
            }
        }
    }
}
