import SwiftUI
import UIKit
import WebKit

struct BibleView: View {
    @Environment(\.scenePhase) private var phase
    @EnvironmentObject var state: AppState
    @EnvironmentObject var bible: BibleStore
    @ObservedObject private var speaker = Speaker.shared
    @AppStorage("lang") private var lang = "de"
    @AppStorage("translation") private var translation = "de"
    @AppStorage("fontSize") private var fontSize = 20.0
    @AppStorage("bibleFont") private var bibleFontRaw = "serif"
    @State private var showPicker = false
    @State private var showSearch = false

    private var t: Loc { Loc(lang) }
    private var bEn: Bool { Tr.en(translation) }
    private var online: Bool { translation == "lu17" || translation == "slt" }
    private var source: String { Tr.offline.contains(translation) ? translation : "de" }
    private var verses: [String] { bible.chapter(source, book: state.book, chapter: state.chapter) }
    private var onlineURL: URL? {
        URL(string: "https://www.bibleserver.com/\(translation == "slt" ? "SLT" : "LUT")/\(BookNames.name(state.book, en: false, short: true))\(state.chapter)")
    }
    private var chapterTitle: String {
        "\(BookNames.name(state.book, en: bEn)) \(state.chapter)"
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        topBar
                        VStack(alignment: .leading, spacing: 6) {
                            Eyebrow(text: online ? (translation == "slt" ? "Schlachter 2000 · online" : "Lutherbibel 2017 · online") : Tr.name(source), color: Theme.muted)
                            Text(chapterTitle)
                                .font(.app(size: 38, weight: .regular, design: .serif))
                                .foregroundStyle(Theme.text)
                            Capsule().fill(Theme.gold).frame(width: 40, height: 2).padding(.top, 8)
                        }
                        .riseIn(0)
                        if online {
                            if let url = onlineURL {
                                OnlineBibleView(url: url)
                                    .frame(height: 620)
                                    .clipShape(RoundedRectangle(cornerRadius: 18))
                                Text(translation == "slt"
                                     ? t("Schlachter 2000 © Genfer Bibelgesellschaft, angezeigt über bibleserver.com (Internet nötig).",
                                         "Schlachter 2000 © Geneva Bible Society, shown via bibleserver.com (internet required).")
                                     : t("Lutherbibel 2017 © Deutsche Bibelgesellschaft, angezeigt über bibleserver.com (Internet nötig).",
                                         "Luther Bible 2017 © German Bible Society, shown via bibleserver.com (internet required)."))
                                    .font(.app(size: 11.5)).foregroundStyle(Theme.muted)
                            }
                            chapterNav
                        } else if bible.books(source) == nil {
                            ProgressView().frame(maxWidth: .infinity).padding(.top, 40)
                        } else if verses.isEmpty {
                            Text(t("Dieser Text ist nicht verfügbar.", "This text is not available."))
                                .foregroundStyle(Theme.muted)
                        } else {
                            LazyVStack(alignment: .leading, spacing: 12) {
                                ForEach(Array(verses.enumerated()), id: \.offset) { i, text in
                                    verseRow(i + 1, text).id(i + 1)
                                }
                            }
                            chapterNav
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 190)
                }
                .scrollIndicators(.hidden)
                .onChange(of: state.chapter) { _, _ in scrollToHighlight(proxy) }
                .onChange(of: bible.loaded.count) { _, _ in scrollToHighlight(proxy) }
                .onAppear { scrollToHighlight(proxy) }
            }
            if !online {
                playerBar
                    .padding(.horizontal, 14)
                    .padding(.bottom, 82)
            }
        }
        .background(AppBackground())
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { bible.load(source); bible.load("de"); countRead() }
        .simultaneousGesture(DragGesture(minimumDistance: 8).onEnded { _ in ReadClock.shared.touched() })
        .task(id: phase) { while phase == .active, !Task.isCancelled { try? await Task.sleep(for: .seconds(60)); if !Task.isCancelled, state.tab == .bibel { ReadClock.shared.minute() } } }
        .onChange(of: state.chapter) { _, _ in countRead() }
        .onChange(of: state.book) { _, _ in countRead() }
        .onChange(of: translation) { _, _ in bible.load(source) }
        .sheet(isPresented: $showPicker) { BookPicker(translation: source).presentationDetents([.large]) }
        .sheet(isPresented: $showSearch) { BibleSearch(translation: source).presentationDetents([.large]) }
        .onDisappear { speaker.stop() }
    }

    private var topBar: some View {
        HStack(spacing: 8) {
            Button { showPicker = true } label: {
                HStack {
                    Text(chapterTitle).font(.app(size: 16, weight: .semibold)).lineLimit(1)
                    Spacer(minLength: 4)
                    Image(systemName: "chevron.down").font(.app(size: 13, weight: .semibold))
                }
                .foregroundStyle(Theme.text)
                .padding(.horizontal, 16)
                .frame(minHeight: 44)
                .card(radius: 22)
            }
            .buttonStyle(.plain)
            Menu {
                Button("Luther 1912") { translation = "de" }
                Button(t("Luther 2017 (online)", "Luther 2017 (online)")) { translation = "lu17" }
                Button("Elberfelder 1905") { translation = "elb" }
                Button("Schlachter 1951") { translation = "sch" }
                Button(t("Schlachter 2000 (online)", "Schlachter 2000 (online)")) { translation = "slt" }
                Section("English") {
                    Button("King James") { translation = "en" }
                    Button("World English Bible") { translation = "web" }
                    Button("American Standard 1901") { translation = "asv" }
                    Button("Darby 1889") { translation = "dby" }
                }
            } label: {
                Text(Tr.short(translation))
                    .font(.app(size: 13, weight: .medium))
                    .foregroundStyle(online ? Theme.gold : Theme.muted)
                    .padding(.horizontal, 14).frame(minHeight: 44)
                    .card(radius: 22)
            }
            .accessibilityLabel(t("Übersetzung wählen", "Choose translation"))
            Button { showSearch = true } label: { Image(systemName: "magnifyingglass").font(.app(size: 16, weight: .semibold)).foregroundStyle(Theme.text).frame(width: 44, height: 44).card(radius: 22) }
                .buttonStyle(.plain).accessibilityLabel(t("Bibel durchsuchen", "Search the Bible"))
            Menu {
                Button(t("Größer", "Larger")) { fontSize = min(30, fontSize + 2) }
                Button(t("Kleiner", "Smaller")) { fontSize = max(15, fontSize - 2) }
            } label: {
                Text("Aa").font(.app(size: 16, weight: .medium, design: .serif))
                    .foregroundStyle(Theme.text)
                    .frame(width: 44, height: 44)
                    .card(radius: 22)
            }
            .accessibilityLabel(t("Schriftgröße", "Text size"))
        }
        .padding(.top, 12)
    }

    /// +10 Senfkörner pro gelesenem Kapitel (einmal am Tag je Kapitel)
    private func countRead() {
        let b = state.book, c = state.chapter
        ReadClock.shared.page("\(b).\(c)")
        DispatchQueue.main.asyncAfter(deadline: .now() + 15) {
            guard state.book == b, state.chapter == c, state.tab == .bibel else { return }
            let g = GameStore.shared
            g.award(10, once: "read.\(DayKey.of(Date())).\(b).\(c)", counter: "read")
            WeeklyChallenge.checkReward(g)
        }
    }

    private func verseRow(_ n: Int, _ text: String) -> some View {
        let hl = state.highlight == n
        let no = VerseMap.label(source, state.book, state.chapter, n)
        return (Text("\(no)  ").font(.app(size: 11, weight: .bold)).foregroundColor(hl ? Theme.gold : Theme.muted)
                + Text(text).font(.app(size: fontSize, design: (BibleFont(rawValue: bibleFontRaw) ?? .serif).design)).foregroundColor(Theme.text))
            .lineSpacing(fontSize * 0.35)
            .padding(.vertical, hl ? 8 : 0)
            .padding(.horizontal, hl ? 12 : 0)
            .background(hl ? Theme.gold.opacity(0.12) : .clear, in: RoundedRectangle(cornerRadius: 14))
            .padding(.horizontal, hl ? -12 : 0)
            .contextMenu {
                Button { UIPasteboard.general.string = "\(text) (\(chapterTitle)\(bEn ? ":" : ",")\(no))" } label: {
                    Label(t("Kopieren", "Copy"), systemImage: "doc.on.doc")
                }
                ShareLink(item: "„\(text)“ – \(chapterTitle)\(bEn ? ":" : ",")\(no)") {
                    Label(t("Teilen", "Share"), systemImage: "square.and.arrow.up")
                }
                Button { state.highlight = n } label: {
                    Label(t("Markieren", "Highlight"), systemImage: "highlighter")
                }
            }
    }

    private var chapterNav: some View {
        HStack {
            Button { go(-1) } label: { Image(systemName: "chevron.left") }
                .buttonStyle(RoundIconButtonStyle())
                .accessibilityLabel(t("Vorheriges Kapitel", "Previous chapter"))
            Spacer()
            Button { go(1) } label: { Image(systemName: "chevron.right") }
                .buttonStyle(RoundIconButtonStyle())
                .accessibilityLabel(t("Nächstes Kapitel", "Next chapter"))
        }
        .padding(.top, 10)
    }

    private var playerBar: some View {
        HStack(spacing: 12) {
            Equalizer(active: speaker.speaking && !speaker.paused)
            VStack(alignment: .leading, spacing: 1) {
                Text(t("Vorlesen", "Read aloud")).font(.app(size: 13.5, weight: .semibold)).foregroundStyle(Theme.text)
                Text(chapterTitle).font(.app(size: 11.5)).foregroundStyle(Theme.muted)
            }
            Spacer()
            Button {
                if speaker.speaking { speaker.toggle() }
                else { speaker.speak(verses.joined(separator: " "), en: bEn) }
            } label: {
                Image(systemName: speaker.speaking && !speaker.paused ? "pause.fill" : "play.fill")
                    .font(.app(size: 16))
                    .foregroundStyle(Theme.onGold)
                    .frame(width: 44, height: 44)
                    .background(Theme.gold, in: Circle())
            }
            .accessibilityLabel(speaker.speaking && !speaker.paused ? t("Pause", "Pause") : t("Abspielen", "Play"))
        }
        .padding(.leading, 18).padding(.trailing, 8)
        .frame(height: 60)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(Capsule().stroke(Color.white.opacity(0.08)))
    }

    private func go(_ delta: Int) {
        speaker.stop()
        state.highlight = nil
        let count = bible.chapterCount(source, book: state.book)
        var b = state.book, c = state.chapter + delta
        if c < 1 {
            b = max(1, b - 1)
            c = b == state.book ? 1 : bible.chapterCount(source, book: b)
        } else if c > count {
            if b < 66 { b += 1; c = 1 } else { c = count }
        }
        state.book = b
        state.chapter = c
    }

    private func scrollToHighlight(_ proxy: ScrollViewProxy) {
        guard let h = state.highlight else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation { proxy.scrollTo(max(1, h - 1), anchor: .top) }
        }
    }
}

