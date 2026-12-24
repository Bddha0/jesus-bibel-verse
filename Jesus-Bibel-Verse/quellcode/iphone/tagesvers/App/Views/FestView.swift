import SwiftUI

// MARK: - Feste: ein kleines bewegtes Bild oben auf der Startseite

enum Fest: String {
    case advent, xmas, newyear, good, easter, pentecost

    static func today(_ d: Date = Date()) -> Fest? {
        if let t = UserDefaults.standard.string(forKey: "probe.fest") { return Fest(rawValue: t) }
        let cal = Calendar.current, c = cal.dateComponents([.year, .month, .day, .weekday], from: d)
        let md = (c.month ?? 1) * 100 + (c.day ?? 1), y = c.year ?? 2026
        if md == 1231 || md <= 102 { return .newyear }
        if md >= 1224 || md <= 106 { return .xmas }
        if let x = cal.date(from: DateComponents(year: y, month: 12, day: 25)) {
            let wd = cal.component(.weekday, from: x) - 1
            if let a1 = cal.date(byAdding: .day, value: -(wd == 0 ? 7 : wd) - 21, to: x), cal.startOfDay(for: d) >= a1 { return .advent }
        }
        let n = cal.dateComponents([.day], from: cal.startOfDay(for: ChurchCalendar.easter(year: y)), to: cal.startOfDay(for: d)).day ?? 999
        if n == -2 { return .good }
        if (0...7).contains(n) { return .easter }
        return n == 49 || n == 50 ? .pentecost : nil
    }
    func title(_ en: Bool) -> String {
        switch self {
        case .advent: return en ? "Blessed Advent" : "Gesegneten Advent"
        case .xmas: return en ? "Merry Christmas!" : "Frohe Weihnachten!"
        case .newyear: return en ? "Happy New Year!" : "Frohes neues Jahr!"
        case .good: return en ? "Good Friday" : "Karfreitag"
        case .easter: return en ? "Happy Easter!" : "Frohe Ostern!"
        case .pentecost: return en ? "Blessed Pentecost!" : "Frohe Pfingsten!"
        }
    }
    func text(_ en: Bool) -> String {
        switch self {
        case .advent: return en ? "The light is drawing near." : "Das Licht kommt näher."
        case .xmas: return en ? "Christ the Saviour is born. Thank you for being here." : "Christ, der Retter, ist da. Danke, dass du dabei bist."
        case .newyear: return en ? "God walks with you. Every day." : "Gott geht mit dir. Jeden Tag."
        case .good: return en ? "He loved you to the very end." : "Er hat dich bis zum Ende geliebt."
        case .easter: return en ? "He is risen. He is risen indeed!" : "Er ist auferstanden. Er ist wahrhaftig auferstanden!"
        case .pentecost: return en ? "The Spirit of God gives you courage." : "Der Geist Gottes schenkt dir Mut."
        }
    }
    var colors: [String] {
        switch self {
        case .advent: return ["#1a1f4a", "#5a3a6a"]
        case .xmas: return ["#0b1538", "#2c4a80"]
        case .newyear: return ["#070a1e", "#2a1e4a"]
        case .good: return ["#1a1420", "#5a2e2a"]
        case .easter: return ["#3a5a9a", "#ffc27a"]
        case .pentecost: return ["#5a2030", "#ff9a4a"]
        }
    }
    /// Farben für den Lichtring um die Dynamic Island
    var ring: [Color] {
        switch self {
        case .advent: return [.purple, Theme.gold, .purple]
        case .xmas: return [.red, Theme.gold, .green, Theme.gold, .red]
        case .newyear: return [.pink, .yellow, .cyan, .purple, .pink]
        case .good: return [Color(hexString: "#7a2a2a"), Color(hexString: "#c8563a"), Color(hexString: "#7a2a2a")]
        case .easter: return [.yellow, .white, .mint, .yellow]
        case .pentecost: return [.red, .orange, .yellow, .red]
        }
    }
}

