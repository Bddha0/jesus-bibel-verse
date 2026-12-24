import Foundation

/// Lesezeit: Wer wirklich liest und umblättert, bekommt alle 5 Minuten still ein paar Senfkörner
final class ReadClock {
    static let shared = ReadClock()
    private var turned = false, last = Date.distantPast, run = 0, part = 0, key = ""
    private let d = UserDefaults.standard

    func page(_ k: String) { if k != key { turned = !key.isEmpty; key = k }; last = Date() }
    func touched() { last = Date() }

    /// Jede Minute aufrufen, solange die Bibel offen ist
    func minute() {
        let now = Date(), idle = now.timeIntervalSince(last)
        if idle > 1800 { run = 0; part = 0 }
        guard idle < 720 else { return }                          // liegt nur offen da
        let k = "read.min." + DayKey.of(now), today = d.integer(forKey: k)
        guard run < 300, today < 480 else { return }              // 5 Stunden am Stück, 8 Stunden am Tag
        run += 1; part += 1; d.set(today + 1, forKey: k)
        if part >= 5, turned { part = 0; turned = false; GameStore.shared.award(3) }
    }
}
