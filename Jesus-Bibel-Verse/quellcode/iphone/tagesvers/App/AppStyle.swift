import SwiftUI

// MARK: - Schrift für die ganze App (Art, Größe, fett, kursiv) und Glas-Optik

enum AppFont: String, CaseIterable, Identifiable {
    case system, newYork, avenir, georgia, palatino, optima, baskerville, futura, gill, noteworthy, snell, didot, hoefler, cochin, charter, iowan, bodoni, copperplate, typewriter, bradley, savoye, zapfino, marker, chalk, athelas, marion, seravek, trebuchet, verdana, rounded, rockwell, clarendon, academy, papyrus, party, kefa
    var id: String { rawValue }

    var name: String {
        switch self {
        case .system: return "Standard (SF)"
        case .newYork: return "New York"
        case .avenir: return "Avenir Next"
        case .georgia: return "Georgia"
        case .palatino: return "Palatino"
        case .optima: return "Optima"
        case .baskerville: return "Baskerville"
        case .futura: return "Futura"
        case .gill: return "Gill Sans"
        case .noteworthy: return "Noteworthy (Handschrift)"
        case .snell: return "Snell Roundhand (Schreibschrift)"
        case .didot: return "Didot"
        case .hoefler: return "Hoefler Text"
        case .cochin: return "Cochin"
        case .charter: return "Charter"
        case .iowan: return "Iowan Old Style"
        case .bodoni: return "Bodoni 72"
        case .copperplate: return "Copperplate (Inschrift)"
        case .typewriter: return "American Typewriter"
        case .bradley: return "Bradley Hand (Handschrift)"
        case .savoye: return "Savoye (Schreibschrift)"
        case .zapfino: return "Zapfino (Kalligrafie)"
        case .marker: return "Marker Felt"
        case .chalk: return "Chalkboard (Tafel)"
        case .athelas: return "Athelas"
        case .marion: return "Marion"
        case .seravek: return "Seravek"
        case .trebuchet: return "Trebuchet MS"
        case .verdana: return "Verdana"
        case .rounded: return "Arial Rounded"
        case .rockwell: return "Rockwell"
        case .clarendon: return "Superclarendon"
        case .academy: return "Academy Engraved (Inschrift)"
        case .papyrus: return "Papyrus (Pergament)"
        case .party: return "Party LET (Schreibschrift)"
        case .kefa: return "Kefa"
        }
    }

    /// Schriftfamilie bei iOS (nil = Systemschrift)
    var family: String? {
        switch self {
        case .system, .newYork: return nil
        case .avenir: return "Avenir Next"
        case .georgia: return "Georgia"
        case .palatino: return "Palatino"
        case .optima: return "Optima"
        case .baskerville: return "Baskerville"
        case .futura: return "Futura"
        case .gill: return "Gill Sans"
        case .noteworthy: return "Noteworthy"
        case .snell: return "Snell Roundhand"
        case .didot: return "Didot"
        case .hoefler: return "Hoefler Text"
        case .cochin: return "Cochin"
        case .charter: return "Charter"
        case .iowan: return "Iowan Old Style"
        case .bodoni: return "Bodoni 72"
        case .copperplate: return "Copperplate"
        case .typewriter: return "American Typewriter"
        case .bradley: return "Bradley Hand"
        case .savoye: return "Savoye LET"
        case .zapfino: return "Zapfino"
        case .marker: return "Marker Felt"
        case .chalk: return "Chalkboard SE"
        case .athelas: return "Athelas"
        case .marion: return "Marion"
        case .seravek: return "Seravek"
        case .trebuchet: return "Trebuchet MS"
        case .verdana: return "Verdana"
        case .rounded: return "Arial Rounded MT Bold"
        case .rockwell: return "Rockwell"
        case .clarendon: return "Superclarendon"
        case .academy: return "Academy Engraved LET"
        case .papyrus: return "Papyrus"
        case .party: return "Party LET"
        case .kefa: return "Kefa"
        }
    }

    /// Schreibschriften wirken kleiner – etwas größer darstellen
    var boost: CGFloat {
        switch self {
        case .snell, .savoye, .party: return 1.2
        case .zapfino: return 0.85
        case .noteworthy, .bradley: return 1.05
        default: return 1
        }
    }

    static var current: AppFont { AppFont(rawValue: UserDefaults.standard.string(forKey: "ui.font") ?? "system") ?? .system }
}