struct FestCard: View {
    let fest: Fest
    @AppStorage("lang") private var lang = "de"
    @Environment(\.accessibilityReduceMotion) private var reduce
    var body: some View {
        let en = lang != "de"
        ZStack(alignment: .leading) {
            TimelineView(.animation(minimumInterval: 1.0 / 25, paused: reduce)) { ctx in
                Canvas { c, s in FestPainter(w: s.width, h: s.height, t: ctx.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 3600)).draw(c, fest) }
            }
            LinearGradient(colors: [Color.black.opacity(0.6), Color.black.opacity(0)], startPoint: .leading, endPoint: .init(x: 0.62, y: 0.5))
            VStack(alignment: .leading, spacing: 6) {
                Text(fest.title(en)).font(.app(size: 24, weight: .semibold, design: .serif))
                Text(fest.text(en)).font(.app(size: 13.5)).opacity(0.95)
            }
            .foregroundStyle(Color.white).shadow(color: .black.opacity(0.5), radius: 5)
            .frame(maxWidth: 195, alignment: .leading).padding(18)
        }
        .frame(height: 178)
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

struct FestPainter {
    let w: Double, h: Double, t: Double
    private func r(_ n: Int) -> Double { let x = sin(Double(n) * 127.1) * 43758.5453; return x - x.rounded(.down) }
    private func dot(_ c: GraphicsContext, _ x: Double, _ y: Double, _ q: Double, _ col: Color, _ a: Double = 1) {
        c.fill(Path(ellipseIn: CGRect(x: x - q, y: y - q, width: 2 * q, height: 2 * q)), with: .color(col.opacity(a)))
    }
    private func glow(_ c: GraphicsContext, _ x: Double, _ y: Double, _ q: Double, _ col: Color, _ a: Double) {
        c.fill(Path(ellipseIn: CGRect(x: x - q, y: y - q, width: 2 * q, height: 2 * q)), with: .radialGradient(Gradient(colors: [col.opacity(a), col.opacity(0)]), center: CGPoint(x: x, y: y), startRadius: 0, endRadius: q))
    }
    private func poly(_ p: [(Double, Double)]) -> Path { var o = Path(); for (i, q) in p.enumerated() { let c = CGPoint(x: q.0, y: q.1); if i == 0 { o.move(to: c) } else { o.addLine(to: c) } }; o.closeSubpath(); return o }
    private func box(_ c: GraphicsContext, _ x: Double, _ y: Double, _ a: Double, _ b: Double, _ col: Color) { c.fill(Path(CGRect(x: x, y: y, width: a, height: b)), with: .color(col)) }
    private func ground(_ c: GraphicsContext, _ k: Double, _ col: Color) {
        var p: [(Double, Double)] = [(0, h)]
        for x in 0...24 { p.append((w * Double(x) / 24, h * (1 - k - 0.07 * sin(Double(x) * 0.55 + k * 20)))) }
        p.append((w, h)); c.fill(poly(p), with: .color(col))
    }

    func draw(_ c: GraphicsContext, _ f: Fest) {
        c.fill(Path(CGRect(x: 0, y: 0, width: w, height: h)), with: .linearGradient(Gradient(colors: f.colors.map { Color(hexString: $0) }), startPoint: .zero, endPoint: CGPoint(x: 0, y: h)))
        if f != .easter && f != .pentecost {
            for i in 0..<60 { dot(c, r(i) * w, r(i + 99) * h * 0.75, h * 0.005 * (1 + r(i + 7)), .white, 0.25 + 0.6 * abs(sin(t * (0.4 + r(i)) + Double(i)))) }
        }
        switch f {
        case .xmas, .advent: krippe(c)
        case .newyear: feuerwerk(c)
        default: huegel(c, f)
        }
    }