struct BookPicker: View {
    let translation: String
    @EnvironmentObject var state: AppState
    @EnvironmentObject var bible: BibleStore
    @Environment(\.dismiss) private var dismiss
    @AppStorage("lang") private var lang = "de"
    @State private var book: Int? = nil

    var body: some View {
        let en = Tr.en(translation)
        let t = Loc(lang)
        NavigationStack {
            Group {
                if let b = book {
                    ScrollView {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 5), spacing: 10) {
                            ForEach(1...bible.chapterCount(translation, book: b), id: \.self) { c in
                                Button {
                                    state.book = b; state.chapter = c; state.highlight = nil
                                    dismiss()
                                } label: {
                                    Text("\(c)").font(.app(size: 16, weight: .semibold))
                                        .frame(maxWidth: .infinity, minHeight: 48)
                                        .foregroundStyle(Theme.text)
                                        .card(radius: 14)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(20)
                    }
                    .navigationTitle(BookNames.name(b, en: en))
                    .toolbar { ToolbarItem(placement: .topBarLeading) { Button(t("Bücher", "Books")) { book = nil } } }
                } else {
                    List {
                        Section(t("Altes Testament", "Old Testament")) {
                            ForEach(1...39, id: \.self) { i in row(i, en) }
                        }
                        Section(t("Neues Testament", "New Testament")) {
                            ForEach(40...66, id: \.self) { i in row(i, en) }
                        }
                    }
                    .navigationTitle(t("Bibel", "Bible"))
                }
            }
            .background(AppBackground())
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button(t("Fertig", "Done")) { dismiss() } } }
        }
    }

    private func row(_ i: Int, _ en: Bool) -> some View {
        Button { book = i } label: {
            HStack {
                Text(BookNames.name(i, en: en)).foregroundStyle(Theme.text)
                Spacer()
                if i == state.book { Image(systemName: "checkmark").foregroundStyle(Theme.gold) }
            }
        }
    }
}