enum AppStyle {
    /// -4 … +4 Stufen, je 6 %
    static var sizeStep: Int { UserDefaults.standard.integer(forKey: "ui.size") }
    static var scale: CGFloat { 1 + CGFloat(sizeStep) * 0.06 }
    static var bold: Bool { UserDefaults.standard.bool(forKey: "ui.bold") }
    static var italic: Bool { UserDefaults.standard.bool(forKey: "ui.italic") }
    static var glass: Bool { UserDefaults.standard.object(forKey: "ui.glass") as? Bool ?? true }
}

extension Font {
    /// Ersetzt .system(size:) in der ganzen App – richtet sich nach den Darstellungs-Einstellungen.
    static func app(size: CGFloat, weight: Font.Weight = .regular, design: Font.Design = .default) -> Font {
        let f = AppFont.current
        let s = size * AppStyle.scale * f.boost
        var w = weight
        if AppStyle.bold {
            switch weight {
            case .regular, .light, .thin, .ultraLight: w = .semibold
            case .medium: w = .bold
            default: w = .heavy
            }
        }
        var font: Font
        if let fam = f.family {
            font = .custom(fam, size: s).weight(w)
        } else {
            font = .system(size: s, weight: w, design: f == .newYork ? .serif : design)
        }
        if AppStyle.italic { font = font.italic() }
        return font
    }
}

/// Hintergrund der App – bei Glas-Optik mit weichen Farbflächen, damit das Glas wirkt.
struct AppBackground: View {
    @AppStorage("ui.glass") private var glass = true
    var body: some View {
        ZStack {
            Theme.bg
            if glass {
                glow(Theme.gold.opacity(0.22), 530).offset(x: -140, y: -300)
                glow(Theme.lav.opacity(0.20), 490).offset(x: 150, y: 80)
                glow(Theme.sage.opacity(0.16), 470).offset(x: -100, y: 380)
            }
        }
        .ignoresSafeArea()
    }

    /// Weicher Farbfleck als Verlauf – ohne Weichzeichner, der bei jedem Bild Rechenzeit kostet
    private func glow(_ c: Color, _ size: CGFloat) -> some View {
        Circle().fill(RadialGradient(colors: [c, c.opacity(0.6), c.opacity(0.18), c.opacity(0)], center: .center, startRadius: 0, endRadius: size / 2))
            .frame(width: size, height: size)
    }
}

// MARK: - Einstellungen „Darstellung“

/// Merkt sich, dass nach einer Änderung die Seite „Darstellung“ wieder geöffnet werden soll
/// (die App baut sich bei Schrift-/Farbwechsel neu auf).
enum AppearanceReopen {
    static func mark() { UserDefaults.standard.set(true, forKey: "ui.reopenAppearance") }
    static func take() -> Bool {
        let v = UserDefaults.standard.bool(forKey: "ui.reopenAppearance")
        if v { UserDefaults.standard.set(false, forKey: "ui.reopenAppearance") }
        return v
    }
}

struct AppearanceView: View {
    @AppStorage("lang") private var lang = "de"
    @AppStorage("ui.font") private var font = "system"
    @AppStorage("ui.size") private var size = 0
    @AppStorage("ui.bold") private var bold = false
    @AppStorage("ui.italic") private var italic = false
    @AppStorage("ui.glass") private var glass = true
    @AppStorage("accentTheme") private var accent = "gold"
    @AppStorage("bibleFont") private var bibleFont = "serif"
    @AppStorage("ki.fabSize") private var fabSize = 1.0
    @State private var draft: Double? = nil

    private func commit(_ change: () -> Void) {
        AppearanceReopen.mark()
        change()
    }

