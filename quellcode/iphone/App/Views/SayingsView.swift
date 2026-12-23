import SwiftUI

struct SayingsView: View {
    @AppStorage("lang") private var lang = "de"
    @AppStorage("favSayings") private var favRaw = ""
    @State private var theme: SayingTheme = .alle
    @State private var onlyFav = false
    @State private var query = ""
    @State private var sharing: Saying? = nil
    @State private var copiedID: String? = nil
    @State private var passage: BiblePassage? = nil

    private var t: Loc { Loc(lang) }
    private var en: Bool { lang != "de" }
    private var favs: Set<String> { Set(favRaw.split(separator: ",").map(String.init)) }

    private var list: [Saying] {
        Sayings.all.filter { s in
            (theme == .alle || s.theme == theme) &&
            (!onlyFav || favs.contains(s.id)) &&
            (query.isEmpty || s.text(en).localizedCaseInsensitiveContains(query) || s.author.localizedCaseInsensitiveContains(query))
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(t("Sprüche", "Sayings"))
                    .font(.app(size: 28, weight: .bold)).foregroundStyle(Theme.text)
                    .padding(.top, 4)

                if query.isEmpty && theme == .alle && !onlyFav {
                    todayCard.riseIn(0)
                }

                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass").foregroundStyle(Theme.muted)
                    TextField(t("Spruch suchen", "Search sayings"), text: $query).foregroundStyle(Theme.text)
                    if !query.isEmpty {
                        Button { query = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(Theme.muted) }
                    }
                }
                .padding(.horizontal, 16).frame(minHeight: 46)
                .card(radius: 23)

                ScrollView(.horizontal) {
                    HStack(spacing: 8) {
                        Chip(title: "♥ " + t("Favoriten", "Favorites") + (favs.isEmpty ? "" : " \(favs.count)"), selected: onlyFav) {
                            withAnimation(.snappy) { onlyFav.toggle() }
                        }
                        ForEach(SayingTheme.allCases) { th in
                            Chip(title: th.title(en), selected: th == theme) {
                                withAnimation(.snappy) { theme = th }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .scrollIndicators(.hidden)
                .padding(.horizontal, -20)

                LazyVStack(spacing: 10) {
                    ForEach(list) { s in card(s) }
                    if list.isEmpty {
                        Text(onlyFav ? t("Noch keine Favoriten – tippe auf das Herz bei einem Spruch.", "No favorites yet – tap the heart on a saying.")
                                     : t("Nichts gefunden.", "Nothing found."))
                            .font(.app(size: 14)).foregroundStyle(Theme.muted).padding(.vertical, 10)
                    }
                }
                .riseIn(0.08)

                Text(t("\(Sayings.all.count) Sprüche · Bibelworte nach Luther 1912 / King James", "\(Sayings.all.count) sayings · Bible words from Luther 1912 / King James"))
                    .font(.app(size: 11.5)).foregroundStyle(Theme.muted).padding(.top, 4)
            }
            .padding(.horizontal, 20)
            .tabBarSpace()
        }
        .scrollIndicators(.hidden)
        .background(AppBackground())
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $sharing) { s in SayingShareSheet(saying: s) }
        .sheet(item: $passage) { p in PassageSheet(passage: p) }
    }

    private var todayCard: some View {
        let s = Sayings.ofTheDay()
        return ZStack(alignment: .topTrailing) {
            GlowOrb().offset(x: 70, y: -80)
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) { BreathingDot(); Eyebrow(text: t("Spruch des Tages", "Saying of the day")) }
                Text("„\(s.text(en))“")
                    .font(.app(size: 22, design: .serif)).foregroundStyle(Theme.text)
                Text(s.by(en)).font(.app(size: 13, weight: .medium)).foregroundStyle(Theme.muted)
                HStack(spacing: 10) {
                    Button { toggle(s) } label: {
                        Label(favs.contains(s.id) ? t("Gemerkt", "Saved") : t("Merken", "Save"),
                              systemImage: favs.contains(s.id) ? "heart.fill" : "heart")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    Button { copy(s) } label: { Image(systemName: copiedID == s.id ? "checkmark" : "doc.on.doc") }
                        .buttonStyle(RoundIconButtonStyle())
                        .accessibilityLabel(t("Kopieren", "Copy"))
                    Button { sharing = s } label: { Image(systemName: "square.and.arrow.up") }
                        .buttonStyle(RoundIconButtonStyle())
                        .accessibilityLabel(t("Als Bild teilen", "Share as image"))
                }
                .padding(.top, 4)
            }
            .padding(20)
        }
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .card(radius: 28)
    }