struct BibleSearch: View {
    let translation: String
    private var source: String { Tr.offline.contains(translation) ? translation : "de" }
    @EnvironmentObject var state: AppState
    @EnvironmentObject var bible: BibleStore
    @Environment(\.dismiss) private var dismiss
    @AppStorage("lang") private var lang = "de"
    @State private var query = ""

    var body: some View {
        let en = Tr.en(translation)
        let t = Loc(lang)
        NavigationStack {
            List(bible.search(source, query)) { hit in
                Button {
                    state.book = hit.book; state.chapter = hit.chapter; state.highlight = hit.verse
                    dismiss()
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(BookNames.name(hit.book, en: en)) \(hit.chapter)\(en ? ":" : ",")\(VerseMap.label(source, hit.book, hit.chapter, hit.verse))")
                            .font(.caption.weight(.semibold)).foregroundStyle(Theme.gold)
                        Text(hit.text).font(.system(.body, design: .serif)).foregroundStyle(Theme.text).lineLimit(3)
                    }
                }
            }
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always),
                        prompt: t("Wort oder Stelle, z. B. Hirte oder Johannes 3,16", "Word or verse, e.g. shepherd or John 3:16"))
            .onSubmit(of: .search) { hideKeyboard() }
            .scrollDismissesKeyboard(.immediately)
            .overlay {
                if query.trimmingCharacters(in: .whitespaces).count < 2 {
                    VStack(spacing: 10) {
                        Image(systemName: "magnifyingglass").font(.app(size: 34)).foregroundStyle(Theme.gold)
                        Text(t("Suche nach Wörtern (z. B. „Liebe Geduld“) oder springe direkt zu einer Stelle („Psalm 23“, „Joh 3,16“).",
                               "Search for words (e.g. \"love patience\") or jump to a passage (\"Psalm 23\", \"John 3:16\")."))
                            .font(.app(size: 14)).foregroundStyle(Theme.muted).multilineTextAlignment(.center).padding(.horizontal, 30)
                    }
                    .onTapGesture { hideKeyboard() }
                } else if bible.search(source, query).isEmpty {
                    Text(t("Nichts gefunden", "Nothing found")).foregroundStyle(Theme.muted)
                }
            }
            .onDisappear { hideKeyboard() }
            .navigationTitle(t("Suchen", "Search"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button(t("Fertig", "Done")) { hideKeyboard(); dismiss() } } }
            .keyboardDone()
        }
    }
}

