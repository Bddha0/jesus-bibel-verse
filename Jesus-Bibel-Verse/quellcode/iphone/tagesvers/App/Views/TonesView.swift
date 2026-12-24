import SwiftUI

/// Töne: großer Player mit bewegtem Bild, darunter alle Klänge als Kacheln
struct TonesView: View {
    @AppStorage("lang") private var lang = "de"
    @ObservedObject private var p = TonePlayer.shared
    @EnvironmentObject private var state: AppState
    @AppStorage("wecker.on") private var alarmOn = false
    @AppStorage("wecker.min") private var alarmMin = 420
    @State private var cat = "alle"
    @State private var showAlarm = false
    @State private var showMix = false
    @Environment(\.accessibilityReduceMotion) private var reduce

    private var t: Loc { Loc(lang) }
    private var en: Bool { lang != "de" }
    private var list: [Tone] {
        ToneStore.all.filter { cat == "alle" || (cat == "fav" ? p.favorites.contains($0.id) : $0.cat == cat) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Button { state.tab = .mehr } label: {
                        HStack(spacing: 4) { Image(systemName: "chevron.left"); Text(t("Mehr", "More")) }
                            .font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.gold).frame(minHeight: 36)
                    }
                    Text(t("Töne", "Sounds")).font(.app(size: 28, weight: .bold)).foregroundStyle(Theme.text)
                    Text(t("Zum Einschlafen, Beten und Ruhigwerden. Läuft endlos und offline.", "For falling asleep, praying and calming down. Plays endlessly, offline."))
                        .font(.app(size: 14)).foregroundStyle(Theme.muted)
                }
                .padding(.top, 12)
                if let now = ToneStore.find(p.current) { hero(now) }
                tools
                cats
                if list.isEmpty {
                    Text(t("Tippe beim Abspielen auf ♥, dann liegt dein Ton hier.", "Tap ♥ while playing and your sound will appear here.")).font(.app(size: 14)).foregroundStyle(Theme.muted)
                }
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], alignment: .leading, spacing: 18) {
                    ForEach(list) { tile($0) }
                }
            }
            .padding(.horizontal, 20)
            .tabBarSpace()
        }
        .scrollIndicators(.hidden)
        .background(AppBackground())
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showAlarm) { AlarmSheet().presentationDetents([.large]) }
        .sheet(isPresented: $showMix) { MixSheet().presentationDetents([.medium, .large]) }
        .onAppear {
            p.meter(true)
            if UserDefaults.standard.bool(forKey: "probe.tone") { p.play("feuer_regen"); if UserDefaults.standard.bool(forKey: "probe.big") { p.big = true } }
            // Ein einmaliger Wecker, der schon geklingelt hat, steht danach auf „Aus“
            let at = UserDefaults.standard.double(forKey: "wecker.at")
            if alarmOn, at > 0, at < Date().timeIntervalSince1970 { alarmOn = false }
        }
        .onDisappear { p.meter(false) }
    }

    private func hero(_ now: Tone) -> some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: !p.playing || reduce)) { ctx in
            let time = ctx.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 3600)
            ZStack(alignment: .bottom) {
                ToneStage(tone: now, playing: p.playing && !reduce && !p.big, time: time)
                if p.playing { ToneBars(level: p.level, time: time).frame(height: 70).opacity(0.34) }
            }
        }
        .frame(height: 340)
        .overlay(alignment: .bottom) { controls(now) }
        .overlay(alignment: .topTrailing) {
            let on = p.favorites.contains(now.id)
            Button { if on { p.favorites.removeAll { $0 == now.id } } else { p.favorites.append(now.id) } } label: {
                Image(systemName: on ? "heart.fill" : "heart").font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(on ? Color(red: 1, green: 0.48, blue: 0.54) : Color.white.opacity(0.85))
                    .frame(width: 44, height: 44).background(Color.black.opacity(0.35), in: Circle())
            }
            .accessibilityLabel(t("Favorit", "Favorite"))
            .padding(12)
        }
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .contentShape(Rectangle())
        .onTapGesture { p.big = true }
    }

    private func controls(_ now: Tone) -> some View {
        VStack(spacing: 14) {
            VStack(spacing: 3) {
                Text(now.name(en)).font(.app(size: 21, weight: .bold)).foregroundStyle(Color.white).multilineTextAlignment(.center)
                Text(now.sub(en) + (ToneStore.find(p.mix).map { " · + " + $0.name(en) } ?? "")).font(.app(size: 13)).foregroundStyle(Color.white.opacity(0.8)).multilineTextAlignment(.center)
            }
            HStack(spacing: 26) {
                Button { p.step(-1, in: list) } label: { Image(systemName: "backward.end.fill").font(.system(size: 20)).frame(width: 44, height: 44) }
                    .accessibilityLabel(t("Zurück", "Previous"))
                Button { p.toggle() } label: {
                    Image(systemName: p.playing ? "pause.fill" : "play.fill").font(.system(size: 26, weight: .bold)).foregroundStyle(Theme.onGold)
                        .frame(width: 66, height: 66).background(Theme.gold, in: Circle())
                }
                .accessibilityLabel(p.playing ? t("Pause", "Pause") : t("Abspielen", "Play"))
                Button { p.step(1, in: list) } label: { Image(systemName: "forward.end.fill").font(.system(size: 20)).frame(width: 44, height: 44) }
                    .accessibilityLabel(t("Weiter", "Next"))
            }
            .foregroundStyle(Color.white)
        }
        .padding(18).frame(maxWidth: .infinity)
        .background(LinearGradient(colors: [Color.black.opacity(0), Color.black.opacity(0.72)], startPoint: .top, endPoint: .bottom))
    }

    private var tools: some View {
        VStack(spacing: 14) {
            HStack(spacing: 12) {
                Image(systemName: "speaker.fill").foregroundStyle(Theme.muted)
                Slider(value: $p.volume, in: 0...1).tint(Theme.gold).accessibilityLabel(t("Lautstärke", "Volume"))
                Image(systemName: "speaker.wave.3.fill").foregroundStyle(Theme.muted)
            }
            HStack(spacing: 8) {
                Menu { SleepMenu() } label: {
                    if let u = p.until { HStack(spacing: 6) { Image(systemName: "moon.zzz.fill"); Text(u, style: .timer).monospacedDigit().lineLimit(1) }.modifier(ToolChip(on: true)) }
                    else { HStack(spacing: 6) { Image(systemName: "moon.zzz"); Text(t("Timer", "Timer")).lineLimit(1) }.modifier(ToolChip(on: false)) }
                }
                Button { showMix = true } label: { HStack(spacing: 6) { Image(systemName: "slider.vertical.3"); Text(t("Mischen", "Mix")).lineLimit(1) }.modifier(ToolChip(on: !p.mix.isEmpty)) }
                Button { showAlarm = true } label: { HStack(spacing: 6) { Image(systemName: "alarm"); Text(alarmOn ? String(format: "%02d:%02d", alarmMin / 60, alarmMin % 60) : t("Wecker", "Alarm")).lineLimit(1) }.modifier(ToolChip(on: alarmOn)) }
            }
        }
        .padding(16).card(radius: 22)
    }

    private var cats: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip("alle", t("Alle", "All")); chip("fav", t("♥ Favoriten", "♥ Favorites"))
                ForEach(ToneStore.cats) { chip($0.id, $0.name(en)) }
            }
        }
    }
    private func chip(_ id: String, _ name: String) -> some View {
        Button { cat = id } label: {
            Text(name).font(.app(size: 14, weight: .semibold)).foregroundStyle(cat == id ? Theme.onGold : Theme.text)
                .padding(.horizontal, 15).frame(height: 38).background(cat == id ? Theme.gold : Theme.card, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private func tile(_ s: Tone) -> some View {
        let on = p.playing && p.current == s.id
        return Button { if on { p.stop() } else { p.play(s.id) } } label: {
            VStack(alignment: .leading, spacing: 3) {
                ToneThumb(tone: s).aspectRatio(1, contentMode: .fit)
                    .overlay(alignment: .bottomTrailing) {
                        Image(systemName: on ? "pause.fill" : "play.fill").font(.system(size: 15, weight: .bold)).foregroundStyle(on ? Theme.onGold : Color.white)
                            .frame(width: 40, height: 40).background(on ? Theme.gold : Color.black.opacity(0.45), in: Circle()).padding(10)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(on ? Theme.gold : Theme.line, lineWidth: on ? 2 : 1))
                    .padding(.bottom, 5)
                Text(s.name(en)).font(.app(size: 14.5, weight: .semibold)).foregroundStyle(on ? Theme.gold : Theme.text).multilineTextAlignment(.leading)
                Text(s.sub(en)).font(.app(size: 12)).foregroundStyle(Theme.muted).multilineTextAlignment(.leading)
            }
        }
        .buttonStyle(.plain)
    }
}

private struct ToolChip: ViewModifier {
    let on: Bool
    func body(content: Content) -> some View {
        content.font(.app(size: 13.5, weight: .semibold)).minimumScaleFactor(0.75)
            .foregroundStyle(on ? Theme.gold : Theme.text)
            .padding(.horizontal, 8).frame(maxWidth: .infinity).frame(height: 42)
            .background(on ? Theme.gold.opacity(0.16) : Theme.card2, in: Capsule())
    }
}

/// Balken, die mit dem Ton mitgehen
private struct ToneBars: View {
    let level: Double
    let time: Double
    var body: some View {
        Canvas { c, s in
            let n = 38, g = s.width / CGFloat(n); var q = Path()
            for i in 0..<n {
                let k = abs(Double(i) - Double(n - 1) / 2) / (Double(n) / 2), a = sin(time * (2.2 + Double(i % 5) * 0.7) + Double(i) * 1.3), v = level * (1 - k * 0.6) * (0.6 + 0.4 * a), bar = max(2, CGFloat(v) * s.height)
                q.addRect(CGRect(x: CGFloat(i) * g + g * 0.22, y: s.height - bar, width: g * 0.56, height: bar))
            }
            c.fill(q, with: .color(Color.white))
        }
        .accessibilityHidden(true)
    }
}

/// Großer Player über den ganzen Bildschirm. Nach unten wischen oder Pfeil: wieder klein
struct TonePlayerFull: View {
    @AppStorage("lang") private var lang = "de"
    @AppStorage("wecker.on") private var alarmOn = false
    @AppStorage("wecker.min") private var alarmMin = 420
    @ObservedObject private var p = TonePlayer.shared
    @State private var showAlarm = false
    @State private var showMix = false
    @State private var night = false
    /// Nur das Video: einmal tippen blendet alles aus, noch einmal tippen holt es zurück, nach 10 Sekunden von selbst
    @State private var clean = false
    @State private var ping = 0
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduce

    var body: some View {
        let t = Loc(lang), en = lang != "de"
        ZStack(alignment: .bottom) {
            Color.black.ignoresSafeArea()
            if let now = ToneStore.find(p.current) {
                TimelineView(.animation(minimumInterval: 1.0 / 30, paused: !p.playing || reduce)) { ctx in
                    let time = ctx.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 3600)
                    ZStack(alignment: .bottom) {
                        ToneStage(tone: now, playing: p.playing && !reduce && !night, time: time, full: true, clean: clean)
                        if p.playing && !clean { ToneBars(level: p.level, time: time).frame(height: 130).opacity(0.2) }
                    }
                }
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture { withAnimation(.easeInOut(duration: 0.45)) { clean.toggle() }; ping += 1 }
                LinearGradient(colors: [Color.black.opacity(0), Color.black.opacity(0.82)], startPoint: .center, endPoint: .bottom).ignoresSafeArea().allowsHitTesting(false).opacity(clean ? 0 : 1)
                VStack(spacing: 0) {
                    HStack {
                        round("chevron.down", t("Verkleinern", "Minimize")) { dismiss() }
                        Spacer()
                        round("moon.zzz.fill", t("Nachtmodus", "Night mode")) { night = true }
                        let on = p.favorites.contains(now.id)
                        round(on ? "heart.fill" : "heart", t("Favorit", "Favorite")) { if on { p.favorites.removeAll { $0 == now.id } } else { p.favorites.append(now.id) } }
                    }
                    Spacer()
                    VStack(spacing: 6) {
                        Text(now.name(en)).font(.app(size: 28, weight: .bold)).multilineTextAlignment(.center)
                        Text(now.sub(en) + (ToneStore.find(p.mix).map { " · + " + $0.name(en) } ?? "")).font(.app(size: 15)).opacity(0.82).multilineTextAlignment(.center)
                    }
                    HStack(spacing: 34) {
                        Button { p.step(-1, in: []) } label: { Image(systemName: "backward.end.fill").font(.system(size: 25)).frame(width: 52, height: 52) }.accessibilityLabel(t("Zurück", "Previous"))
                        Button { p.toggle() } label: {
                            Image(systemName: p.playing ? "pause.fill" : "play.fill").font(.system(size: 32, weight: .bold)).foregroundStyle(Theme.onGold).frame(width: 82, height: 82).background(Theme.gold, in: Circle())
                        }
                        .accessibilityLabel(p.playing ? "Pause" : t("Abspielen", "Play"))
                        Button { p.step(1, in: []) } label: { Image(systemName: "forward.end.fill").font(.system(size: 25)).frame(width: 52, height: 52) }.accessibilityLabel(t("Weiter", "Next"))
                    }
                    .padding(.vertical, 24)
                    HStack(spacing: 12) {
                        Image(systemName: "speaker.fill")
                        Slider(value: $p.volume, in: 0...1).tint(Theme.gold).accessibilityLabel(t("Lautstärke", "Volume"))
                        Image(systemName: "speaker.wave.3.fill")
                    }
                    .opacity(0.9)
                    HStack(spacing: 8) {
                        Menu { SleepMenu() } label: {
                            if let u = p.until { HStack(spacing: 6) { Image(systemName: "moon.zzz.fill"); Text(u, style: .timer).monospacedDigit().lineLimit(1) }.modifier(GlassChip()) }
                            else { HStack(spacing: 6) { Image(systemName: "moon.zzz"); Text("Timer").lineLimit(1) }.modifier(GlassChip()) }
                        }
                        Button { showMix = true } label: { HStack(spacing: 6) { Image(systemName: "slider.vertical.3"); Text(t("Mischen", "Mix")).lineLimit(1) }.modifier(GlassChip()) }
                        Button { showAlarm = true } label: { HStack(spacing: 6) { Image(systemName: "alarm"); Text(alarmOn ? String(format: "%02d:%02d", alarmMin / 60, alarmMin % 60) : t("Wecker", "Alarm")).lineLimit(1) }.modifier(GlassChip()) }
                    }
                    .padding(.top, 20)
                }
                .foregroundStyle(Color.white)
                .padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 22)
                .opacity(clean ? 0 : 1).allowsHitTesting(!clean)
            }
        }
        .contentShape(Rectangle())
        .simultaneousGesture(DragGesture(minimumDistance: 40).onEnded { v in if v.translation.height > 120 && abs(v.translation.width) < 80 { dismiss() } })
        .statusBarHidden(clean).persistentSystemOverlays(clean ? .hidden : .automatic)
        .onChange(of: p.volume) { _, _ in ping += 1 }
        .onChange(of: p.playing) { _, _ in ping += 1 }
        .onChange(of: p.current) { _, _ in ping += 1 }
        .onChange(of: showMix || showAlarm || night) { _, _ in ping += 1 }
        .task(id: ping) {
            try? await Task.sleep(for: .seconds(10))
            guard !Task.isCancelled, p.playing, !showMix, !showAlarm, !night, !UIAccessibility.isVoiceOverRunning else { return }
            withAnimation(.easeInOut(duration: 0.6)) { clean = true }
        }
        .overlay { if night { NightClock { night = false } } }
        .onAppear { Turn.set(.allButUpsideDown); if UserDefaults.standard.bool(forKey: "probe.night") { night = true } }
        .onDisappear { Turn.set(.portrait, force: true) }
        .sheet(isPresented: $showAlarm) { AlarmSheet().presentationDetents([.large]) }
        .sheet(isPresented: $showMix) { MixSheet().presentationDetents([.medium, .large]) }
        .onAppear { p.meter(true) }
        .onDisappear { p.meter(false) }
    }
    private func round(_ icon: String, _ label: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) { Image(systemName: icon).font(.system(size: 19, weight: .semibold)).frame(width: 48, height: 48).background(Color.black.opacity(0.38), in: Circle()) }.accessibilityLabel(label)
    }
}