    private func card(_ s: Saying) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(s.text(en))
                .font(.app(size: 18, design: .serif)).foregroundStyle(Theme.text)
                .fixedSize(horizontal: false, vertical: true)
            HStack {
                Image(systemName: s.theme.icon).font(.app(size: 12)).foregroundStyle(Theme.gold)
                if let p = BiblePassage.find(in: s.author, en: false), !s.author.isEmpty, s.author.contains(where: \.isNumber) {
                    // Bibelstelle antippen → direkt in der App lesen
                    Button { passage = p } label: {
                        Label(s.by(en), systemImage: "book").font(.app(size: 12.5, weight: .semibold)).foregroundStyle(Theme.gold)
                    }
                    .buttonStyle(.plain)
                } else {
                    Text(s.by(en)).font(.app(size: 12.5, weight: .medium)).foregroundStyle(Theme.muted)
                }
                Spacer()
                Button { copy(s) } label: {
                    Image(systemName: copiedID == s.id ? "checkmark" : "doc.on.doc").font(.app(size: 15)).foregroundStyle(copiedID == s.id ? Theme.sage : Theme.muted)
                        .frame(width: 36, height: 36)
                        .contentTransition(.symbolEffect(.replace))
                }
                .accessibilityLabel(t("Kopieren", "Copy"))
                Button { sharing = s } label: {
                    Image(systemName: "square.and.arrow.up").font(.app(size: 16)).foregroundStyle(Theme.muted)
                        .frame(width: 36, height: 36)
                }
                .accessibilityLabel(t("Als Bild teilen", "Share as image"))
                Button { toggle(s) } label: {
                    Image(systemName: favs.contains(s.id) ? "heart.fill" : "heart")
                        .font(.app(size: 17)).foregroundStyle(favs.contains(s.id) ? Theme.rose : Theme.muted)
                        .frame(width: 36, height: 36)
                        .contentTransition(.symbolEffect(.replace))
                }
                .accessibilityLabel(t("Merken", "Save"))
            }
        }
        .padding(16)
        .card(radius: 20)
    }

    /// Spruch mit Quelle in die Zwischenablage
    private func copy(_ s: Saying) {
        UIPasteboard.general.string = (en ? "“" : "„") + s.text(en) + "“ – " + s.by(en)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        withAnimation { copiedID = s.id }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) { withAnimation { if copiedID == s.id { copiedID = nil } } }
    }

    private func toggle(_ s: Saying) {
        var l = favRaw.split(separator: ",").map(String.init)
        if let i = l.firstIndex(of: s.id) { l.remove(at: i) } else { l.append(s.id) }
        withAnimation(.snappy) { favRaw = l.joined(separator: ",") }
    }
}

/// Bild im App-Stil, das man teilen oder als Hintergrund speichern kann.
struct SayingImage: View {
    let saying: Saying
    let en: Bool
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0x1B2033), Color(hex: 0x2B2440), Color(hex: 0x4A3550)],
                           startPoint: .top, endPoint: .bottom)
            RadialGradient(colors: [Color(hex: 0xE6BE85).opacity(0.35), .clear], center: .init(x: 0.5, y: 0.3),
                           startRadius: 0, endRadius: 260)
            VStack(spacing: 18) {
                Image(systemName: "cross").font(.app(size: 28, weight: .light)).foregroundStyle(Color(hex: 0xE6BE85))
                Text(saying.text(en))
                    .font(.app(size: 30, design: .serif))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white)
                    .minimumScaleFactor(0.5)
                Text(saying.by(en))
                    .font(.app(size: 15, weight: .medium))
                    .foregroundStyle(.white.opacity(0.75))
            }
            .padding(.horizontal, 44)
        }
        .frame(width: 430, height: 932)
    }
}

struct SayingShareSheet: View {
    let saying: Saying
    @AppStorage("lang") private var lang = "de"
    @Environment(\.dismiss) private var dismiss
    @State private var image: UIImage? = nil
    @State private var saved = false

    var body: some View {
        let t = Loc(lang)
        NavigationStack {
            VStack(spacing: 18) {
                SayingImage(saying: saying, en: lang != "de")
                    .scaleEffect(0.5)
                    .frame(width: 215, height: 466)
                    .clipShape(RoundedRectangle(cornerRadius: 22))
                    .shadow(color: .black.opacity(0.25), radius: 14, y: 6)
                    .padding(.top, 10)
                if let image {
                    ShareLink(item: Image(uiImage: image), preview: SharePreview(t("Spruch", "Saying"), image: Image(uiImage: image))) {
                        Label(t("Teilen (z. B. WhatsApp)", "Share (e.g. WhatsApp)"), systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    Button {
                        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
                        withAnimation { saved = true }
                    } label: {
                        Label(saved ? t("In Fotos gespeichert", "Saved to Photos") : t("Als Hintergrund in Fotos speichern", "Save to Photos as wallpaper"),
                              systemImage: saved ? "checkmark" : "photo.on.rectangle")
                    }
                    .buttonStyle(.bordered)
                    .tint(Theme.gold)
                } else {
                    ProgressView()
                }
                Spacer()
            }
            .frame(maxWidth: .infinity)
            .background(AppBackground())
            .navigationTitle(t("Als Bild teilen", "Share as image"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button(t("Fertig", "Done")) { dismiss() } } }
            .onAppear { render() }
        }
        .presentationDetents([.large])
    }

    @MainActor private func render() {
        let r = ImageRenderer(content: SayingImage(saying: saying, en: lang != "de"))
        r.scale = 3
        image = r.uiImage
    }
}
