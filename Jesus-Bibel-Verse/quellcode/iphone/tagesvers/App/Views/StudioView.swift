import SwiftUI
import UIKit
import PhotosUI

// MARK: - Wallpaper-Studio: eigene Bilder mit Versen, Farben, Schriften und christlichen Emojis

struct StudioSticker: Identifiable, Equatable {
    let id = UUID()
    var emoji: String? = nil
    var art: String? = nil          // gezeichnetes Motiv (Asset)
    var x: CGFloat = 0.5
    var y: CGFloat = 0.28
    var size: CGFloat = 0.2         // Anteil der kürzeren Seite
    var angle: Double = 0
}

enum StudioFormat: String, CaseIterable, Identifiable {
    case phone, story, post, square, pc
    var id: String { rawValue }
    var size: CGSize {
        switch self {
        case .phone: return CGSize(width: 430, height: 932)
        case .story: return CGSize(width: 360, height: 640)
        case .post: return CGSize(width: 360, height: 450)
        case .square: return CGSize(width: 360, height: 360)
        case .pc: return CGSize(width: 640, height: 360)
        }
    }
    func title(_ en: Bool) -> String {
        switch self {
        case .phone: return en ? "Phone" : "Handy"
        case .story: return "Story 9:16"
        case .post: return "Post 4:5"
        case .square: return en ? "Square" : "Quadrat"
        case .pc: return "PC"
        }
    }
}

struct StudioDesign: Equatable {
    var format: StudioFormat = .phone
    var top: UInt32 = 0x2A3554
    var bottom: UInt32 = 0x0E1220
    var photo: UIImage? = nil
    var dim = 0.35
    var blur = 0.0
    var tone = 0                    // 0 Original · 1 Schwarz-Weiß · 2 Warm · 3 Matt
    var text = ""
    var ref = ""
    var font = "Georgia"
    var size = 1.0
    var color = Color.white
    var accent = Color(hex: 0xE6BE85)
    var align = 1                   // 0 links · 1 Mitte · 2 rechts
    var bold = false
    var italic = false
    var shadow = true
    var box = 0                     // 0 keins · 1 dunkel · 2 hell · 3 Rahmen
    var tx: CGFloat = 0.5
    var ty: CGFloat = 0.58
    var stickers: [StudioSticker] = []
}

