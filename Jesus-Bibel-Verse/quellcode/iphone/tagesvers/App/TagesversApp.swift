import SwiftUI
import UIKit

enum AppTab: Hashable, CaseIterable { case heute, bibel, kalender, beten, wachsen, ki, toene, tier, mehr, koran, gebet, weg }

/// Unterseiten der Einstellungen. Der Weg dorthin bleibt gemerkt: Ändert man Farbe oder Schrift, baut sich die App neu auf
/// und man ist trotzdem noch auf derselben Seite. Zurück führt in die Einstellungen.
enum SettingsRoute: Hashable { case voice, appearance, rewards, widgets, studio, wallpaper, frequency, sayings, keys }

/// Gemeinsamer Zustand: welcher Tab offen ist und wo die Bibel aufgeschlagen ist.
final class AppState: ObservableObject {
    @Published var tab: AppTab = AppTab.allCases.first { "\($0)" == UserDefaults.standard.string(forKey: "probe.tab") } ?? .heute
    @Published var settingsPath: [SettingsRoute] = UserDefaults.standard.bool(forKey: "probe.look") ? [.appearance] : UserDefaults.standard.bool(forKey: "probe.voice") ? [.voice] : []
    /// Von wo die Bibel-KI geöffnet wurde – dorthin führt „Zurück“
    @Published private(set) var kiFrom: AppTab = .mehr
    func openKI() { if tab != .ki { kiFrom = tab }; tab = .ki }
    @Published var book: Int = 19
    @Published var chapter: Int = 23
    @Published var highlight: Int? = 1

    func open(_ verse: DailyVerse) {
        book = verse.b
        chapter = verse.c
        highlight = VerseMap.row(UserDefaults.standard.string(forKey: "translation") ?? "de", verse.b, verse.c, verse.v)
        tab = .bibel
    }
}

@main
struct TagesversApp: App {
    @UIApplicationDelegateAdaptor(Turn.self) private var turn
    @StateObject private var state = AppState()
    @StateObject private var bible = BibleStore()
    @AppStorage("appearance") private var appearance = "dark"

    init() {
        // Erster Start: Sprache der App = Systemsprache (Deutsch, sonst Englisch). Später in der App änderbar.
        let d = UserDefaults.standard
        if d.string(forKey: "lang") == nil {
            let sys = (Locale.preferredLanguages.first ?? "en").lowercased()
            let l = sys.hasPrefix("de") ? "de" : "en"
            d.set(l, forKey: "lang")
            if d.string(forKey: "translation") == nil { d.set(l == "en" ? "en" : "de", forKey: "translation") }
        }
        UpdateChecker.registerBackground()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(state)
                .environmentObject(bible)
                .preferredColorScheme(appearance == "dark" ? .dark : appearance == "light" ? .light : nil)
                .tint(Theme.gold)
        }
    }
}

struct RootView: View {
    @EnvironmentObject var state: AppState
    @AppStorage("faith") private var faithKey = "christ"
    private var game: GameStore { faithKey == "islam" ? GameStore.islam : GameStore.christ }
    @ObservedObject private var christGame = GameStore.christ
    @ObservedObject private var islamGame = GameStore.islam
    @AppStorage("accentTheme") private var accent = "gold"
    @AppStorage("faith") private var faith = "christ"
    @AppStorage("lang") private var lang = "de"
    @AppStorage("onboarded") private var onboarded = false
    @AppStorage("ui.font") private var uiFont = "system"
    @AppStorage("ui.size") private var uiSize = 0
    @AppStorage("ui.bold") private var uiBold = false
    @AppStorage("ui.italic") private var uiItalic = false
    @AppStorage("ui.glass") private var uiGlass = true
    @AppStorage("ki.icon") private var kiIcon = true
    @State private var kiOpen = false
    @ObservedObject private var tones = TonePlayer.shared
    @Environment(\.verticalSizeClass) private var hoch
    /// Garten im Querformat: ohne Leiste, damit das Spiel den Bildschirm füllt
    private var gartenQuer: Bool { state.tab == .tier && hoch == .compact }
    private var mini: Bool { tones.shown && state.tab != .toene && state.tab != .ki }
    private var styleKey: String { "\(uiFont)\(uiSize)\(uiBold)\(uiItalic)\(uiGlass)" }
    @Environment(\.scenePhase) private var phase

