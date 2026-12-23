import SwiftUI

/// Spenden: nur ein Link nach außen. Bezahldaten werden nie in der App eingegeben. Ohne Link bleibt der Punkt unsichtbar.
enum Donate {
    static let link = "https://ko-fi.com/jesusbibel"
    static var url: URL? { link.hasPrefix("https://") ? URL(string: link) : nil }
}

struct DonateView: View {
    let url: URL
    @AppStorage("lang") private var lang = "de"
    @Environment(\.openURL) private var openURL
    private func t(_ de: String, _ en: String) -> String { lang == "en" ? en : de }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("☕").font(.system(size: 52)).padding(.top, 28)
                Text(t("Kauf mir einen Kaffee", "Buy me a coffee"))
                    .font(.app(size: 26, weight: .bold)).foregroundStyle(Theme.text)
                Text(t("Die App ist kostenlos und bleibt es. Wenn sie dir guttut und du etwas geben möchtest: danke von Herzen.",
                       "The app is free and stays free. If you like it and want to give something, thank you from the heart."))
                    .font(.app(size: 15)).foregroundStyle(Theme.muted)
                Text(t("Es öffnet sich eine sichere Bezahlseite in deinem Browser. Dort wählst du den Betrag und wie du bezahlen möchtest. Die App sieht deine Bezahldaten nie.",
                       "A secure payment page opens in your browser. There you choose the amount and how you want to pay. The app never sees your payment details."))
                    .font(.app(size: 13)).foregroundStyle(Theme.muted)
                Button { openURL(url) } label: { Text(t("Weiter zur Bezahlseite", "Continue to payment page")) }
                    .buttonStyle(PrimaryButtonStyle())
                Text(t("Freiwillige Unterstützung für ein privates Projekt. Keine gemeinnützige Organisation, deshalb gibt es keine Spendenquittung.",
                       "Voluntary support for a private project. Not a charity, so there is no donation receipt."))
                    .font(.app(size: 11)).foregroundStyle(Theme.muted.opacity(0.8))
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 24)
        }
        .background(AppBackground())
        .presentationDetents([.medium, .large])
    }
}
