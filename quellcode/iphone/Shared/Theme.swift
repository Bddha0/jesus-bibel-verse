import SwiftUI
import UIKit

extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255,
                  green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255,
                  alpha: alpha)
    }
}

extension Color {
    init(hex: UInt32) { self = Color(UIColor(hex: hex)) }

    /// Farbe, die sich automatisch an hell/dunkel anpasst.
    init(light: UInt32, dark: UInt32) {
        self = Color(UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light)
        })
    }
}

/// Die ruhige Farbpalette aus dem Design.
enum Theme {
    /// true = islamischer Bereich (Schwarz, Gold, Weiß)
    static var islam: Bool { false }
    static var bg: Color { islam ? Color(light: 0xFFFFFF, dark: 0x000000) : Color(light: 0xF5F1EA, dark: 0x161A24) }
    static var card: Color { islam ? Color(light: 0xF7F5EF, dark: 0x0F0F0F) : Color(light: 0xFFFFFF, dark: 0x1F2433) }
    static var card2: Color { islam ? Color(light: 0xEFEBE0, dark: 0x1A1A1A) : Color(light: 0xEFE9DF, dark: 0x262C3D) }
    static var line: Color { islam ? Color(light: 0xE4DCC4, dark: 0x2B2615) : Color(light: 0xE3DCD0, dark: 0x2C3346) }
    static var text: Color { islam ? Color(light: 0x0A0A0A, dark: 0xFFFFFF) : Color(light: 0x1E2230, dark: 0xECE7DF) }
    static var muted: Color { islam ? Color(light: 0x5E5A50, dark: 0xB8B2A2) : Color(light: 0x666B7A, dark: 0xA3A9B8) }
    /// Akzentfarbe – wechselt mit dem gewählten Farbthema (im Islam-Bereich immer Gold).
    static var gold: Color {
        if islam { return Color(light: 0x9C7A1E, dark: 0xD4AF37) }
        let a = AccentTheme.current; return Color(light: a.light, dark: a.dark)
    }
    static var onGold: Color { islam ? Color(light: 0xFFFFFF, dark: 0x000000) : Color(light: 0xFFFFFF, dark: AccentTheme.current.onDark) }
    static var goldSoft: Color {
        if islam { return Color(light: 0xF6EED6, dark: 0x1C1708) }
        let a = AccentTheme.current; return Color(light: a.softLight, dark: a.softDark)
    }
    static let lav = Color(light: 0x5F4BA6, dark: 0xC9BBEE)
    static let lavBg = Color(light: 0xEEE9FA, dark: 0x221F33)
    static let lavLine = Color(light: 0xDCD3F2, dark: 0x342E4C)
    static let sage = Color(light: 0x355E4E, dark: 0xA7C4B5)
    static let sageBg = Color(light: 0xE4EFE8, dark: 0x1C2A28)
    static let sageLine = Color(light: 0xCFE1D6, dark: 0x2A3D39)
    static let rose = Color(light: 0xA34F4F, dark: 0xE3A6A6)
}

/// Farbstile für Widgets (auch in der App-Vorschau).
enum WidgetStyleColors: String, CaseIterable {
    case nacht, gold, salbei, lavendel, rose, ozean, morgen, schwarz, hell

    var top: Color {
        switch self {
        case .nacht: return Color(hex: 0x2A3554)
        case .gold: return Color(hex: 0x5A4527)
        case .salbei: return Color(hex: 0x3B5A50)
        case .lavendel: return Color(hex: 0x4A3F6E)
        case .rose: return Color(hex: 0x6E3A48)
        case .ozean: return Color(hex: 0x1F4E6B)
        case .morgen: return Color(hex: 0xC9774A)
        case .schwarz: return Color(hex: 0x1A1A1A)
        case .hell: return Color(hex: 0x8E8A80)
        }
    }
    var bottom: Color {
        switch self {
        case .nacht: return Color(hex: 0x151B2A)
        case .gold: return Color(hex: 0x211A12)
        case .salbei: return Color(hex: 0x16221F)
        case .lavendel: return Color(hex: 0x1B1729)
        case .rose: return Color(hex: 0x2A161C)
        case .ozean: return Color(hex: 0x0C1C28)
        case .morgen: return Color(hex: 0x4A2346)
        case .schwarz: return Color(hex: 0x000000)
        case .hell: return Color(hex: 0x3A3833)
        }
    }
    var accent: Color {
        switch self {
        case .nacht: return Color(hex: 0xE6BE85)
        case .gold: return Color(hex: 0xF6D49C)
        case .salbei: return Color(hex: 0xBFDCCB)
        case .lavendel: return Color(hex: 0xD6CBF3)
        case .rose: return Color(hex: 0xF2C3CF)
        case .ozean: return Color(hex: 0x9FD6F2)
        case .morgen: return Color(hex: 0xFFE0A8)
        case .schwarz: return Color(hex: 0xD4AF37)
        case .hell: return Color(hex: 0xFFF4D6)
        }
    }
    func name(_ en: Bool) -> String {
        switch self {
        case .nacht: return en ? "Night" : "Nacht"
        case .gold: return "Gold"
        case .salbei: return en ? "Sage" : "Salbei"
        case .lavendel: return en ? "Lavender" : "Lavendel"
        case .rose: return "Rosé"
        case .ozean: return en ? "Ocean" : "Ozean"
        case .morgen: return en ? "Dawn" : "Morgenrot"
        case .schwarz: return en ? "Black & gold" : "Schwarz & Gold"
        case .hell: return en ? "Parchment" : "Pergament"
        }
    }
}

/// Kleine Übersetzungshilfe: t("Deutsch", "English")
/// Arabisch fällt bei Texten ohne arabische Fassung auf Englisch zurück.
struct Loc {
    let en: Bool
    init(_ lang: String) { en = (lang != "de") }
    func callAsFunction(_ de: String, _ en: String) -> String { self.en ? en : de }
}
