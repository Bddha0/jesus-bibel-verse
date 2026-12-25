import SwiftUI
import UIKit
import WebKit

// MARK: - Arche-Freunde: Pflegespiel mit 50 Freunden
// Das Spiel steckt in Resources/arche.js, Tierstimmen und Vorschaubilder in arche-daten.js. Beides ist auf allen Geräten dasselbe. Der Stand liegt nur auf dem iPhone.

struct ArcheView: View {
    @AppStorage("lang") private var lang = "de"
    @ObservedObject private var tones = TonePlayer.shared
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        GeometryReader { geo in
            ArcheWeb(lang: lang == "de" ? "de" : "en", light: scheme == .light, calm: tones.playing)
                .id(lang + (scheme == .light ? "l" : "d"))
                .padding(.horizontal, 8)
                .padding(.top, 4)
                // Platz für die schwebende Leiste, falls er nicht schon frei ist
                .padding(.bottom, max(6, (tones.shown ? 180 : 114) - geo.safeAreaInsets.bottom))
        }
        .background(AppBackground())
        // Beim Schreiben schiebt die Webansicht das Feld selbst über die Tastatur
        .ignoresSafeArea(.keyboard)
        .toolbar(.hidden, for: .navigationBar)
    }
}

struct ArcheWeb: UIViewRepresentable {
    let lang: String
    let light: Bool
    /// Läuft schon ein Ton der App, schweigt die Umgebung im Spiel
    let calm: Bool
    static let key = "arche.state"

    final class Coordinator: NSObject, WKScriptMessageHandler, WKNavigationDelegate {
        var page: () -> String = { "" }

        // iOS räumt Webseiten im Hintergrund manchmal weg: dann mit dem gespeicherten Stand neu laden
        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            webView.loadHTMLString(page(), baseURL: nil)
        }

        func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
            guard let m = message.body as? [String: Any], let type = m["type"] as? String else { return }
            switch type {
            case "save":
                if let s = m["data"] as? String { UserDefaults.standard.set(s, forKey: ArcheWeb.key) }
            case "win":
                GameStore.shared.win(m["n"] as? Int ?? 1)
            case "haptic":
                let kind = m["data"] as? String ?? "light"
                if kind == "success" { UINotificationFeedbackGenerator().notificationOccurred(.success) }
                else { UIImpactFeedbackGenerator(style: kind == "heavy" ? .heavy : .light).impactOccurred() }
            default: break
            }
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.userContentController.add(context.coordinator, name: "arche")
        let v = WKWebView(frame: .zero, configuration: config)
        v.isOpaque = false
        v.backgroundColor = .clear
        v.scrollView.backgroundColor = .clear
        v.scrollView.bounces = false
        v.scrollView.contentInsetAdjustmentBehavior = .never
        context.coordinator.page = { page }
        v.navigationDelegate = context.coordinator
        v.loadHTMLString(page, baseURL: nil)
        return v
    }

    func updateUIView(_ v: WKWebView, context: Context) {
        v.evaluateJavaScript("window.spiel && spiel.calm(\(calm))", completionHandler: nil)
    }

    static func dismantleUIView(_ v: WKWebView, coordinator: Coordinator) {
        v.configuration.userContentController.removeScriptMessageHandler(forName: "arche")
    }

    /// Text sicher als JavaScript-Zeichenkette
    private static func quoted(_ s: String) -> String {
        guard let d = try? JSONSerialization.data(withJSONObject: [s]), let a = String(data: d, encoding: .utf8) else { return "null" }
        return String(a.dropFirst().dropLast()).replacingOccurrences(of: "<", with: "\\u003C")
    }

    private var page: String {
        func script(_ name: String) -> String {
            guard let url = Bundle.main.url(forResource: name, withExtension: "js") else { return "" }
            return (try? String(contentsOf: url, encoding: .utf8)) ?? ""
        }
        let js = script("arche"), daten = script("arche-daten")
        guard !js.isEmpty else { return "" }
        let saved = UserDefaults.standard.string(forKey: Self.key).map { Self.quoted($0) } ?? "null"
        // Senfkörner für Spiele: höchstens 10 am Tag, wie bei allen anderen Spielen
        let used = GameStore.shared.gamePointsToday
        return """
        <!DOCTYPE html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no">
        <style>html,body{margin:0;height:100%;background:transparent;overflow:hidden}#a{height:100%}</style></head><body><div id="a"></div>
        <script>\(daten)</script>
        <script>\(js)</script>
        <script>
        var used = \(used);
        function post(m) { window.webkit.messageHandlers.arche.postMessage(m); }
        window.spiel = Arche.mount(document.getElementById("a"), { lang: "\(lang)", light: \(light), fill: true, calm: \(calm),
          load: function () { return \(saved); },
          save: function (s) { post({ type: "save", data: s }); },
          win: function (n) { post({ type: "win", n: n }); var ok = used < 10; used += n; return ok; },
          haptic: function (k) { post({ type: "haptic", data: k }); } });
        </script></body></html>
        """
    }
}
