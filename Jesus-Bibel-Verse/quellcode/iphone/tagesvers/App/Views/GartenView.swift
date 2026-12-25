import SwiftUI
import UIKit
import WebKit

// MARK: - Senfkorn-Garten: kleines Pflanzspiel
// Das Spiel steckt in Resources/garten.js, auf allen Geräten dieselbe Datei. Der Stand liegt nur auf dem iPhone. Der Stand des früheren Tierspiels bleibt unter „arche.state“ liegen.

struct GartenView: View {
    @AppStorage("lang") private var lang = "de"
    @ObservedObject private var tones = TonePlayer.shared
    @Environment(\.verticalSizeClass) private var hoch
    /// Handy quer gehalten: Der Garten füllt den Bildschirm, die Leiste unten ist weg
    private var quer: Bool { hoch == .compact }

    var body: some View {
        GeometryReader { geo in
            GartenWeb(lang: lang == "de" ? "de" : "en")
                .id(lang)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .padding(.horizontal, 8)
                .padding(.top, 4)
                // Platz für die schwebende Leiste, falls er nicht schon frei ist
                .padding(.bottom, quer ? 2 : max(6, (tones.shown ? 180 : 114) - geo.safeAreaInsets.bottom))
        }
        .background(AppBackground())
        // Beim Schreiben schiebt die Webansicht das Feld selbst über die Tastatur
        .ignoresSafeArea(.keyboard)
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { Turn.base = .allButUpsideDown; Turn.set(.allButUpsideDown) }
        .onDisappear { Turn.base = .portrait; Turn.set(.portrait, force: true) }
    }
}

struct GartenWeb: UIViewRepresentable {
    let lang: String
    static let key = "garten.state"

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
                if let s = m["data"] as? String { UserDefaults.standard.set(s, forKey: GartenWeb.key) }
            case "win":
                GameStore.shared.winGarden()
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
        config.userContentController.add(context.coordinator, name: "garten")
        let v = WKWebView(frame: .zero, configuration: config)
        v.isOpaque = false
        v.backgroundColor = .clear
        v.scrollView.backgroundColor = .clear
        v.scrollView.bounces = false
        v.scrollView.isScrollEnabled = false // die Seite selbst steht fest, nur die Listen im Spiel scrollen
        v.scrollView.contentInsetAdjustmentBehavior = .never
        context.coordinator.page = { page }
        v.navigationDelegate = context.coordinator
        v.loadHTMLString(page, baseURL: nil)
        return v
    }

    func updateUIView(_ v: WKWebView, context: Context) {}

    static func dismantleUIView(_ v: WKWebView, coordinator: Coordinator) {
        v.configuration.userContentController.removeScriptMessageHandler(forName: "garten")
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
        let js = script("garten")
        guard !js.isEmpty else { return "" }
        let saved = UserDefaults.standard.string(forKey: Self.key).map { Self.quoted($0) } ?? "null"
        // Eigener Topf: 1 Senfkorn je Ernte, höchstens 30 am Tag
        let used = GameStore.shared.gardenPointsToday
        return """
        <!DOCTYPE html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no">
        <style>html,body{margin:0;height:100%;background:transparent;overflow:hidden}#a{height:100%}</style></head><body><div id="a"></div>
        <script>\(js)</script>
        <script>
        var used = \(used);
        function post(m) { window.webkit.messageHandlers.garten.postMessage(m); }
        window.spiel = Garten.mount(document.getElementById("a"), { lang: "\(lang)",
          load: function () { return \(saved); },
          save: function (s) { post({ type: "save", data: s }); },
          win: function (n) { post({ type: "win", n: n }); var ok = used < \(GameStore.gardenLimit); used += 1; return ok; },
          haptic: function (k) { post({ type: "haptic", data: k }); } });
        </script></body></html>
        """
    }
}
