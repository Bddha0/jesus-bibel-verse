import SwiftUI

/// Christliches Kreuz mit langem Stamm (das Apple-Symbol „cross.fill“ sieht aus wie ein Apotheken-Kreuz).
struct LatinCross: Shape {
    func path(in r: CGRect) -> Path {
        let h = min(r.height, r.width / 0.68), w = h * 0.68, t = h * 0.19
        let x = r.midX - w / 2, y = r.midY - h / 2, c = CGSize(width: t * 0.28, height: t * 0.28)
        var p = Path()
        p.addRoundedRect(in: CGRect(x: r.midX - t / 2, y: y, width: t, height: h), cornerSize: c)
        p.addRoundedRect(in: CGRect(x: x, y: y + h * 0.25, width: w, height: t), cornerSize: c)
        return p
    }
}

/// Kreuz in fester Größe, Farbe über foregroundStyle
struct CrossIcon: View {
    let size: CGFloat
    var body: some View { LatinCross().frame(width: size * 0.68, height: size).accessibilityHidden(true) }
}
