import SwiftUI
import WidgetKit

/// Gibt Rang, Aufgaben und Kerzen an die Widgets weiter, sobald sich etwas ändert
enum WidgetSync {
    private static var waiting = false
    static func soon() {
        guard !waiting else { return }
        waiting = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { waiting = false; push() }
    }
    static func push(all: Bool = false) {
        let d = UserDefaults.standard, g = GameStore.christ, old = Bridge.load() ?? AppData()
        mergeCandles(old.candles)
        var v = AppData()
        v.level = g.level; v.xp = g.xp; v.progress = g.progress; v.streak = g.streak; v.streakDay = g.activeDays.max() ?? ""
        v.candles = d.integer(forKey: "game.candles")
        v.doneDay = Bridge.day(Date())
        v.done = GrowTasks.decode(d.string(forKey: "doneTasks") ?? "{}")[v.doneDay] ?? []
        if all { LocalLink.restart() }
        Bridge.save(v)
        if all { WidgetCenter.shared.reloadAllTimelines() }
        else { for k in ["RangWidget", "AufgabenWidget", "KerzenWidget"] { WidgetCenter.shared.reloadTimelines(ofKind: k) } }
    }
    /// Im Widget angezündete Kerzen übernehmen, je 10 gibt es wie im Spiel einen Gewinn
    private static func mergeCandles(_ n: Int) {
        let d = UserDefaults.standard, mine = d.integer(forKey: "game.candles")
        guard n > mine else { return }
        d.set(n, forKey: "game.candles")
        for _ in 0..<min(10, n / 10 - mine / 10) { GameStore.shared.win() }
    }
}