    var body: some View {
        ZStack(alignment: .bottom) {
            AppBackground()
            Group {
                switch state.tab {
                case .heute: NavigationStack { HomeView().keyboardDone() }
                case .bibel: NavigationStack { BibleView().keyboardDone() }
                case .kalender: NavigationStack { CalendarView(asTab: true).keyboardDone() }
                case .beten: NavigationStack { PrayerView().keyboardDone() }
                case .wachsen: NavigationStack { GrowView().keyboardDone() }
                case .ki: NavigationStack {
                    ChatView(model: ChatModel.shared, inTab: true)
                        .toolbar {
                            ToolbarItem(placement: .topBarLeading) {
                                Button { state.tab = state.kiFrom } label: {
                                    HStack(spacing: 4) { Image(systemName: "chevron.left"); Text(lang == "de" ? "Zurück" : "Back") }
                                }
                            }
                        }
                }
                case .koran, .gebet, .weg: NavigationStack { HomeView().keyboardDone() }
                case .toene: NavigationStack { TonesView() }
                case .tier: NavigationStack { GartenView() }
                case .mehr: NavigationStack(path: $state.settingsPath) { SettingsView().keyboardDone() }
                }
            }
            // Platz für die schwebende Leiste unten – damit Knöpfe (z. B. Quiz-Auflösung) nie verdeckt sind
            .safeAreaInset(edge: .bottom) { Color.clear.frame(height: state.tab == .ki || gartenQuer ? 0 : mini ? 142 : 76) }
            .id(accent + faith + lang + styleKey)
            VStack(spacing: 8) {
                if mini { MiniTonePlayer { tones.big = true }.transition(.move(edge: .bottom).combined(with: .opacity)) }
                FloatingTabBar(tab: Binding(get: { state.tab }, set: { if $0 == .ki { state.openKI() } else { state.tab = $0 } })) { if state.tab == .mehr { state.settingsPath = [] } }
            }
                .fullScreenCover(isPresented: $tones.big) { TonePlayerFull() }
                .padding(.horizontal, 12)
                .padding(.bottom, 6)
                .opacity(gartenQuer ? 0 : 1)
                .allowsHitTesting(!gartenQuer)
                .accessibilityHidden(gartenQuer)
                .id("tab-" + accent + faith + lang + styleKey)
            if kiIcon && state.tab != .ki && state.tab != .toene && state.tab != .tier && onboarded {
                KIFab(open: $kiOpen)
                    .ignoresSafeArea(.keyboard)
                    .transition(.opacity)
                    .zIndex(5)
            }
            if let r = game.levelUp {
                LevelUpOverlay(rank: r) { withAnimation { game.levelUp = nil } }
                    .transition(.opacity)
                    .zIndex(10)
            }
        }
        .tint(Theme.gold)
        .environment(\.layoutDirection, .leftToRight)
        .ignoresSafeArea(.keyboard)
        .fullScreenCover(isPresented: Binding(get: { !onboarded }, set: { _ in })) {
            OnboardingView { onboarded = true }
        }
        // Widget angetippt → passende Seite
        .onOpenURL { url in
            guard url.scheme == "jbv" else { return }
            switch url.host {
            case "kalender": state.tab = .kalender
            case "wachsen": state.tab = .wachsen
            case "bibel": state.tab = .bibel
            case "toene": state.tab = .toene
            case "kerzen": state.tab = .wachsen
            default: state.tab = .heute
            }
        }
        .onChange(of: state.tab) { _, _ in hideKeyboard() }
        .sheet(isPresented: $kiOpen) {
            NavigationStack {
                ChatView(model: ChatModel.shared)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button(lang == "de" ? "Fertig" : "Done") { kiOpen = false }
                        }
                    }
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
        .onChange(of: lang) { _, l in
            // Sprache gewechselt: Bibel automatisch passend umstellen
            let d = UserDefaults.standard
            let tr = d.string(forKey: "translation") ?? "de"
            if l == "en" && !Tr.en(tr) { d.set("en", forKey: "translation") }
            if l == "de" && Tr.en(tr) { d.set("de", forKey: "translation") }
        }
        .onAppear {
            // Nur noch christlich, nur Deutsch/Englisch
            if faith != "christ" { faith = "christ" }
            if lang != "de" && lang != "en" { lang = "de" }
            if lang == "en" && UserDefaults.standard.string(forKey: "translation") == nil { UserDefaults.standard.set("en", forKey: "translation") }
            dailyOpen()
        }
        .task {
            // Beim Start und danach alle 30 Minuten nach einer neuen Version sehen
            while !Task.isCancelled {
                await UpdateChecker.shared.check(auto: true)
                try? await Task.sleep(for: .seconds(1800))
            }
        }
        .onChange(of: phase) { _, p in
            if p == .active { dailyOpen(); WidgetSync.push(all: true); Task { await UpdateChecker.shared.check(auto: true) } }
            if p == .background { WidgetSync.push(); UpdateChecker.scheduleBackground() }
        }
    }

    /// +5 Senfkörner fürs tägliche Öffnen
    private func dailyOpen() {
        game.award(5, once: "open.\(DayKey.of(Date()))")
        game.checkStreakBadge()
    }
}


// MARK: - Tastatur schließen

func hideKeyboard() {
    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
}

extension View {
    /// „Fertig“-Knopf über der Tastatur und Wischen schließt die Tastatur.
    func keyboardDone() -> some View {
        self
            .scrollDismissesKeyboard(.immediately)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button { hideKeyboard() } label: {
                        Label((UserDefaults.standard.string(forKey: "lang") ?? "de") == "de" ? "Fertig" : "Done", systemImage: "keyboard.chevron.compact.down")
                    }
                }
            }
    }
}
