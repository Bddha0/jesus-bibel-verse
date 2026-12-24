import SwiftUI

extension Color {
    init(hexString s: String) {
        let n = Int(s.replacingOccurrences(of: "#", with: ""), radix: 16) ?? 0
        self.init(red: Double((n >> 16) & 255) / 255, green: Double((n >> 8) & 255) / 255, blue: Double(n & 255) / 255)
    }
}

/// Gezeichnete, ruhige Bilder zu den Tönen – ganz ohne Bilddateien
struct ToneScene: View {
    let tone: Tone
    var time: Double = 3.7
    var body: some View {
        Canvas { ctx, size in
            let r = CGRect(origin: .zero, size: size)
            ctx.fill(Path(r), with: .linearGradient(Gradient(colors: tone.col.map { Color(hexString: $0) }), startPoint: .zero, endPoint: CGPoint(x: 0, y: size.height)))
            for s in tone.scene { Painter(c: ctx, w: size.width, h: size.height, t: time).draw(s) }
        }
        .accessibilityHidden(true)
    }
}

private struct Painter {
    var c: GraphicsContext
    let w: CGFloat, h: CGFloat
    let t: Double

    private func rnd(_ i: Int) -> CGFloat { let x = sin(Double(i) * 127.1 + 311.7) * 43758.5453; return CGFloat(x - x.rounded(.down)) }
    private func osc(_ speed: Double, _ phase: Double) -> CGFloat { CGFloat(sin(t * speed + phase)) }
    private func loop(_ i: Int, _ speed: CGFloat, _ over: CGFloat = 1) -> CGFloat { (rnd(i) + CGFloat(t) * speed).truncatingRemainder(dividingBy: over) }
    private func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }
    private func rect(_ x: CGFloat, _ y: CGFloat, _ a: CGFloat, _ b: CGFloat, _ col: Color) { c.fill(Path(CGRect(x: x, y: y, width: a, height: b)), with: .color(col)) }
    private func oval(_ x: CGFloat, _ y: CGFloat, _ a: CGFloat, _ b: CGFloat, _ col: Color) { c.fill(Path(ellipseIn: CGRect(x: x - a, y: y - b, width: a * 2, height: b * 2)), with: .color(col)) }
    private func glow(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ col: Color) {
        c.fill(Path(CGRect(x: 0, y: 0, width: w, height: h)), with: .radialGradient(Gradient(colors: [col, col.opacity(0)]), center: p(x, y), startRadius: 0, endRadius: r))
    }
    private func hole(_ make: (inout Path) -> Void, _ col: Color) {
        var q = Path(CGRect(x: 0, y: 0, width: w, height: h)); make(&q); c.fill(q, with: .color(col), style: FillStyle(eoFill: true))
    }

    func draw(_ s: String) {
        switch s {
        case "stars": stars()
        case "moon": glow(w * 0.74, h * 0.24, w * 0.3, Color(hexString: "#FFF4D6").opacity(0.4)); oval(w * 0.74, h * 0.24, w * 0.075, w * 0.075, Color(hexString: "#FFF4D6"))
        case "sun": glow(w * 0.5, h * 0.56, w * 0.55, Color(hexString: "#FFDC96").opacity(0.95))
        case "hills": hills()
        case "trees": trees()
        case "rain": rain()
        case "lights": lights()
        case "drops": drops()
        case "fire": fire()
        case "waves": waves()
        case "stream": stream()
        case "birds": birds()
        case "fireflies": for i in 0..<14 { let a = max(0, Double(osc(0.9, Double(i) * 1.7))) * 0.9; oval(rnd(i) * w, h * (0.66 + rnd(i + 5) * 0.28 + 0.015 * osc(0.6, Double(i))), w * 0.006, w * 0.006, Color(hexString: "#E8F59A").opacity(a)) }
        case "fog": for i in 0..<6 { let x = (loop(i, 0.012 + CGFloat(i) * 0.004, 1.6) - 0.3) * w; oval(x, h * (0.28 + CGFloat(i) * 0.11), w * 0.42, h * 0.045, Color.white.opacity(0.075)) }
        case "flash": let u = t.truncatingRemainder(dividingBy: 9); if u < 0.5 { rect(0, 0, w, h, Color(red: 0.84, green: 0.84, blue: 1).opacity(0.5 * max(0, sin(u * 22)) * (1 - u * 2))) }
        case "cars": cars()
        case "speed": for i in 0..<7 { let q = (rnd(i) * 0.2 + CGFloat(i) / 7 + CGFloat(t) * 0.22).truncatingRemainder(dividingBy: 1.3); rect((1.2 - q) * w, h * 0.42, w * 0.012, h * 0.5, Color(hexString: "#080C12").opacity(0.85)) }
        case "boat": boat()
        case "roof": roof()
        case "window": let b = w * 0.05, k = Color(hexString: "#0C0F17"); rect(0, 0, w, b, k); rect(0, h - b * 1.7, w, b * 1.7, k); rect(0, 0, b, h, k); rect(w - b, 0, b, h, k); rect(w * 0.5 - b * 0.25, 0, b * 0.5, h, k)
        case "skylight": hole({ q in q.addLines([p(w * 0.2, h * 0.12), p(w * 0.1, h * 0.84), p(w * 0.9, h * 0.84), p(w * 0.8, h * 0.12)]); q.closeSubpath() }, Color(hexString: "#12151F"))
        case "car": car()
        case "van": van()
        case "tent": tent()
        case "fallw": fall()
        case "gust": gust()
        default: break
        }
    }

    private func stars() { for i in 0..<46 { let a = 0.25 + 0.45 * abs(Double(osc(0.5, Double(i)))), r = (0.5 + rnd(i) * 1.1) * w / 320; rect(rnd(i + 9) * w, rnd(i + 60) * h * 0.6, r, r, Color.white.opacity(a)) } }
    private func hills() {
        let l: [(CGFloat, CGFloat, Double, String)] = [(0.66, 0.10, 0.35, "#121A26"), (0.76, 0.07, 0.6, "#0C121C"), (0.86, 0.05, 0.95, "#080C14")]
        for (n, k) in l.enumerated() {
            var q = Path(); q.move(to: p(0, h))
            for x in 0...24 { let u = Double(x) / 24, v: Double = sin(u * 5 + Double(n) * 2) * 0.5 + sin(u * 11 + Double(n)) * 0.2; q.addLine(to: p(CGFloat(u) * w, h * (k.0 - k.1 * CGFloat(v)))) }
            q.addLine(to: p(w, h)); c.fill(q, with: .color(Color(hexString: k.3).opacity(k.2)))
        }
    }
    private func trees() {
        for n in 0..<2 {
            var q = Path()
            for i in 0..<13 {
                let x = (CGFloat(i) + rnd(i + n * 30)) / 12 * w - w * 0.04, b = h * (n == 1 ? 1 : 0.93), s = h * (0.24 + rnd(i + n * 50) * 0.2) * (n == 1 ? 1 : 0.85)
                q.move(to: p(x, b - s)); q.addLine(to: p(x + s * 0.2, b)); q.addLine(to: p(x - s * 0.2, b)); q.closeSubpath()
            }
            c.fill(q, with: .color(n == 1 ? Color(hexString: "#060C0E").opacity(0.95) : Color(hexString: "#0C181A").opacity(0.6)))
        }
    }
    private func rain() {
        var q = Path()
        for i in 0..<70 {
            let y = (loop(i + 5, 0.9 + rnd(i) * 0.7, 1.15) - 0.1) * h, x = rnd(i + 80) * w * 1.1 - y * 0.06, l = h * (0.03 + rnd(i + 3) * 0.035)
            q.move(to: p(x, y)); q.addLine(to: p(x - l * 0.1, y + l))
        }
        c.stroke(q, with: .color(Color(red: 0.75, green: 0.84, blue: 0.96).opacity(0.42)), lineWidth: max(0.7, w / 420))
    }
    private func lights() {
        let k = ["#FFD08A", "#FF9E7A", "#9CC8FF", "#FFE6B8"]
        for i in 0..<13 { let r = w * (0.03 + rnd(i + 40) * 0.05); oval(rnd(i) * w, h * (0.35 + rnd(i + 20) * 0.4), r, r, Color(hexString: k[i % 4]).opacity(0.16 + 0.1 * Double(osc(0.4, Double(i))))) }
    }
    private func drops() {
        for i in 0..<44 {
            let run = i % 5 == 0, r = w * (0.005 + rnd(i + 3) * 0.009)
            let y = run ? loop(i + 5, 0.03 + rnd(i) * 0.05, 1.1) * h : rnd(i + 5) * h, x = rnd(i + 80) * w
            if run { rect(x - r * 0.5, y - h * 0.16, r, h * 0.16, Color.white.opacity(0.09)) }
            oval(x, y, r, r * 1.35, Color(red: 0.84, green: 0.91, blue: 1).opacity(0.42)); rect(x - r * 0.4, y - r * 0.7, r * 0.5, r * 0.5, Color.white.opacity(0.7))
        }
    }
    private func fire() {
        let x = w * 0.5, b = h * 0.86, s = min(w, h)
        glow(x, b - s * 0.1, s * 0.62, Color(red: 1, green: 0.57, blue: 0.22).opacity(0.5 + 0.08 * Double(osc(7, 0))))
        for d in [-1.0, 1.0] {
            var log = Path(roundedRect: CGRect(x: -s * 0.16, y: -s * 0.022, width: s * 0.32, height: s * 0.044), cornerRadius: s * 0.01)
            log = log.applying(CGAffineTransform(translationX: x, y: b).rotated(by: CGFloat(d) * 0.22)); c.fill(log, with: .color(Color(hexString: "#2A150C")))
        }
        let l: [(String, CGFloat, CGFloat)] = [("#E2551F", 1, 0.2), ("#FF9A3C", 0.72, 0.15), ("#FFE08A", 0.42, 0.1)]
        for (n, k) in l.enumerated() {
            for j in -1...1 {
                let flick: CGFloat = 1 + 0.13 * osc(6 + Double(n), Double(j) * 2.1) + 0.07 * osc(11, Double(j))
                let H = s * 0.34 * k.1 * (1 - CGFloat(abs(j)) * 0.34) * flick, cx = x + CGFloat(j) * s * 0.075 * k.1, sw = osc(3.1, Double(j + n)) * s * 0.02, W = s * k.2
                var q = Path(); q.move(to: p(cx - W * 0.45, b)); q.addQuadCurve(to: p(cx + sw, b - H), control: p(cx - W * 0.5, b - H * 0.5)); q.addQuadCurve(to: p(cx + W * 0.45, b), control: p(cx + W * 0.5, b - H * 0.5))
                c.fill(q, with: .color(Color(hexString: k.0).opacity(0.85)))
            }
        }
        for i in 0..<16 { let u = loop(i, 0.12 + rnd(i + 7) * 0.16); rect(x + (rnd(i + 3) - 0.5) * s * 0.3 + osc(1, Double(i)) * s * 0.03, b - s * 0.1 - u * s * 0.62, s * 0.007, s * 0.007, Color(hexString: "#FFC36B").opacity(Double(1 - u) * 0.9)) }
    }
    private func waves() {
        let l: [(CGFloat, Double, String)] = [(0.62, 0.30, "#3C7896"), (0.70, 0.42, "#265874"), (0.79, 0.6, "#163A52"), (0.89, 0.85, "#0A2236")]
        for (n, k) in l.enumerated() {
            var q = Path(); q.move(to: p(0, h)); let dir: Double = n % 2 == 1 ? 1 : -1, sp = 0.5 + Double(n) * 0.12
            for x in 0...28 {
                let u = Double(x) / 28, a: Double = 0.012 * Double(n + 1) * sin(u * Double(9 - n) + t * sp * dir), e: Double = 0.008 * sin(t * 0.35 + Double(n))
                q.addLine(to: p(CGFloat(u) * w, h * (k.0 + CGFloat(a + e))))
            }
            q.addLine(to: p(w, h)); c.fill(q, with: .color(Color(hexString: k.2).opacity(k.1)))
        }
    }
    private func stream() {
        var q = Path(); q.move(to: p(w * 0.44, h * 0.6)); q.addQuadCurve(to: p(w * 0.15, h), control: p(w * 0.7, h * 0.75)); q.addLine(to: p(w * 0.85, h)); q.addQuadCurve(to: p(w * 0.52, h * 0.6), control: p(w * 0.8, h * 0.74))
        c.fill(q, with: .color(Color(red: 0.47, green: 0.75, blue: 0.78).opacity(0.35)))
        var g = Path()
        for i in 0..<14 { let u = loop(i, 0.12), y = h * (0.62 + u * 0.38), x = w * (0.5 + (rnd(i + 4) - 0.5) * 0.5 * u + CGFloat(sin(Double(u) * 3)) * 0.06); g.move(to: p(x, y)); g.addLine(to: p(x + w * 0.04 * (0.4 + u), y)) }
        c.stroke(g, with: .color(Color.white.opacity(0.5)), lineWidth: max(0.7, w / 260))
    }
    private func birds() {
        var q = Path()
        for i in 0..<6 {
            let x = (loop(i, 0.018 * (1 + rnd(i + 2)), 1.1) - 0.05) * w, y = h * (0.2 + rnd(i + 8) * 0.22 + 0.015 * osc(1, Double(i))), s = w * (0.014 + rnd(i + 1) * 0.012), f = osc(5, Double(i) * 2) * s * 0.5
            q.move(to: p(x - s, y - f)); q.addQuadCurve(to: p(x, y), control: p(x - s * 0.3, y - s * 0.3)); q.addQuadCurve(to: p(x + s, y - f), control: p(x + s * 0.3, y - s * 0.3))
        }
        c.stroke(q, with: .color(Color(red: 0.12, green: 0.12, blue: 0.2).opacity(0.75)), lineWidth: max(1, w / 220))
    }
    private func cars() {
        for i in 0..<9 {
            let away = i % 2 == 1, u = loop(i, 0.04 + rnd(i + 3) * 0.03, 1.1), x = (away ? u : 1.05 - u) * w, y = h * (away ? 0.815 : 0.79), k = Color(hexString: away ? "#FF5A4A" : "#FFF2C8")
            rect(x, y, w * 0.008, w * 0.006, k.opacity(0.9)); rect(away ? x - w * 0.06 : x, y, w * 0.066, w * 0.006, k.opacity(0.22))
        }
    }
    private func boat() {
        let s = w * 0.13, m = CGAffineTransform(translationX: w * 0.36, y: h * 0.7 + osc(0.7, 0) * h * 0.008).rotated(by: osc(0.55, 0) * 0.04)
        var q = Path(); q.addLines([p(-s, 0), p(s, 0), p(s * 0.7, s * 0.36), p(-s * 0.75, s * 0.36)]); q.closeSubpath(); q.addRect(CGRect(x: -s * 0.03, y: -s * 1.5, width: s * 0.06, height: s * 1.5))
        c.fill(q.applying(m), with: .color(Color(hexString: "#0D1620")))
        var f = Path(); f.addLines([p(s * 0.1, -s * 1.42), p(s * 0.1, -s * 0.15), p(s * 0.8, -s * 0.15)]); f.closeSubpath(); c.fill(f.applying(m), with: .color(Color.white.opacity(0.85)))
    }
    private func roof() {
        let k = Color(hexString: "#0A0C14"); var q = Path(); q.addLines([p(0, h), p(0, h * 0.82), p(w * 0.5, h * 0.46), p(w, h * 0.82), p(w, h)]); q.closeSubpath(); c.fill(q, with: .color(k))
        rect(w * 0.44, h * 0.74, w * 0.12, h * 0.12, Color(hexString: "#FFCF87")); rect(w * 0.497, h * 0.74, w * 0.006, h * 0.12, k)
    }
    private func car() {
        hole({ q in q.move(to: p(w * 0.12, h * 0.16)); q.addQuadCurve(to: p(w * 0.88, h * 0.16), control: p(w * 0.5, h * 0.08)); q.addLine(to: p(w * 0.97, h * 0.68)); q.addQuadCurve(to: p(w * 0.03, h * 0.68), control: p(w * 0.5, h * 0.61)); q.closeSubpath() }, Color(hexString: "#090C12"))
        var a = Path(); a.addEllipse(in: CGRect(x: w * 0.11, y: h * 0.98 - w * 0.17, width: w * 0.34, height: w * 0.34)); c.stroke(a, with: .color(Color(hexString: "#1D2430")), lineWidth: w * 0.032)
        rect(w * 0.56, h * 0.83, w * 0.16, h * 0.018, Color(hexString: "#FFBE6E").opacity(0.65))
    }
    private func van() {
        let r = CGRect(x: w * 0.14, y: h * 0.18, width: w * 0.72, height: h * 0.4)
        hole({ q in q.addRoundedRect(in: r, cornerSize: CGSize(width: w * 0.07, height: w * 0.07)) }, Color(hexString: "#17131A"))
        let k = Color(hexString: "#D6785A").opacity(0.5); rect(r.minX - w * 0.03, r.minY - h * 0.02, w * 0.07, r.height + h * 0.05, k); rect(r.maxX - w * 0.04, r.minY - h * 0.02, w * 0.07, r.height + h * 0.05, k)
    }
    private func tent() {
        hole({ q in q.addLines([p(w * 0.5, h * 0.1), p(w * 0.14, h * 0.86), p(w * 0.86, h * 0.86)]); q.closeSubpath() }, Color(hexString: "#0B110B"))
        var q = Path(); let top = p(w * 0.5, h * 0.1)
        q.move(to: top); q.addQuadCurve(to: p(w * 0.14, h * 0.86), control: p(w * 0.34, h * 0.5)); q.addLine(to: p(w * 0.3, h * 0.86)); q.addQuadCurve(to: top, control: p(w * 0.42, h * 0.5))
        q.move(to: top); q.addQuadCurve(to: p(w * 0.86, h * 0.86), control: p(w * 0.66, h * 0.5)); q.addLine(to: p(w * 0.7, h * 0.86)); q.addQuadCurve(to: top, control: p(w * 0.58, h * 0.5))
        c.fill(q, with: .color(Color(hexString: "#C4843E").opacity(0.55)))
    }
    private func fall() {
        let r = CGRect(x: w * 0.36, y: h * 0.18, width: w * 0.28, height: h * 0.66)
        c.fill(Path(r), with: .linearGradient(Gradient(colors: [Color(hexString: "#CDEBF5").opacity(0.75), Color(hexString: "#96CDDC").opacity(0.35)]), startPoint: p(0, r.minY), endPoint: p(0, r.maxY)))
        for i in 0..<34 { rect(w * (0.365 + rnd(i + 9) * 0.26), h * (0.18 + loop(i, 0.35 + rnd(i + 2) * 0.25) * 0.62), w * 0.006, h * 0.05, Color.white.opacity(0.5)) }
        for i in 0..<9 { oval(w * (0.3 + rnd(i) * 0.4), h * (0.84 + 0.012 * osc(1, Double(i))), w * 0.12, h * 0.04, Color.white.opacity(0.15)) }
    }
    private func gust() {
        for i in 0..<16 {
            let x = (loop(i, 0.16 + rnd(i + 4) * 0.2, 1.4) - 0.2) * w, y = h * (0.12 + rnd(i + 11) * 0.66), l = w * (0.12 + rnd(i + 21) * 0.18)
            var q = Path(); q.move(to: p(x - l, y))
            q.addCurve(to: p(x, y - h * 0.006), control1: p(x - l * 0.5, y - h * 0.025), control2: p(x - l * 0.3, y + h * 0.025))
            c.stroke(q, with: .color(Color(hexString: "#DCEBF5").opacity(0.1 + Double(rnd(i + 31)) * 0.16)), style: StrokeStyle(lineWidth: max(1, w * (0.003 + rnd(i + 41) * 0.004)), lineCap: .round))
        }
        for i in 0..<12 {
            let x = (loop(i + 50, 0.2 + rnd(i + 54) * 0.2, 1.2) - 0.1) * w, y = h * (0.3 + rnd(i + 58) * 0.5 + 0.04 * osc(3, Double(i)))
            oval(x, y, w * 0.008, w * 0.004, Color(hexString: "#967846").opacity(0.75))
        }
    }
}