    private func krippe(_ c: GraphicsContext) {
        let x = w * 0.78, y = h * 0.27, p = 1 + 0.12 * sin(t * 1.6), light = Color(hexString: "#ffe9a8")
        glow(c, x, y, h * 0.5 * p, light, 0.55)
        for (a, b, dy) in [(h * 0.34 * p, h * 0.014, 0.0), (h * 0.014, h * 0.46 * p, h * 0.1), (h * 0.12, h * 0.012, 0.0)] {
            c.fill(Path(ellipseIn: CGRect(x: x - a, y: y + dy - b, width: 2 * a, height: 2 * b)), with: .color(Color(hexString: "#fff6d8")))
        }
        c.fill(poly([(x, y), (x - h * 0.3, h * 0.86), (x + h * 0.3, h * 0.86)]), with: .color(light.opacity(0.13)))
        ground(c, 0.2, Color(hexString: "#16264e"))
        let s = h * 0.3, by = h * 0.9, dark = Color(hexString: "#3a200e")
        c.fill(poly([(x - s, by - s * 0.75), (x, by - s * 1.35), (x + s, by - s * 0.75), (x + s * 0.82, by - s * 0.75), (x + s * 0.82, by), (x - s * 0.82, by), (x - s * 0.82, by - s * 0.75)]), with: .color(Color(hexString: "#0a0f22")))
        box(c, x - s * 0.62, by - s * 0.7, s * 1.24, s * 0.7, Color(hexString: "#ffc56a"))
        glow(c, x, by - s * 0.3, s * 1.2, Color(hexString: "#ffd98a"), 0.5 + 0.1 * sin(t * 5))
        for (dx, k) in [(-0.36, 0.5), (0.36, 0.44)] {
            dot(c, x + dx * s, by - k * s, s * 0.085, dark)
            c.fill(poly([(x + dx * s, by - k * s), (x + (dx - 0.15) * s, by), (x + (dx + 0.15) * s, by)]), with: .color(dark))
        }
        box(c, x - s * 0.17, by - s * 0.2, s * 0.34, s * 0.1, dark)
        box(c, x - s * 0.12, by - s * 0.12, s * 0.04, s * 0.12, dark); box(c, x + s * 0.08, by - s * 0.12, s * 0.04, s * 0.12, dark)
        ground(c, 0.08, Color(hexString: "#dfe8ff"))
        for i in 0..<70 {
            let q = 0.5 + r(i + 3), v = (r(i) + t * 0.05 * q).truncatingRemainder(dividingBy: 1)
            dot(c, (r(i + 50) * w + sin(t * 0.8 + Double(i)) * h * 0.05 + w).truncatingRemainder(dividingBy: w), v * h * 1.05, h * 0.011 * q, .white, 0.56 * q)
        }
    }

    private func feuerwerk(_ c: GraphicsContext) {
        let cols = ["#ffd36a", "#ff7a9a", "#7ac8ff", "#a8ff9a", "#d9a8ff"].map { Color(hexString: $0) }
        for b in 0..<5 {
            let q = t / 3.2 + Double(b) * 0.37, n = Int(q), f = q - Double(n), s = n * 13 + b * 7
            let x = w * (0.42 + 0.52 * r(s)), y = h * (0.18 + 0.32 * r(s + 1)), rad = h * (0.2 + 0.2 * r(s + 2)), col = cols[s % 5]
            if f < 0.28 { dot(c, x, h - (h - y) * (f / 0.28), h * 0.009, Color(hexString: "#ffe9b0"), 0.9); continue }
            let e = (f - 0.28) / 0.72, o = 1 - pow(1 - e, 3)
            glow(c, x, y, rad * 1.4, col, 0.3 * (1 - e))
            for i in 0..<44 {
                let a = Double(i) * 2.399, d = rad * o * (0.55 + 0.45 * r(i + s))
                dot(c, x + d * cos(a), y + d * sin(a) + h * 0.12 * e * e, h * 0.0085 * (1.2 - e * 0.6), col, (1 - e) * 0.95)
            }
        }
        let k = Color(hexString: "#05060f"), x = w * 0.74
        ground(c, 0.12, k); box(c, x, h * 0.56, h * 0.13, h * 0.4, k)
        c.fill(poly([(x - h * 0.02, h * 0.57), (x + h * 0.065, h * 0.34), (x + h * 0.15, h * 0.57)]), with: .color(k))
        box(c, x + h * 0.058, h * 0.22, h * 0.014, h * 0.14, k); box(c, x + h * 0.035, h * 0.26, h * 0.06, h * 0.014, k)
        box(c, x + h * 0.045, h * 0.66, h * 0.04, h * 0.08, Color(hexString: "#ffc56a"))
    }

