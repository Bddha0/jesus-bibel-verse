import SwiftUI
import UIKit
import UserNotifications
import BackgroundTasks

/// Prüft über GitHub Releases, ob es eine neue Version gibt.
final class UpdateChecker: ObservableObject {
    static let shared = UpdateChecker()

    static let repo = "Bddha0/jesus-bibel-verse"
    /// Neuestes Release direkt von GitHub (ohne SideStore)
    static let apiURL = URL(string: "https://api.github.com/repos/\(repo)/releases/latest")!
    static let releasesURL = URL(string: "https://github.com/\(repo)/releases/latest")!

    /// Zuletzt gefundene Version – bleibt gespeichert, damit der Hinweis auch zwischen zwei Abfragen da ist
    @Published var latest: String? = UserDefaults.standard.string(forKey: "upd.latest")
    @Published var notes: String = ""
    @Published var ipaURL: URL? = nil
    @Published var checking = false
    @Published var lastError = false
    /// GitHub erlaubt je Internetanschluss nur 60 Abfragen in der Stunde – bis dahin Pause
    @Published var pausedUntil: Date? = nil

    var current: String { Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0" }

    var hasUpdate: Bool {
        guard let l = latest else { return false }
        return l.compare(current, options: .numeric) == .orderedDescending
    }

    @MainActor
    func check(auto: Bool = false) async {
        // Von selbst höchstens alle 3 Stunden fragen
        let last = UserDefaults.standard.double(forKey: "upd.askedAt"), now = Date().timeIntervalSince1970
        if auto && now >= last && now - last < 3 * 3600 { return }
        UserDefaults.standard.set(now, forKey: "upd.askedAt")
        checking = true
        lastError = false
        pausedUntil = nil
        defer { checking = false }
        var req = URLRequest(url: UpdateChecker.apiURL)
        req.cachePolicy = .reloadIgnoringLocalCacheData
        req.timeoutInterval = 15
        req.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        let answer = try? await URLSession.shared.data(for: req)
        if let http = answer?.1 as? HTTPURLResponse, http.statusCode == 403 || http.statusCode == 429 {
            let reset = Double(http.value(forHTTPHeaderField: "x-ratelimit-reset") ?? "") ?? (now + 3600)
            pausedUntil = Date(timeIntervalSince1970: reset + 60)
            return
        }
        guard let result = answer,
              let json = try? JSONSerialization.jsonObject(with: result.0) as? [String: Any],
              let tag = json["tag_name"] as? String else {
            lastError = true
            return
        }
        latest = tag.hasPrefix("v") ? String(tag.dropFirst()) : tag
        UserDefaults.standard.set(latest, forKey: "upd.latest")
        notes = (json["body"] as? String ?? "")
            .replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            .replacingOccurrences(of: "(?m)^#+ *|\\*\\*|^>.*$", with: "", options: .regularExpression)
            .replacingOccurrences(of: "\n{2,}", with: "\n", options: .regularExpression)
            .replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if let assets = json["assets"] as? [[String: Any]],
           let ipa = assets.first(where: { ($0["name"] as? String ?? "").hasSuffix(".ipa") }),
           let s = ipa["browser_download_url"] as? String {
            ipaURL = URL(string: s)
        }
        notifyIfNew()
    }

    // MARK: Mitteilung „Neue Version verfügbar“

    static let bgID = "jbv.update-check"

    /// Einmal je neuer Version eine Mitteilung zeigen
    func notifyIfNew() {
        guard hasUpdate, let v = latest else { return }
        let d = UserDefaults.standard
        guard d.string(forKey: "upd.notified") != v else { return }
        let en = (d.string(forKey: "lang") ?? "de") != "de"
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            guard granted else { return }
            let c = UNMutableNotificationContent()
            c.title = en ? "New version \(v) available" : "Neue Version \(v) verfügbar"
            c.body = en ? "Jesus – Bible & Verses \(v) is ready. Tap to download, then install with Sideloadly."
                        : "Jesus – Bibel & Verse \(v) ist fertig. Antippen zum Herunterladen, dann mit Sideloadly installieren."
            c.sound = .default
            c.userInfo = ["update": v]
            center.add(UNNotificationRequest(identifier: "update-\(v)", content: c, trigger: nil))
            DispatchQueue.main.async { d.set(v, forKey: "upd.notified") }
        }
    }

    /// Hintergrund-Prüfung (iOS entscheidet, wann genau – meist alle paar Stunden)
    static func registerBackground() {
        BGTaskScheduler.shared.register(forTaskWithIdentifier: bgID, using: nil) { task in
            scheduleBackground()
            let work = Task { await UpdateChecker.shared.check(auto: true); task.setTaskCompleted(success: true) }
            task.expirationHandler = { work.cancel() }
        }
    }

    static func scheduleBackground() {
        let r = BGAppRefreshTaskRequest(identifier: bgID)
        r.earliestBeginDate = Date(timeIntervalSinceNow: 2 * 3600)
        try? BGTaskScheduler.shared.submit(r)
    }

    /// Öffnet die Release-Seite mit der IPA zum Herunterladen (für Sideloadly).
    func openDownload() {
        UIApplication.shared.open(UpdateChecker.releasesURL)
    }

    // Alte Namen, damit bestehende Knöpfe weiter funktionieren
    func openInSideStore() { openDownload() }
    func addSourceToSideStore() { openDownload() }
}

/// Kleiner Hinweis, wenn eine neue Version bereitsteht.
struct UpdateBanner: View {
    @ObservedObject private var updater = UpdateChecker.shared
    @AppStorage("lang") private var lang = "de"

    var body: some View {
        let t = Loc(lang)
        if updater.hasUpdate, let v = updater.latest {
            Button { updater.openInSideStore() } label: {
                HStack(spacing: 12) {
                    Image(systemName: "arrow.down.circle.fill").font(.app(size: 24)).foregroundStyle(Theme.gold)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(t("Neue Version \(v) verfügbar", "New version \(v) available"))
                            .font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.text)
                        Text(t("Antippen zum Herunterladen – dann mit Sideloadly installieren", "Tap to download – then install with Sideloadly"))
                            .font(.app(size: 12)).foregroundStyle(Theme.muted)
                    }
                    Spacer()
                }
                .padding(14)
                .card(Theme.goldSoft, stroke: Theme.gold.opacity(0.35), radius: 20)
            }
            .buttonStyle(.plain)
        }
    }
}