private struct GlassChip: ViewModifier {
    func body(content: Content) -> some View {
        content.font(.app(size: 14, weight: .semibold)).minimumScaleFactor(0.75).foregroundStyle(Color.white).padding(.horizontal, 8).frame(maxWidth: .infinity).frame(height: 46).background(Color.white.opacity(0.15), in: Capsule())
    }
}

/// Auswahl für den Schlaf-Timer
struct SleepMenu: View {
    @AppStorage("lang") private var lang = "de"
    @ObservedObject private var p = TonePlayer.shared
    var body: some View {
        let t = Loc(lang)
        ForEach([15, 30, 45, 60, 90, 120, 240], id: \.self) { m in
            Button(m < 60 ? "\(m) min" : m == 90 ? t("1,5 Std.", "1.5 h") : t("\(m / 60) Std.", "\(m / 60) h")) { p.sleep(m) }
        }
        if p.until != nil { Button(t("Ausschalten", "Turn off")) { p.sleep(0) } }
    }
}

/// Kleiner Player über der Leiste, während man woanders in der App ist
struct MiniTonePlayer: View {
    @AppStorage("lang") private var lang = "de"
    @ObservedObject private var p = TonePlayer.shared
    let open: () -> Void
    var body: some View {
        if let s = ToneStore.find(p.current) {
            HStack(spacing: 11) {
                Button(action: open) {
                    HStack(spacing: 11) {
                        ToneThumb(tone: s).frame(width: 42, height: 42).clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                        VStack(alignment: .leading, spacing: 1) {
                            Text(s.name(lang != "de")).font(.app(size: 14, weight: .semibold)).foregroundStyle(Theme.text).lineLimit(1)
                            if !p.playing { Text(lang == "de" ? "Pausiert" : "Paused").font(.app(size: 11.5)).foregroundStyle(Theme.muted) }
                            else if let u = p.until { Text(u, style: .timer).font(.app(size: 11.5)).foregroundStyle(Theme.muted) }
                            else { Text(lang == "de" ? "Endlosschleife" : "Endless loop").font(.app(size: 11.5)).foregroundStyle(Theme.muted) }
                        }
                        Spacer(minLength: 0)
                    }
                }
                .buttonStyle(.plain)
                Button { p.toggle() } label: { Image(systemName: p.playing ? "pause.fill" : "play.fill").font(.system(size: 16, weight: .bold)).foregroundStyle(Theme.onGold).frame(width: 42, height: 42).background(Theme.gold, in: Circle()) }
                    .accessibilityLabel(p.playing ? "Pause" : (lang == "de" ? "Abspielen" : "Play"))
                Button { withAnimation { p.close() } } label: { Image(systemName: "xmark").font(.system(size: 14, weight: .bold)).foregroundStyle(Theme.muted).frame(width: 34, height: 42) }
                    .accessibilityLabel(lang == "de" ? "Schließen" : "Close")
            }
            .padding(7).background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.white.opacity(0.08)))
        }
    }
}