    private func huegel(_ c: GraphicsContext, _ f: Fest) {
        let x = w * 0.77, y = h * (f == .good ? 0.7 : 0.6)
        if f != .good {
            for i in 0..<14 {
                let a = Double(i) / 14 * 6.283 + t * 0.06
                c.fill(poly([(x, y), (x + w * cos(a), y + w * sin(a)), (x + w * cos(a + 0.2), y + w * sin(a + 0.2))]), with: .color(Color(hexString: "#fff0b8").opacity(0.1 + 0.05 * sin(t + Double(i)))))
            }
        }
        glow(c, x, y, h * 0.75, Color(hexString: f == .good ? "#c8563a" : "#fff2c0"), 0.75 + 0.08 * sin(t * 1.5))
        ground(c, 0.26, Color(hexString: f == .easter ? "#4a7a4a" : "#2a1a1e"))
        if f == .pentecost {
            for i in 0..<7 {
                let fx = w * (0.42 + Double(i) * 0.085), k = h * (0.2 + 0.05 * sin(t * 6 + Double(i) * 2))
                glow(c, fx, h * 0.72, k, Color(hexString: "#ffb04a"), 0.8)
                var p = Path(); p.move(to: CGPoint(x: fx, y: h * 0.72 - k))
                p.addQuadCurve(to: CGPoint(x: fx, y: h * 0.78), control: CGPoint(x: fx + h * 0.07, y: h * 0.7))
                p.addQuadCurve(to: CGPoint(x: fx, y: h * 0.72 - k), control: CGPoint(x: fx - h * 0.07, y: h * 0.7))
                c.fill(p, with: .color(Color(hexString: "#ffdf8a")))
            }
            return
        }
        let col = Color(hexString: f == .easter ? "#2e4a34" : "#160c10"), q = h * 0.024
        for (dx, k) in [(-0.42, 0.3), (0.0, 0.44), (0.42, 0.3)] {
            let cx = x + dx * h, kh = k * h
            box(c, cx - q, h * 0.76 - kh, q * 2, kh + h * 0.1, col); box(c, cx - kh * 0.27, h * 0.76 - kh * 0.76, kh * 0.54, q * 2, col)
        }
        guard f == .easter else { return }
        ground(c, 0.12, Color(hexString: "#3a663c"))
        for i in 0..<26 {
            let bx = r(i) * w, by = h * (0.88 + 0.1 * r(i + 5)) + sin(t * 1.3 + Double(i)) * 1.5, b = Color(hexString: ["#ffffff", "#ffe08a", "#ffb3c8"][i % 3])
            for p in 0..<5 { let a = Double(p) * 1.257; dot(c, bx + h * 0.013 * cos(a), by + h * 0.013 * sin(a), h * 0.01, b) }
        }
        for i in 0..<4 {
            let v = (r(i) + t * 0.035).truncatingRemainder(dividingBy: 1), bx = w * (1.1 - 1.2 * v), by = h * (0.2 + 0.13 * Double(i)) + sin(t + Double(i)) * h * 0.04, wi = sin(t * 7 + Double(i)) * h * 0.045
            var p = Path(); p.move(to: CGPoint(x: bx - h * 0.06, y: by - wi))
            p.addQuadCurve(to: CGPoint(x: bx, y: by), control: CGPoint(x: bx - h * 0.02, y: by - wi * 0.2 - h * 0.01))
            p.addQuadCurve(to: CGPoint(x: bx + h * 0.06, y: by - wi), control: CGPoint(x: bx + h * 0.02, y: by - wi * 0.2 - h * 0.01))
            c.stroke(p, with: .color(.white), style: StrokeStyle(lineWidth: h * 0.013, lineCap: .round))
        }
    }
}

// MARK: - Lichtring um die Dynamic Island, solange die App offen ist

struct IslandGlow: View {
    @AppStorage("island") private var on = true
    @Environment(\.accessibilityReduceMotion) private var reduce
    @ObservedObject private var p = TonePlayer.shared
    var body: some View {
        GeometryReader { g in
            let top = g.safeAreaInsets.top
            if on && top >= 59 && g.size.width < g.size.height {
                let cols = Fest.today()?.ring ?? [Theme.gold.opacity(0.15), Theme.gold, Theme.gold.opacity(0.15), Theme.lav, Theme.gold.opacity(0.15)]
                TimelineView(.animation(minimumInterval: 1.0 / 20, paused: reduce)) { ctx in
                    let t = ctx.date.timeIntervalSinceReferenceDate, a = (t * 45).truncatingRemainder(dividingBy: 360), pulse = p.playing ? 0.5 + 0.5 * sin(t * 3) : 0.4
                    ZStack {
                        Capsule().stroke(AngularGradient(colors: cols, center: .center, angle: .degrees(a)), lineWidth: 5).blur(radius: 5 + 3 * pulse)
                        Capsule().stroke(AngularGradient(colors: cols, center: .center, angle: .degrees(a)), lineWidth: 1.6)
                    }
                    .frame(width: 131, height: 42)
                }
                // 14/15 Pro, 15, 16: Mitte bei 30 pt · 16/17 Pro: Mitte bei 32,5 pt
                .position(x: g.size.width / 2, y: top >= 62 ? 32.5 : 29.8)
                .ignoresSafeArea()
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
