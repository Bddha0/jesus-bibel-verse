import SwiftUI
import UIKit

// MARK: - Religion (Christlich / Islamisch)

enum FaithMode: String, CaseIterable, Identifiable {
    case christ, islam
    var id: String { rawValue }

    static var current: FaithMode {
        FaithMode(rawValue: UserDefaults.standard.string(forKey: "faith") ?? "christ") ?? .christ
    }

    func title(_ lang: String) -> String {
        switch self {
        case .christ: return L3(lang)("Christlich", "Christian", "مسيحي")
        case .islam: return L3(lang)("Islamisch", "Islamic", "إسلامي")
        }
    }

    var symbol: String { self == .christ ? "cross.fill" : "moon.stars.fill" }
}

// MARK: - Drei Sprachen

/// Übersetzungshilfe für Deutsch, Englisch und Arabisch: t("Deutsch", "English", "عربي")
struct L3 {
    let lang: String
    init(_ lang: String) { self.lang = lang }
    var ar: Bool { lang == "ar" }
    var en: Bool { lang == "en" }
    func callAsFunction(_ de: String, _ en: String, _ ar: String) -> String {
        switch lang {
        case "ar": return ar
        case "en": return en
        default: return de
        }
    }
}

enum AppLang {
    static let options: [(String, String)] = [("de", "Deutsch"), ("en", "English")]
    static func direction(_ lang: String) -> LayoutDirection { .leftToRight }
}

// MARK: - Islamische Bilder (gezeichnet, eigene Bilder möglich)

/// Eigene Bilder: Lege in Assets.xcassets Bilder mit den Namen
/// „islam_bild_1“ … „islam_bild_6“ an – sie ersetzen dann automatisch die gezeichneten Motive.
enum IslamArt {
    static func custom(_ n: Int) -> UIImage? { UIImage(named: "islam_bild_\(n)") }
}

/// Geometrisches Muster aus achtzackigen Sternen.
struct GeometricPattern: View {
    var color: Color = Color(hex: 0xD4AF37)
    var spacing: CGFloat = 44
    var lineWidth: CGFloat = 1

    var body: some View {
        Canvas { ctx, size in
            let r = spacing * 0.42
            var y: CGFloat = 0
            var row = 0
            while y < size.height + spacing {
                var x: CGFloat = row % 2 == 0 ? 0 : spacing / 2
                while x < size.width + spacing {
                    ctx.stroke(Self.star(center: CGPoint(x: x, y: y), r: r), with: .color(color), lineWidth: lineWidth)
                    x += spacing
                }
                y += spacing / 2
                row += 1
            }
        }
        .allowsHitTesting(false)
    }

    /// Achtzackiger Stern aus zwei überlagerten Quadraten.
    static func star(center c: CGPoint, r: CGFloat) -> Path {
        var p = Path()
        for rot in [0.0, Double.pi / 4] {
            for i in 0..<4 {
                let a = rot + Double(i) * Double.pi / 2 + Double.pi / 4
                let pt = CGPoint(x: c.x + r * CGFloat(cos(a)), y: c.y + r * CGFloat(sin(a)))
                if i == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
            }
            p.closeSubpath()
        }
        return p
    }
}

/// Moschee-Silhouette mit Kuppel und zwei Minaretten.
struct MosqueShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width, h = rect.height
        let base = rect.maxY
        // Hauptgebäude
        p.addRect(CGRect(x: rect.minX + w * 0.22, y: base - h * 0.38, width: w * 0.56, height: h * 0.38))
        // Kuppel
        p.addEllipse(in: CGRect(x: rect.minX + w * 0.32, y: base - h * 0.72, width: w * 0.36, height: h * 0.5))
        // Spitze
        p.addRect(CGRect(x: rect.minX + w * 0.495, y: base - h * 0.86, width: w * 0.01, height: h * 0.16))
        // Minarette
        for x in [0.1, 0.86] {
            p.addRect(CGRect(x: rect.minX + w * x, y: base - h * 0.8, width: w * 0.04, height: h * 0.8))
            p.move(to: CGPoint(x: rect.minX + w * x - w * 0.005, y: base - h * 0.8))
            p.addLine(to: CGPoint(x: rect.minX + w * (x + 0.02), y: base - h * 0.95))
            p.addLine(to: CGPoint(x: rect.minX + w * (x + 0.045), y: base - h * 0.8))
            p.closeSubpath()
        }
        return p
    }
}

/// Halbmond mit Stern.
struct CrescentView: View {
    var color: Color = Color(hex: 0xD4AF37)
    var body: some View {
        GeometryReader { g in
            let s = min(g.size.width, g.size.height)
            ZStack {
                Circle().fill(color).frame(width: s * 0.8, height: s * 0.8)
                Circle().fill(Color.black).frame(width: s * 0.68, height: s * 0.68).offset(x: s * 0.16, y: -s * 0.05)
                    .blendMode(.destinationOut)
                Image(systemName: "star.fill").font(.app(size: s * 0.2)).foregroundStyle(color)
                    .offset(x: s * 0.28, y: -s * 0.12)
            }
            .compositingGroup()
            .frame(width: g.size.width, height: g.size.height)
        }
    }
}

/// Kopfbild im Islam-Bereich: eigenes Bild oder gezeichnete Szene.
struct IslamHeaderArt: View {
    var imageNumber: Int = 1
    var height: CGFloat = 190
    var body: some View {
        ZStack {
            if let img = IslamArt.custom(imageNumber) {
                Image(uiImage: img).resizable().scaledToFill()
            } else {
                LinearGradient(colors: [Color(hex: 0x1A1406), .black], startPoint: .top, endPoint: .bottom)
                GeometricPattern(color: Color(hex: 0xD4AF37).opacity(0.18), spacing: 38)
                VStack {
                    HStack { Spacer(); CrescentView().frame(width: 54, height: 54).padding(18) }
                    Spacer()
                }
                MosqueShape().fill(Color(hex: 0xD4AF37).opacity(0.9))
                    .frame(width: 220, height: 120)
                    .frame(maxHeight: .infinity, alignment: .bottom)
            }
        }
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).stroke(Color(hex: 0xD4AF37).opacity(0.4)))
    }
}