    var body: some View {
        let t = Loc(lang)
        let shown = Int((draft ?? Double(size)).rounded())
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(t("Darstellung", "Appearance")).font(.app(size: 28, weight: .bold)).foregroundStyle(Theme.text)
                Text(t("„Der HERR ist mein Hirte; mir wird nichts mangeln.“ – Psalm 23,1",
                       "\"The LORD is my shepherd; I shall not want.\" – Psalm 23:1"))
                    .font(.app(size: 17 * (1 + CGFloat(shown - size) * 0.06))).foregroundStyle(Theme.text)
                    .padding(16).frame(maxWidth: .infinity, alignment: .leading).card(radius: 20)
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(t("Größe des Jesus-Knopfs", "Size of the Jesus button")).font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.text)
                        Spacer()
                        Text("\(Int((fabSize * 100).rounded())) %").font(.app(size: 14)).foregroundStyle(Theme.muted)
                    }
                    HStack(spacing: 12) {
                        JesusHead(size: 30)
                        Slider(value: $fabSize, in: 0.6...1.6, step: 0.05).tint(Theme.gold)
                        JesusHead(size: 44)
                    }
                }
                .padding(16).card(radius: 20)

                // Größe, fett, kursiv, Glas
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text(t("Schriftgröße", "Text size")).font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.text)
                        Spacer()
                        Text(shown == 0 ? t("Standard", "Default") : (shown > 0 ? "+\(shown)" : "\(shown)"))
                            .font(.app(size: 14, weight: .bold)).foregroundStyle(Theme.gold)
                    }
                    HStack {
                        Image(systemName: "textformat.size.smaller").foregroundStyle(Theme.muted)
                        Slider(value: Binding(get: { draft ?? Double(size) }, set: { draft = $0 }), in: -4...4, step: 1) { editing in
                            if !editing, let d = draft {
                                let v = Int(d.rounded())
                                draft = nil
                                if v != size { commit { size = v } }
                            }
                        }
                        .tint(Theme.gold)
                        Image(systemName: "textformat.size.larger").foregroundStyle(Theme.muted)
                    }
                    Text(t("Ziehen und loslassen – erst dann wird die Größe übernommen.", "Drag and release – the size is applied then."))
                        .font(.app(size: 11)).foregroundStyle(Theme.muted)
                    Toggle(t("Fett", "Bold"), isOn: Binding(get: { bold }, set: { v in commit { bold = v } })).tint(Theme.gold)
                    Toggle(t("Kursiv", "Italic"), isOn: Binding(get: { italic }, set: { v in commit { italic = v } })).tint(Theme.gold)
                    Toggle(t("Glas-Optik (wie beim iPhone)", "Glass look (like iPhone)"), isOn: Binding(get: { glass }, set: { v in commit { glass = v } })).tint(Theme.gold)
                }
                .padding(16).card(radius: 20)

                // Farbthema – kostenlos
                Text(t("Farbthema", "Color theme")).font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.muted)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 70), spacing: 10)], spacing: 12) {
                    ForEach(AccentTheme.allCases, id: \.self) { a in
                        Button { if accent != a.rawValue { commit { accent = a.rawValue } } } label: {
                            VStack(spacing: 6) {
                                Circle().fill(Color(light: a.light, dark: a.dark))
                                    .frame(width: 38, height: 38)
                                    .overlay(Circle().stroke(accent == a.rawValue ? Theme.text : .clear, lineWidth: 3).padding(-4))
                                Text(a.title).font(.app(size: 11)).foregroundStyle(accent == a.rawValue ? Theme.text : Theme.muted)
                                    .lineLimit(1).minimumScaleFactor(0.7)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(14).card(radius: 20)

                // Schrift der Bibel – kostenlos
                Text(t("Schrift der Bibel", "Bible font")).font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.muted)
                HStack(spacing: 8) {
                    ForEach(BibleFont.allCases, id: \.self) { f in
                        Button { bibleFont = f.rawValue } label: {
                            Text("Im Anfang").font(.system(size: 15, design: f.design))
                                .foregroundStyle(bibleFont == f.rawValue ? Theme.onGold : Theme.text)
                                .lineLimit(1).minimumScaleFactor(0.6)
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .background(bibleFont == f.rawValue ? Theme.gold : Theme.card2, in: RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)
                    }
                }

                // Schriftart der App
                Text(t("Schriftart der App (\(AppFont.allCases.count))", "App font (\(AppFont.allCases.count))")).font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.muted)
                VStack(spacing: 0) {
                    ForEach(AppFont.allCases) { f in
                        Button { if font != f.rawValue { commit { font = f.rawValue } } } label: {
                            HStack {
                                Text(f.name)
                                    .font(f.family.map { Font.custom($0, size: 17 * f.boost) } ?? .system(size: 17, design: f == .newYork ? .serif : .default))
                                    .foregroundStyle(Theme.text)
                                Spacer()
                                if font == f.rawValue { Image(systemName: "checkmark").foregroundStyle(Theme.gold) }
                            }
                            .padding(.vertical, 12)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        if f != AppFont.allCases.last { Divider().overlay(Theme.line) }
                    }
                }
                .padding(.horizontal, 16).card(radius: 20)
            }
            .padding(20)
            .tabBarSpace()
        }
        .background(AppBackground())
    }
}