private struct MixSheet: View {
    @AppStorage("lang") private var lang = "de"
    @ObservedObject private var p = TonePlayer.shared
    var body: some View {
        let t = Loc(lang)
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(t("Dazu mischen", "Mix in")).font(.app(size: 24, weight: .bold)).foregroundStyle(Theme.text)
                Text(t("Lege einen zweiten Ton darunter, zum Beispiel Regen zum Kaminfeuer.", "Add a second sound, for example rain to the fireplace.")).font(.app(size: 14)).foregroundStyle(Theme.muted)
                HStack(spacing: 12) { Image(systemName: "speaker.fill"); Slider(value: $p.mixVolume, in: 0...1).tint(Theme.gold); Image(systemName: "speaker.wave.3.fill") }.foregroundStyle(Theme.muted)
                row("", t("Nichts", "Nothing"))
                ForEach(ToneStore.all.filter { $0.id != p.current }) { row($0.id, $0.name(lang != "de")) }
            }
            .padding(22)
        }
        .background(AppBackground())
    }
    private func row(_ id: String, _ name: String) -> some View {
        Button { p.setMix(id) } label: {
            HStack { Text(name).font(.app(size: 15, weight: .medium)).foregroundStyle(Theme.text); Spacer(); if p.mix == id { Image(systemName: "checkmark").foregroundStyle(Theme.gold) } }
                .padding(.horizontal, 16).frame(minHeight: 48).background(Theme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

private struct AlarmSheet: View {
    @AppStorage("lang") private var lang = "de"
    @AppStorage("wecker.on") private var on = false
    @AppStorage("wecker.min") private var minutes = 420
    @AppStorage("wecker.days") private var dayText = ""
    @State private var failed = false
    @State private var saved = false
    @Environment(\.dismiss) private var dismiss
    private var days: [Int] { dayText.split(separator: ",").compactMap { Int($0) } }
    private var time: Binding<Date> {
        Binding { Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: Date()) ?? Date() } set: { d in
            let c = Calendar.current.dateComponents([.hour, .minute], from: d); minutes = (c.hour ?? 7) * 60 + (c.minute ?? 0)
        }
    }
    var body: some View {
        let t = Loc(lang)
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Text(t("Wecker", "Alarm")).font(.app(size: 24, weight: .bold)).foregroundStyle(Theme.text)
                    Spacer()
                    Toggle("", isOn: $on).labelsHidden().tint(Theme.gold).accessibilityLabel(t("Wecker", "Alarm"))
                }
                DatePicker("", selection: time, displayedComponents: .hourAndMinute).datePickerStyle(.wheel).labelsHidden().frame(maxWidth: .infinity)
                Text(t("Wiederholen", "Repeat")).font(.app(size: 14, weight: .semibold)).foregroundStyle(Theme.muted)
                HStack(spacing: 6) {
                    ForEach(0..<7, id: \.self) { i in
                        let sel = days.contains(i)
                        Button { dayText = (sel ? days.filter { $0 != i } : (days + [i]).sorted()).map(String.init).joined(separator: ",") } label: {
                            Text((lang == "de" ? ["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"] : ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"])[i]).font(.app(size: 14, weight: .semibold))
                                .foregroundStyle(sel ? Theme.onGold : Theme.text).frame(maxWidth: .infinity).frame(height: 44)
                                .background(sel ? Theme.gold : Theme.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                Text(WakeAlarm.native
                     ? t("Klingelt über das iPhone selbst, auch wenn die App geschlossen oder das iPhone lautlos ist.", "Rings through the iPhone itself, even when the app is closed or the iPhone is silenced.")
                     : t("Klingelt als Mitteilung, sechs Minuten lang jede Minute. Auf lautlos gestellt bleibt das iPhone still, stelle für Wichtiges zusätzlich die Uhr-App.", "Rings as a notification, once a minute for six minutes. A silenced iPhone stays quiet, so also set the Clock app for anything important."))
                    .font(.app(size: 13)).foregroundStyle(Theme.muted)
                if failed { Text(t("Bitte erlaube Wecker bzw. Mitteilungen in den iPhone-Einstellungen unter „Jesus“.", "Please allow alarms or notifications in the iPhone settings under “Jesus”.")).font(.app(size: 13, weight: .semibold)).foregroundStyle(Theme.rose) }
                Button(t("Fertig", "Done")) { apply { ok in if ok { saved = true; dismiss() } } }.buttonStyle(PrimaryButtonStyle())
            }
            .padding(22)
        }
        .background(AppBackground())
        .onChange(of: on) { _, _ in apply { _ in } }
        .onDisappear { if !saved && on { apply { _ in } } }
    }
    private func apply(_ done: @escaping (Bool) -> Void) {
        WakeAlarm.set(on: on, hour: minutes / 60, minute: minutes % 60, days: days, en: lang != "de") { ok in failed = !ok; if !ok { on = false }; done(ok) }
        var next = Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: Date()) ?? Date()
        if next <= Date() { next = Calendar.current.date(byAdding: .day, value: 1, to: next) ?? next }
        UserDefaults.standard.set(on && days.isEmpty ? next.timeIntervalSince1970 : 0, forKey: "wecker.at")
    }
}