/// Zeigt die Lutherbibel 2017 über bibleserver.com (offiziell lizenziert) innerhalb der App.
/// Ab 1.3: öffnet nie mehr die Bibleserver-App, alles bleibt in Tagesvers.
struct OnlineBibleView: UIViewRepresentable {
    let url: URL

    final class Coordinator: NSObject, WKNavigationDelegate {
        var lastURL: URL?

        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let u = action.request.url, let scheme = u.scheme?.lowercased() else {
                decisionHandler(.cancel); return
            }
            // Keine fremden App-Links (z. B. bibleserver://, App Store) öffnen
            guard scheme == "https" || scheme == "http" || scheme == "about" || scheme == "blob" || scheme == "data" else {
                decisionHandler(.cancel); return
            }
            // Laden, aber NICHT als Universal Link an die Bibleserver-App weitergeben
            let noAppLink = WKNavigationActionPolicy(rawValue: WKNavigationActionPolicy.allow.rawValue + 2) ?? .allow
            decisionHandler(noAppLink)
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            // App-Werbebanner und Cookie-Leisten ausblenden, damit nur der Text bleibt
            let js = """
            (function(){
              var css = '[class*="app-banner"],[class*="appbanner"],[id*="app-banner"],[class*="smartbanner"],[class*="download-app"],[class*="cookie"],[id*="cookie"],header,footer,nav,aside,[role="banner"],[role="contentinfo"],[class*="advert"],[class*="promo"],[class*="newsletter"]{display:none !important} html,body{overflow:auto !important;position:static !important} body{background:transparent !important}';
              var st = document.createElement('style'); st.innerHTML = css; document.head.appendChild(st);
            })();
            """
            webView.evaluateJavaScript(js, completionHandler: nil)
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        let v = WKWebView(frame: .zero, configuration: config)
        v.navigationDelegate = context.coordinator
        v.allowsLinkPreview = false
        v.isOpaque = false
        v.backgroundColor = .clear
        context.coordinator.lastURL = url
        v.load(URLRequest(url: url))
        return v
    }

    func updateUIView(_ v: WKWebView, context: Context) {
        guard context.coordinator.lastURL != url else { return }
        context.coordinator.lastURL = url
        v.load(URLRequest(url: url))
    }
}