/// Zeichnet das Design – für Vorschau und fertiges Bild gleich.
struct StudioCanvas: View {
    @Binding var d: StudioDesign
    var selected: UUID? = nil
    var editing = false
    var onSelect: (UUID?) -> Void = { _ in }
    @State private var start: CGPoint? = nil

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height, u = min(w, h)
            ZStack {
                backdrop(w, h).contentShape(Rectangle()).onTapGesture { onSelect(nil) }
                ForEach(d.stickers) { s in
                    sticker(s, u)
                        .rotationEffect(.degrees(s.angle))
                        .padding(4)
                        .overlay { if editing && selected == s.id { RoundedRectangle(cornerRadius: 8).strokeBorder(.white, style: StrokeStyle(lineWidth: 1.5, dash: [5])) } }
                        .position(x: s.x * w, y: s.y * h)
                        .gesture(drag(w, h, get: { CGPoint(x: s.x, y: s.y) }, set: { p in update(s.id) { $0.x = p.x; $0.y = p.y } }) { onSelect(s.id) })
                        .onTapGesture { onSelect(s.id) }
                        .allowsHitTesting(editing)
                }
                if !d.text.isEmpty {
                    textBlock(w, h, u)
                        .position(x: d.tx * w, y: d.ty * h)
                        .gesture(drag(w, h, get: { CGPoint(x: d.tx, y: d.ty) }, set: { p in d.tx = p.x; d.ty = p.y }) { onSelect(nil) })
                        .allowsHitTesting(editing)
                }
            }
            .frame(width: w, height: h)
            .clipped()
        }
    }

    private func drag(_ w: CGFloat, _ h: CGFloat, get: @escaping () -> CGPoint, set: @escaping (CGPoint) -> Void, begin: @escaping () -> Void) -> some Gesture {
        DragGesture(minimumDistance: 3)
            .onChanged { g in
                if start == nil { start = get(); begin() }
                guard let s = start else { return }
                var x = min(1, max(0, s.x + g.translation.width / w))
                if abs(x - 0.5) < 0.02 { x = 0.5 }
                set(CGPoint(x: x, y: min(1, max(0, s.y + g.translation.height / h))))
            }
            .onEnded { _ in start = nil }
    }

    private func update(_ id: UUID, _ f: (inout StudioSticker) -> Void) {
        if let i = d.stickers.firstIndex(where: { $0.id == id }) { f(&d.stickers[i]) }
    }

    @ViewBuilder private func backdrop(_ w: CGFloat, _ h: CGFloat) -> some View {
        if let p = d.photo {
            ZStack {
                Image(uiImage: p).resizable().scaledToFill()
                    .frame(width: w, height: h)
                    .saturation(d.tone == 1 ? 0 : d.tone == 2 ? 1.25 : d.tone == 3 ? 0.6 : 1)
                    .contrast(d.tone == 1 ? 1.1 : d.tone == 3 ? 0.92 : 1)
                    .colorMultiply(d.tone == 2 ? Color(red: 1, green: 0.94, blue: 0.84) : .white)
                    .blur(radius: d.blur * min(w, h) / 40)
                    .clipped()
                Color.black.opacity(d.dim * 0.75)
            }
            .frame(width: w, height: h).clipped()
        } else {
            LinearGradient(colors: [Color(hex: d.top), Color(hex: d.bottom)], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }

    @ViewBuilder private func sticker(_ s: StudioSticker, _ u: CGFloat) -> some View {
        if let e = s.emoji {
            Text(e).font(.system(size: s.size * u))
        } else if let a = s.art {
            Image(a).resizable().renderingMode(.template).scaledToFit()
                .foregroundStyle(d.accent)
                .frame(width: s.size * u, height: s.size * u)
        }
    }

    private func textBlock(_ w: CGFloat, _ h: CGFloat, _ u: CGFloat) -> some View {
        let long: CGFloat = d.text.count > 220 ? 0.72 : d.text.count > 130 ? 0.85 : 1
        let s = u * 0.064 * d.size * long
        var f = d.font == "System" ? Font.system(size: s) : Font.custom(d.font, size: s)
        if d.bold { f = f.bold() }
        if d.italic { f = f.italic() }
        let al: HorizontalAlignment = d.align == 0 ? .leading : d.align == 2 ? .trailing : .center
        let ta: TextAlignment = d.align == 0 ? .leading : d.align == 2 ? .trailing : .center
        return VStack(alignment: al, spacing: s * 0.5) {
            Text(d.text).font(f).lineSpacing(s * 0.22).foregroundStyle(d.color).multilineTextAlignment(ta)
            if !d.ref.isEmpty {
                Text(d.ref).font(.system(size: s * 0.56, weight: .semibold)).foregroundStyle(d.accent).multilineTextAlignment(ta)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .shadow(color: .black.opacity(d.shadow ? 0.5 : 0), radius: s * 0.16)
        .padding(.horizontal, s * 0.8).padding(.vertical, s * 0.65)
        .background {
            if d.box == 1 { RoundedRectangle(cornerRadius: s * 0.6).fill(.black.opacity(0.45)) }
            else if d.box == 2 { RoundedRectangle(cornerRadius: s * 0.6).fill(.white.opacity(0.72)) }
            else if d.box == 3 { RoundedRectangle(cornerRadius: s * 0.6).stroke(d.accent, lineWidth: max(1, u / 260)) }
        }
        .frame(width: w > h ? w * 0.7 : w * 0.92)
    }
}

struct StudioView: View {
    var startText: String? = nil
    var startRef: String? = nil
    @AppStorage("lang") private var lang = "de"
    @AppStorage("favSayings") private var favRaw = ""
    @State private var d = StudioDesign()
    @State private var tab = 0
    @State private var selected: UUID? = nil
    @State private var picker: PhotosPickerItem? = nil
    @State private var result: UIImage? = nil
    @State private var saved = false
    @State private var showPaintings = false
    @State private var ready = false
    private var en: Bool { lang != "de" }

    static let gradients: [(UInt32, UInt32)] = [
        (0x2A3554, 0x0E1220), (0x5A4527, 0x211A12), (0xC9774A, 0x4A2346), (0x1F4E6B, 0x0C1C28), (0x3B5A50, 0x14201C), (0x4A3F6E, 0x1B1729), (0x1A1A1A, 0x000000), (0xF3EAD6, 0xD8C7A2),
        (0xFFFFFF, 0xECECF1), (0xFBE3E8, 0xE8B9C6), (0xDCEBF8, 0xA9CBE8), (0xE4EFE0, 0xA9C6A2), (0xF7C978, 0xD9654B), (0x7F5AF0, 0x2B1055), (0x0F9B8E, 0x0A2A43), (0xF0617E, 0x5B1F4B),
        (0x8E9BB3, 0x3A4254), (0xC8A46A, 0x6B4A22), (0xFFD9A0, 0xF08A8A), (0x0B3D2E, 0x041712), (0x6E1E2E, 0x22070D), (0xB7C7D9, 0x6F86A3), (0xEFE6FA, 0xC9B8EE), (0x33363B, 0x141517)]
    static let colors: [UInt32] = [0xFFFFFF, 0xF6D49C, 0xE6BE85, 0xD4AF37, 0x1E1E22, 0x5A4527, 0xF2C3CF, 0xF0617E, 0x9FD6F2, 0x1F4E6B, 0xBFDCCB, 0x2E6B4F, 0xD6CBF3, 0x5F4BA6, 0xFFAE98, 0x7A2238]
    static let emojis = "✝️ 🕊️ 🙏 ❤️ ❤️‍🔥 📖 ⛪️ 👼 😇 🐑 🐟 🦁 🍞 🍷 🍇 🌾 🌿 🌹 🌸 🌻 🌷 🌈 ☀️ 🌅 🌙 ⭐️ ✨ 🌟 🔥 🕯️ 👑 ⚓️ 🗝️ 🛡️ ⛵️ 🌊 ⛰️ 💧 🎄 🔔 🎶 💛 🤍 💜 💙 🤝 📜 🫶".split(separator: " ").map(String.init)
    static let arts = ["JesusLinie", "JesusProfil"] + ["licht", "taube", "krone", "anker", "herzkreuz", "chirho", "alphaomega", "lamm", "hirte", "weinstock", "abendmahl", "brotfische", "taufe", "arche", "dornbusch", "gesetzestafeln", "jona", "harfe", "jakobsleiter",
        "sturm", "brunnen", "schriftrolle", "leuchter", "adventskranz", "krippe", "palmsonntag", "karfreitag", "ostermorgen", "himmelfahrt", "pfingsten", "erntedank"].map { "motif_" + $0 }
    static let fonts: [(String, String)] = [("Georgia", "Georgia"), ("System", "System"), ("Snell Roundhand", "Snell"), ("Didot", "Didot"), ("Baskerville", "Baskerville"), ("Palatino", "Palatino"), ("Hoefler Text", "Hoefler"), ("Cochin", "Cochin"),
        ("Avenir Next", "Avenir"), ("Futura", "Futura"), ("Optima", "Optima"), ("Copperplate", "Copperplate"), ("Zapfino", "Zapfino"), ("Bradley Hand", "Bradley"), ("Noteworthy", "Noteworthy"), ("Savoye LET", "Savoye"), ("Papyrus", "Papyrus"), ("American Typewriter", "Typewriter"), ("Marker Felt", "Marker"), ("Chalkboard SE", "Chalkboard")]

    var body: some View {
        let t = Loc(lang)
        ScrollView {
            VStack(spacing: 14) {
                StudioCanvas(d: $d, selected: selected, editing: true) { id in selected = id; if id != nil { tab = 4 } }
                    .aspectRatio(d.format.size.width / d.format.size.height, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .shadow(color: .black.opacity(0.35), radius: 16, y: 8)
                    .frame(maxHeight: 430)
                Text(t("Ziehen zum Verschieben", "Drag to move")).font(.app(size: 12)).foregroundStyle(Theme.muted)
                ScrollView(.horizontal) {
                    HStack(spacing: 8) {
                        ForEach(Array([t("Vorlagen", "Templates"), t("Hintergrund", "Background"), "Text", t("Schrift & Farbe", "Font & color"), t("Emojis & Motive", "Emojis & art"), "Format"].enumerated()), id: \.offset) { i, n in
                            Chip(title: n, selected: tab == i) { tab = i }
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .scrollIndicators(.hidden).padding(.horizontal, -20)
                VStack(alignment: .leading, spacing: 14) { panel(t) }
                    .padding(16).frame(maxWidth: .infinity, alignment: .leading).card(radius: 22)
                HStack(spacing: 10) {
                    Button { save() } label: {
                        Label(saved ? t("Gespeichert ✓", "Saved ✓") : t("In Fotos speichern", "Save to Photos"), systemImage: saved ? "checkmark" : "square.and.arrow.down").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    if let result {
                        ShareLink(item: Image(uiImage: result), preview: SharePreview("Jesus", image: Image(uiImage: result))) { Image(systemName: "square.and.arrow.up") }
                            .buttonStyle(RoundIconButtonStyle())
                            .accessibilityLabel(t("Teilen", "Share"))
                    }
                }
                Text(t("Tipp: Als Hintergrund einstellen unter Fotos → Teilen → „Als Hintergrundbild“.", "Tip: set it as wallpaper via Photos → Share → “Use as Wallpaper”."))
                    .font(.app(size: 12)).foregroundStyle(Theme.muted)
            }
            .padding(.horizontal, 20)
            .tabBarSpace()
        }
        .scrollIndicators(.hidden)
        .background(AppBackground())
        .navigationTitle(t("Wallpaper-Studio", "Wallpaper studio"))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { setup() }
        .onChange(of: d) { _, _ in saved = false; result = nil }
        .onChange(of: picker) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self), let img = UIImage(data: data) { d.photo = shrink(img) }
                picker = nil
            }
        }
        .sheet(isPresented: $showPaintings) {
            NavigationStack {
                ScrollView { PaintingGallery { img in d.photo = shrink(img); showPaintings = false }.padding(20) }
                    .background(AppBackground())
                    .toolbar { ToolbarItem(placement: .topBarTrailing) { Button(t("Fertig", "Done")) { showPaintings = false } } }
            }
        }
    }

    // MARK: Bereiche

    @ViewBuilder private func panel(_ t: Loc) -> some View {
        switch tab {
        case 0: templates(t)
        case 1: backgroundPanel(t)
        case 2: textPanel(t)
        case 3: fontPanel(t)
        case 4: stickerPanel(t)
        default: formatPanel(t)
        }
    }

    private struct Preset { let de: String; let en: String; let top: UInt32; let bottom: UInt32; let font: String; let color: UInt32; let accent: UInt32; let shadow: Bool; let stickers: [StudioSticker] }
    private static let presets: [Preset] = [
        Preset(de: "Klassisch", en: "Classic", top: 0x2A3554, bottom: 0x0E1220, font: "Georgia", color: 0xFFFFFF, accent: 0xE6BE85, shadow: true, stickers: [StudioSticker(art: "motif_licht", y: 0.32, size: 0.36)]),
        Preset(de: "Gold", en: "Gold", top: 0x1A1A1A, bottom: 0x000000, font: "Copperplate", color: 0xF6D49C, accent: 0xD4AF37, shadow: true, stickers: [StudioSticker(art: "motif_krone", y: 0.32, size: 0.32)]),
        Preset(de: "Hell", en: "Light", top: 0xFFFFFF, bottom: 0xECECF1, font: "Didot", color: 0x1E1E22, accent: 0x8A5F1E, shadow: false, stickers: [StudioSticker(art: "motif_taube", y: 0.32, size: 0.34)]),
        Preset(de: "Handschrift", en: "Handwritten", top: 0xFBE3E8, bottom: 0xE8B9C6, font: "Snell Roundhand", color: 0x5B1F33, accent: 0xA02A5A, shadow: false, stickers: [StudioSticker(emoji: "🌸", x: 0.2, y: 0.3, size: 0.13), StudioSticker(emoji: "🌿", x: 0.8, y: 0.82, size: 0.13), StudioSticker(emoji: "🤍", x: 0.78, y: 0.33, size: 0.08)]),
        Preset(de: "Sonnenaufgang", en: "Sunrise", top: 0xF7C978, bottom: 0xD9654B, font: "Avenir Next", color: 0xFFFFFF, accent: 0xFFF2D0, shadow: true, stickers: [StudioSticker(emoji: "🌅", y: 0.32, size: 0.2)]),
        Preset(de: "Natur", en: "Nature", top: 0x0B3D2E, bottom: 0x041712, font: "Hoefler Text", color: 0xF1F6EC, accent: 0xBFDCCB, shadow: true, stickers: [StudioSticker(art: "motif_weinstock", y: 0.32, size: 0.36)]),
        Preset(de: "Himmel", en: "Sky", top: 0xDCEBF8, bottom: 0xA9CBE8, font: "Optima", color: 0x14283A, accent: 0x1F5F8F, shadow: false, stickers: [StudioSticker(emoji: "🕊️", y: 0.32, size: 0.2)]),
        Preset(de: "Jesus", en: "Jesus", top: 0x1A1420, bottom: 0x3A2618, font: "Baskerville", color: 0xFFFFFF, accent: 0xF1D3A1, shadow: true, stickers: [StudioSticker(art: "JesusLinie", y: 0.42, size: 1.0)])]

    @ViewBuilder private func templates(_ t: Loc) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 12) {
            ForEach(0..<Self.presets.count, id: \.self) { i in
                let p = Self.presets[i]
                Button { apply(p) } label: {
                    VStack(spacing: 5) {
                        ZStack {
                            LinearGradient(colors: [Color(hex: p.top), Color(hex: p.bottom)], startPoint: .topLeading, endPoint: .bottomTrailing)
                            Text("Aa").font(p.font == "System" ? .system(size: 22) : .custom(p.font, size: 22)).foregroundStyle(Color(hex: p.color))
                        }
                        .aspectRatio(0.72, contentMode: .fit).clipShape(RoundedRectangle(cornerRadius: 12))
                        Text(en ? p.en : p.de).font(.app(size: 10.5)).foregroundStyle(Theme.muted).lineLimit(1).minimumScaleFactor(0.7)
                    }
                }
                .buttonStyle(.plain)
            }
        }
        Button { surprise() } label: { Label(t("Überrasch mich", "Surprise me"), systemImage: "dice").frame(maxWidth: .infinity) }.buttonStyle(.bordered).tint(Theme.gold)
    }

    @ViewBuilder private func backgroundPanel(_ t: Loc) -> some View {
        HStack(spacing: 10) {
            PhotosPicker(selection: $picker, matching: .images) { Label(t("Eigenes Foto", "Own photo"), systemImage: "photo") }.buttonStyle(.bordered).tint(Theme.gold)
            Button { showPaintings = true } label: { Label(t("Gemälde", "Paintings"), systemImage: "paintpalette") }.buttonStyle(.bordered).tint(Theme.gold)
        }
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 44), spacing: 10)], spacing: 10) {
            ForEach(0..<Self.gradients.count, id: \.self) { i in
                let g = Self.gradients[i]
                Button { d.top = g.0; d.bottom = g.1; d.photo = nil } label: {
                    RoundedRectangle(cornerRadius: 13).fill(LinearGradient(colors: [Color(hex: g.0), Color(hex: g.1)], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(height: 44).overlay(RoundedRectangle(cornerRadius: 13).stroke(d.photo == nil && d.top == g.0 ? Theme.gold : Theme.line, lineWidth: 2))
                }
                .buttonStyle(.plain)
            }
        }
        if d.photo != nil {
            slider(t("Abdunkeln", "Darken"), $d.dim, 0...1)
            slider(t("Weichzeichnen", "Blur"), $d.blur, 0...3)
            Picker("", selection: $d.tone) {
                Text("Original").tag(0); Text(t("S/W", "B/W")).tag(1); Text("Warm").tag(2); Text("Matt").tag(3)
            }
            .pickerStyle(.segmented)
        }
    }

    @ViewBuilder private func textPanel(_ t: Loc) -> some View {
        TextField(t("Dein Text …", "Your text …"), text: $d.text, axis: .vertical).lineLimit(3...8).font(.app(size: 16)).padding(12).background(Theme.card2, in: RoundedRectangle(cornerRadius: 14))
        TextField(t("Quelle, z. B. Johannes 3,16", "Source, e.g. John 3:16"), text: $d.ref).font(.app(size: 15)).padding(12).background(Theme.card2, in: RoundedRectangle(cornerRadius: 14))
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                Button(t("Tagesvers", "Daily verse")) { let v = VerseStore.verse(for: Date()); d.text = clean(v.text(en)); d.ref = v.reference(en) }
                Button(t("Zufälliger Spruch", "Random quote")) { if let s = Sayings.all.randomElement() { d.text = s.text(en); d.ref = s.by(en) } }
                Button(t("Favorit", "Favorite")) {
                    let ids = Set(favRaw.split(separator: ",").map(String.init))
                    if let s = Sayings.all.filter({ ids.contains($0.id) }).randomElement() { d.text = s.text(en); d.ref = s.by(en) }
                }
                .disabled(favRaw.isEmpty)
            }
            .buttonStyle(.bordered).tint(Theme.gold)
        }
        .scrollIndicators(.hidden)
    }

    @ViewBuilder private func fontPanel(_ t: Loc) -> some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                ForEach(Self.fonts, id: \.0) { f in
                    Button { d.font = f.0 } label: {
                        Text(f.1).font(f.0 == "System" ? .system(size: 17) : .custom(f.0, size: 17)).foregroundStyle(Theme.text)
                            .padding(.horizontal, 14).frame(height: 44)
                            .background(Theme.card2, in: RoundedRectangle(cornerRadius: 12))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(d.font == f.0 ? Theme.gold : .clear, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .scrollIndicators(.hidden)
        slider(t("Größe", "Size"), $d.size, 0.5...2.4)
        HStack(spacing: 8) {
            Picker("", selection: $d.align) {
                Image(systemName: "text.alignleft").tag(0); Image(systemName: "text.aligncenter").tag(1); Image(systemName: "text.alignright").tag(2)
            }
            .pickerStyle(.segmented)
            Toggle(isOn: $d.bold) { Image(systemName: "bold") }.toggleStyle(.button)
            Toggle(isOn: $d.italic) { Image(systemName: "italic") }.toggleStyle(.button)
            Toggle(isOn: $d.shadow) { Image(systemName: "shadow") }.toggleStyle(.button)
        }
        .tint(Theme.gold)
        colorRow(t("Textfarbe", "Text color"), $d.color)
        colorRow(t("Akzent (Quelle, Motive)", "Accent (source, art)"), $d.accent)
        Picker("", selection: $d.box) {
            Text(t("Kein Feld", "No box")).tag(0); Text(t("Dunkel", "Dark")).tag(1); Text(t("Hell", "Light")).tag(2); Text(t("Rahmen", "Frame")).tag(3)
        }
        .pickerStyle(.segmented)
    }

    @ViewBuilder private func stickerPanel(_ t: Loc) -> some View {
        if let i = d.stickers.firstIndex(where: { $0.id == selected }) {
            slider(t("Größe", "Size"), Binding(get: { i < d.stickers.count ? Double(d.stickers[i].size) : 0.2 }, set: { if i < d.stickers.count { d.stickers[i].size = CGFloat($0) } }), 0.04...1.2)
            slider(t("Drehen", "Rotate"), Binding(get: { i < d.stickers.count ? d.stickers[i].angle : 0 }, set: { if i < d.stickers.count { d.stickers[i].angle = $0 } }), -180...180)
            Button(role: .destructive) { let id = selected; selected = nil; d.stickers.removeAll { $0.id == id } } label: { Label(t("Entfernen", "Remove"), systemImage: "trash") }.buttonStyle(.bordered)
        } else {
            Text(t("Antippen zum Hinzufügen. Im Bild antippen, um Größe und Drehung zu ändern.", "Tap to add. Tap it in the picture to change size and rotation.")).font(.app(size: 12.5)).foregroundStyle(Theme.muted)
        }
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 40), spacing: 6)], spacing: 8) {
            ForEach(Self.emojis, id: \.self) { e in
                Button { add(StudioSticker(emoji: e, size: 0.16)) } label: { Text(e).font(.system(size: 28)).frame(width: 40, height: 40) }.buttonStyle(.plain)
            }
        }
        Text(t("Gezeichnete Motive", "Drawn art")).font(.app(size: 13, weight: .semibold)).foregroundStyle(Theme.muted)
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 52), spacing: 8)], spacing: 10) {
            ForEach(Self.arts, id: \.self) { a in
                Button { add(StudioSticker(art: a, size: a.hasPrefix("Jesus") ? 0.8 : 0.34)) } label: {
                    Image(a).resizable().renderingMode(.template).scaledToFit().foregroundStyle(Theme.gold).frame(width: 46, height: 46)
                }
                .buttonStyle(.plain)
            }
        }
    }

    @ViewBuilder private func formatPanel(_ t: Loc) -> some View {
        HStack(spacing: 8) {
            ForEach(StudioFormat.allCases) { f in
                Button { d.format = f } label: {
                    VStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: 4).stroke(d.format == f ? Theme.gold : Theme.muted, lineWidth: 2)
                            .aspectRatio(f.size.width / f.size.height, contentMode: .fit).frame(height: 44)
                        Text(f.title(en)).font(.app(size: 11)).foregroundStyle(d.format == f ? Theme.gold : Theme.text).lineLimit(1).minimumScaleFactor(0.7)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
        }
        Button { d = StudioDesign(); ready = false; setup() } label: { Label(t("Neu anfangen", "Start over"), systemImage: "arrow.counterclockwise") }.buttonStyle(.bordered).tint(Theme.gold)
    }

    private func slider(_ title: String, _ v: Binding<Double>, _ r: ClosedRange<Double>) -> some View {
        HStack(spacing: 12) {
            Text(title).font(.app(size: 13)).foregroundStyle(Theme.muted).frame(width: 96, alignment: .leading)
            Slider(value: v, in: r).tint(Theme.gold)
        }
        .accessibilityElement(children: .combine)
    }

    private func colorRow(_ title: String, _ c: Binding<Color>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            ColorPicker(title, selection: c, supportsOpacity: false).font(.app(size: 13)).foregroundStyle(Theme.muted)
            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    ForEach(Self.colors, id: \.self) { h in
                        Button { c.wrappedValue = Color(hex: h) } label: { Circle().fill(Color(hex: h)).frame(width: 30, height: 30).overlay(Circle().stroke(Theme.line)) }.buttonStyle(.plain)
                    }
                }
                .padding(2)
            }
            .scrollIndicators(.hidden)
        }
    }

    // MARK: Aktionen

    private func setup() {
        guard !ready else { return }
        ready = true
        apply(Self.presets[0])
        if let s = startText { d.text = s; d.ref = startRef ?? "" }
        else { let v = VerseStore.verse(for: Date()); d.text = clean(v.text(en)); d.ref = v.reference(en) }
    }
    private func clean(_ s: String) -> String {
        s.replacingOccurrences(of: #"^(Ein Psalm|Ein Lied|Ein Gebet|A Psalm)[^.]*\.\s*"#, with: "", options: .regularExpression)
    }
    private func apply(_ p: Preset) {
        d.top = p.top; d.bottom = p.bottom; d.photo = nil; d.font = p.font; d.color = Color(hex: p.color); d.accent = Color(hex: p.accent); d.shadow = p.shadow; d.box = 0; d.size = 1; d.tx = 0.5; d.ty = p.de == "Jesus" ? 0.8 : 0.58
        d.stickers = p.stickers.map { StudioSticker(emoji: $0.emoji, art: $0.art, x: $0.x, y: $0.y, size: $0.size, angle: $0.angle) }
        selected = nil
    }
    private func surprise() {
        guard let s = Sayings.all.randomElement(), let g = Self.gradients.randomElement(), let f = Self.fonts.randomElement() else { return }
        let light = (g.0 >> 16) & 0xFF > 200
        d.photo = nil; d.top = g.0; d.bottom = g.1; d.font = f.0; d.text = s.text(en); d.ref = s.by(en); d.size = f.0 == "Zapfino" ? 0.7 : 1
        d.color = Color(hex: light ? 0x1E1E22 : 0xFFFFFF); d.accent = Color(hex: light ? 0x8A5F1E : 0xF6D49C); d.shadow = !light; d.tx = 0.5; d.ty = 0.58
        d.stickers = Bool.random() ? [StudioSticker(art: Self.arts.dropFirst(2).randomElement(), y: 0.31, size: 0.34)] : [StudioSticker(emoji: Self.emojis.randomElement(), y: 0.31, size: 0.18)]
        selected = nil
    }
    private func add(_ s: StudioSticker) { d.stickers.append(s); selected = s.id }
    private func shrink(_ img: UIImage) -> UIImage {
        let m = max(img.size.width, img.size.height)
        guard m > 2600 else { return img }
        let k = 2600 / m, size = CGSize(width: img.size.width * k, height: img.size.height * k)
        let f = UIGraphicsImageRendererFormat(); f.scale = 1
        return UIGraphicsImageRenderer(size: size, format: f).image { _ in img.draw(in: CGRect(origin: .zero, size: size)) }
    }
    @MainActor private func save() {
        let r = ImageRenderer(content: StudioCanvas(d: .constant(d)).frame(width: d.format.size.width, height: d.format.size.height))
        r.scale = 3
        guard let img = r.uiImage else { return }
        UIImageWriteToSavedPhotosAlbum(img, nil, nil, nil)
        result = img
        DispatchQueue.main.async { saved = true }
    }
}
