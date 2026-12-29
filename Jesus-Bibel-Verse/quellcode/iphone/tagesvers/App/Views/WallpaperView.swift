import SwiftUI
import CoreImage
import UIKit
import PhotosUI

enum WallpaperStyle: String, CaseIterable, Identifiable {
    case pBlochGethsemane, pBlochBerg, pBlochVerklaerung, pBlochKreuz, pBlochGrab, pBlochOstern, pHofmann, pCranach, pGe, sAbendmahl, sGolgatha, sOstern, sKrippe, sHirte, sSturm, sTaufe, sBerg, jesusKopf, jesusGold, jesusHell, profilNacht, profilGold, profilHell, bAbendmahl, bTaufe, bHirte, bArche, bWeinstock, bLamm, bBrot, bAlpha, bDornbusch, bTafeln, bJona, bHarfe, bLeiter, bSturm, bBrunnen, bRolle, bLeuchter, bAnker, bChiRho, bHerz, bTaube, bKrone, bLicht, bAdvent, bKrippe, bPalm, bKarfreitag, bOstern, bHimmelfahrt, bPfingsten, bErnte, dornen, kreuzSkizze, golgatha, grab, licht, stern, taube, fisch, advent, morgen, berge, wasser, friede, hTaube, hAnker, hHerz, hKrone, hRolle, hChiRho, gLicht, gLamm, gTaufe, gArche, gDornbusch, gHirte, eigenes
    var id: String { rawValue }

    static var drawn: [WallpaperStyle] {
        allCases.filter { s in
            if s == .eigenes { return false }
            if let a = s.sceneAsset, a.hasPrefix("photo_") { return UIImage(named: a) != nil }
            return true
        }
    }

    func name(_ en: Bool) -> String {
        switch self {
        case .jesusKopf: return en ? "Jesus" : "Jesus"
        case .pBlochGethsemane: return en ? "Gethsemane · Carl Bloch" : "Gethsemane · Carl Bloch"
        case .pBlochBerg: return en ? "Sermon on the Mount · Carl Bloch" : "Bergpredigt · Carl Bloch"
        case .pBlochVerklaerung: return en ? "Transfiguration · Raphael" : "Verklärung · Raffael"
        case .pBlochKreuz: return en ? "On the cross · Carl Bloch" : "Am Kreuz · Carl Bloch"
        case .pBlochGrab: return en ? "Burial · Carl Bloch" : "Grablegung · Carl Bloch"
        case .pBlochOstern: return en ? "Resurrection · Murillo" : "Auferstehung · Murillo"
        case .pHofmann: return en ? "Gethsemane · H. Hofmann" : "Gethsemane · H. Hofmann"
        case .pCranach: return en ? "Mount of Olives · Lucas Cranach" : "Ölberg · Lucas Cranach"
        case .pGe: return en ? "Garden of Gethsemane · N. Ge" : "Garten Gethsemane · N. Ge"
        case .hTaube: return en ? "Dove · light" : "Taube · hell"
        case .hAnker: return en ? "Anchor · light" : "Anker · hell"
        case .hHerz: return en ? "Heart & cross · light" : "Herz & Kreuz · hell"
        case .hKrone: return en ? "Crown · light" : "Krone · hell"
        case .hRolle: return en ? "Scroll · light" : "Schriftrolle · hell"
        case .hChiRho: return en ? "Chi-Rho · light" : "Christusmonogramm · hell"
        case .gLicht: return en ? "Light · black & gold" : "Licht · Schwarz & Gold"
        case .gLamm: return en ? "Lamb · night" : "Lamm · Nacht"
        case .gTaufe: return en ? "Baptism · emerald" : "Taufe · Smaragd"
        case .gArche: return en ? "Ark · dawn" : "Arche · Morgenrot"
        case .gDornbusch: return en ? "Burning bush · night" : "Dornbusch · Nacht"
        case .gHirte: return en ? "Shepherd · evening" : "Hirte · Abend"
        case .jesusGold: return en ? "Jesus · gold" : "Jesus · Gold"
        case .jesusHell: return en ? "Jesus · light" : "Jesus · Hell"
        case .sAbendmahl: return en ? "Last Supper" : "Abendmahl"
        case .sGolgatha: return en ? "Calvary" : "Golgatha"
        case .sOstern: return en ? "Easter morning" : "Ostermorgen"
        case .sKrippe: return en ? "Holy Night" : "Heilige Nacht"
        case .sHirte: return en ? "The Good Shepherd" : "Der gute Hirte"
        case .sSturm: return en ? "Storm on the lake" : "Sturm auf dem See"
        case .sTaufe: return en ? "Baptism in the Jordan" : "Taufe im Jordan"
        case .sBerg: return en ? "Sermon on the Mount" : "Bergpredigt"
        case .profilNacht: return en ? "Profile · night" : "Profil · Nacht"
        case .profilGold: return en ? "Profile · gold" : "Profil · Gold"
        case .profilHell: return en ? "Profile · light" : "Profil · Hell"
        case .bAbendmahl: return en ? "Last Supper" : "Abendmahl"
        case .bTaufe: return en ? "Baptism" : "Taufe"
        case .bHirte: return en ? "Good Shepherd" : "Guter Hirte"
        case .bArche: return en ? "Ark & rainbow" : "Arche & Regenbogen"
        case .bWeinstock: return en ? "The vine" : "Weinstock"
        case .bLamm: return en ? "Lamb of God" : "Lamm Gottes"
        case .bBrot: return en ? "Loaves & fish" : "Brot & Fische"
        case .bAlpha: return en ? "Alpha & Omega" : "Alpha & Omega"
        case .bDornbusch: return en ? "Burning bush" : "Brennender Dornbusch"
        case .bTafeln: return en ? "Tablets of the law" : "Gesetzestafeln"
        case .bJona: return en ? "Jonah & the whale" : "Jona & der Wal"
        case .bHarfe: return en ? "David's harp" : "Davids Harfe"
        case .bLeiter: return en ? "Jacob's ladder" : "Jakobsleiter"
        case .bSturm: return en ? "Calming the storm" : "Sturmstillung"
        case .bBrunnen: return en ? "At the well" : "Am Brunnen"
        case .bRolle: return en ? "Scroll" : "Schriftrolle"
        case .bLeuchter: return en ? "Lampstand" : "Leuchter"
        case .bAnker: return en ? "Anchor of hope" : "Anker der Hoffnung"
        case .bChiRho: return en ? "Chi-Rho" : "Christusmonogramm"
        case .bHerz: return en ? "Heart & cross" : "Herz & Kreuz"
        case .bTaube: return en ? "Dove with olive branch" : "Taube mit Ölzweig"
        case .bKrone: return en ? "Crown of life" : "Krone des Lebens"
        case .bLicht: return en ? "Light of the world" : "Licht der Welt"
        case .bAdvent: return en ? "Advent wreath" : "Adventskranz"
        case .bKrippe: return en ? "Manger" : "Krippe"
        case .bPalm: return en ? "Palm Sunday" : "Palmsonntag"
        case .bKarfreitag: return en ? "Good Friday" : "Karfreitag"
        case .bOstern: return en ? "Easter morning" : "Ostermorgen"
        case .bHimmelfahrt: return en ? "Ascension" : "Himmelfahrt"
        case .bPfingsten: return en ? "Pentecost" : "Pfingsten"
        case .bErnte: return en ? "Harvest" : "Erntedank"
        case .dornen: return en ? "Crown of thorns" : "Dornenkrone"
        case .kreuzSkizze: return en ? "Cross sketch" : "Kreuz-Skizze"
        case .golgatha: return "Golgatha"
        case .grab: return en ? "Empty tomb" : "Leeres Grab"
        case .licht: return en ? "Light" : "Licht"
        case .stern: return en ? "Star" : "Stern"
        case .taube: return en ? "Dove" : "Taube"
        case .fisch: return en ? "Fish" : "Fisch"
        case .advent: return "Advent"
        case .morgen: return en ? "Dawn" : "Morgenrot"
        case .berge: return en ? "Mountains" : "Berge"
        case .wasser: return en ? "Water" : "Wasser"
        case .friede: return en ? "Peace" : "Friede"
        case .eigenes: return en ? "My photo" : "Eigenes Bild"
        }
    }

    var group: String {
        switch self {
        case .jesusKopf, .jesusGold, .jesusHell, .profilNacht, .profilGold, .profilHell, .dornen, .kreuzSkizze, .golgatha, .grab, .licht, .fisch: return "jesus"
        case .sAbendmahl, .sGolgatha, .sOstern, .sKrippe, .sHirte, .sSturm, .sTaufe, .sBerg, .pBlochGethsemane, .pBlochBerg, .pBlochVerklaerung, .pBlochKreuz, .pBlochGrab, .pBlochOstern, .pHofmann, .pCranach, .pGe: return "bilder"
        case .stern, .taube, .advent, .bAdvent, .bKrippe, .bPalm, .bKarfreitag, .bOstern, .bHimmelfahrt, .bPfingsten, .bErnte: return "feste"
        case .bAbendmahl, .bTaufe, .bHirte, .bArche, .bWeinstock, .bLamm, .bBrot, .bAlpha, .bDornbusch, .bTafeln, .bJona, .bHarfe, .bLeiter, .bSturm, .bBrunnen, .bRolle, .bLeuchter, .bAnker, .bChiRho, .bHerz, .bTaube, .bKrone, .bLicht, .hTaube, .hAnker, .hHerz, .hKrone, .hRolle, .hChiRho, .gLicht, .gLamm, .gTaufe, .gArche, .gDornbusch, .gHirte: return "bibel"
        case .morgen, .berge, .wasser, .friede: return "natur"
        case .eigenes: return "eigenes"
        }
    }

    var darkText: Bool { self == .friede || self == .fisch || self == .jesusHell || self == .profilHell || (motif?.light ?? false) }

    /// Ab welcher Stufe das Motiv frei ist (Code schaltet alles frei).
    var requiredLevel: Int {
        switch self {
        case .jesusHell: return 3
        case .sHirte: return 3
        case .sSturm: return 7
        case .sTaufe: return 5
        case .sBerg: return 9
        case .jesusGold: return 9
        case .profilHell: return 5
        case .profilGold: return 15
        case .golgatha: return 3
        case .bArche: return 3
        case .bWeinstock: return 3
        case .bLamm: return 5
        case .bBrot: return 5
        case .bAlpha: return 7
        case .bDornbusch: return 7
        case .bTafeln: return 9
        case .bJona: return 9
        case .bHarfe: return 11
        case .bLeiter: return 11
        case .bSturm: return 13
        case .bBrunnen: return 13
        case .bRolle: return 15
        case .bLeuchter: return 17
        case .bAnker: return 3
        case .bChiRho: return 21
        case .bHerz: return 5
        case .bTaube: return 7
        case .bKrone: return 27
        case .bPalm: return 3
        case .bKarfreitag: return 3
        case .bHimmelfahrt: return 5
        case .bPfingsten: return 5
        case .bErnte: return 3
        default: return 1
        }
    }

    struct MotifInfo { let asset: String; let top: UInt32; let bottom: UInt32; let light: Bool }

    var sceneAsset: String? {
        switch self {
        case .pBlochGethsemane: return "photo_bloch_gethsemane"
        case .pBlochBerg: return "photo_bloch_bergpredigt"
        case .pBlochVerklaerung: return "photo_bloch_verklaerung"
        case .pBlochKreuz: return "photo_bloch_kreuz"
        case .pBlochGrab: return "photo_bloch_grablegung"
        case .pBlochOstern: return "photo_bloch_auferstehung"
        case .pHofmann: return "photo_hofmann_gethsemane"
        case .pCranach: return "photo_cranach_oelberg"
        case .pGe: return "photo_ge_gethsemane"
        case .sAbendmahl: return "scene_abendmahl"
        case .sGolgatha: return "scene_golgatha"
        case .sOstern: return "scene_ostermorgen"
        case .sKrippe: return "scene_krippe"
        case .sHirte: return "scene_hirte"
        case .sSturm: return "scene_sturm"
        case .sTaufe: return "scene_taufe"
        case .sBerg: return "scene_bergpredigt"
        default: return nil
        }
    }

    var motif: MotifInfo? {
        switch self {
        case .hTaube: return MotifInfo(asset: "motif_taube", top: 0xFBF7EE, bottom: 0xE8DCC4, light: true)
        case .hAnker: return MotifInfo(asset: "motif_anker", top: 0xF4F1EA, bottom: 0xD8D2C4, light: true)
        case .hHerz: return MotifInfo(asset: "motif_herzkreuz", top: 0xFBEFEF, bottom: 0xE8CFCF, light: true)
        case .hKrone: return MotifInfo(asset: "motif_krone", top: 0xFBF5E6, bottom: 0xE6D6A8, light: true)
        case .hRolle: return MotifInfo(asset: "motif_schriftrolle", top: 0xF7F0E2, bottom: 0xE0CFAE, light: true)
        case .hChiRho: return MotifInfo(asset: "motif_chirho", top: 0xF1EEF8, bottom: 0xD6D0EA, light: true)
        case .gLicht: return MotifInfo(asset: "motif_licht", top: 0x050505, bottom: 0x2A2008, light: false)
        case .gLamm: return MotifInfo(asset: "motif_lamm", top: 0x0E1428, bottom: 0x2C3A66, light: false)
        case .gTaufe: return MotifInfo(asset: "motif_taufe", top: 0x0A2A20, bottom: 0x2E7A5E, light: false)
        case .gArche: return MotifInfo(asset: "motif_arche", top: 0x3A1E3A, bottom: 0xC8703F, light: false)
        case .gDornbusch: return MotifInfo(asset: "motif_dornbusch", top: 0x0A0A12, bottom: 0x4A1A0C, light: false)
        case .gHirte: return MotifInfo(asset: "motif_hirte", top: 0x1A1630, bottom: 0x7A4A3A, light: false)
        case .bAbendmahl: return MotifInfo(asset: "motif_abendmahl", top: 0x2A1A22, bottom: 0x6E2E36, light: false)
        case .bTaufe: return MotifInfo(asset: "motif_taufe", top: 0x10253A, bottom: 0x2B5D7A, light: false)
        case .bHirte: return MotifInfo(asset: "motif_hirte", top: 0x1B2A22, bottom: 0x4E6F52, light: false)
        case .bArche: return MotifInfo(asset: "motif_arche", top: 0x1E2236, bottom: 0x5A4A7A, light: false)
        case .bWeinstock: return MotifInfo(asset: "motif_weinstock", top: 0x22182A, bottom: 0x4C2E4E, light: false)
        case .bLamm: return MotifInfo(asset: "motif_lamm", top: 0xF2ECE0, bottom: 0xD9CCB4, light: true)
        case .bBrot: return MotifInfo(asset: "motif_brotfische", top: 0x2A2016, bottom: 0x6B4E2A, light: false)
        case .bAlpha: return MotifInfo(asset: "motif_alphaomega", top: 0x0F1220, bottom: 0x2C2A48, light: false)
        case .bDornbusch: return MotifInfo(asset: "motif_dornbusch", top: 0x2A120C, bottom: 0x7A3418, light: false)
        case .bTafeln: return MotifInfo(asset: "motif_gesetzestafeln", top: 0x1C1A16, bottom: 0x4A4232, light: false)
        case .bJona: return MotifInfo(asset: "motif_jona", top: 0x0C1E2E, bottom: 0x1E4A66, light: false)
        case .bHarfe: return MotifInfo(asset: "motif_harfe", top: 0x241A10, bottom: 0x6A4A22, light: false)
        case .bLeiter: return MotifInfo(asset: "motif_jakobsleiter", top: 0x12142A, bottom: 0x3A3A6A, light: false)
        case .bSturm: return MotifInfo(asset: "motif_sturm", top: 0x101820, bottom: 0x2C4250, light: false)
        case .bBrunnen: return MotifInfo(asset: "motif_brunnen", top: 0x1E1A14, bottom: 0x5A4C34, light: false)
        case .bRolle: return MotifInfo(asset: "motif_schriftrolle", top: 0x231C12, bottom: 0x5E4A2A, light: false)
        case .bLeuchter: return MotifInfo(asset: "motif_leuchter", top: 0x161220, bottom: 0x4A3A20, light: false)
        case .bAnker: return MotifInfo(asset: "motif_anker", top: 0x0E1A26, bottom: 0x24465E, light: false)
        case .bChiRho: return MotifInfo(asset: "motif_chirho", top: 0x14101E, bottom: 0x3E2E5A, light: false)
        case .bHerz: return MotifInfo(asset: "motif_herzkreuz", top: 0x2A1218, bottom: 0x6A2A3A, light: false)
        case .bTaube: return MotifInfo(asset: "motif_taube", top: 0x16222E, bottom: 0x3E5A72, light: false)
        case .bKrone: return MotifInfo(asset: "motif_krone", top: 0x1E1608, bottom: 0x5E4614, light: false)
        case .bLicht: return MotifInfo(asset: "motif_licht", top: 0x101420, bottom: 0x3A3222, light: false)
        case .bAdvent: return MotifInfo(asset: "motif_adventskranz", top: 0x14201A, bottom: 0x2E4A36, light: false)
        case .bKrippe: return MotifInfo(asset: "motif_krippe", top: 0x0E1228, bottom: 0x2A2A50, light: false)
        case .bPalm: return MotifInfo(asset: "motif_palmsonntag", top: 0x1C2414, bottom: 0x4A5E2A, light: false)
        case .bKarfreitag: return MotifInfo(asset: "motif_karfreitag", top: 0x140E12, bottom: 0x3A1E22, light: false)
        case .bOstern: return MotifInfo(asset: "motif_ostermorgen", top: 0x2B2440, bottom: 0xC8703F, light: false)
        case .bHimmelfahrt: return MotifInfo(asset: "motif_himmelfahrt", top: 0x1A2A44, bottom: 0x6A8AB0, light: false)
        case .bPfingsten: return MotifInfo(asset: "motif_pfingsten", top: 0x2A1410, bottom: 0x8A3A1E, light: false)
        case .bErnte: return MotifInfo(asset: "motif_erntedank", top: 0x2A1E0C, bottom: 0x7A5A1E, light: false)
        default: return nil
        }
    }
}

/// Einfacher, immer gleicher Zufall – damit die Skizzen bei jedem Zeichnen gleich aussehen.
struct SeededRandom {
    private var state: UInt64
    init(_ seed: UInt64) { state = seed &* 6364136223846793005 &+ 1442695040888963407 }
    mutating func next() -> Double {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return Double((state >> 33) & 0xFFFFFF) / Double(0xFFFFFF)
    }
    mutating func range(_ a: Double, _ b: Double) -> Double { a + (b - a) * next() }
}

/// Alle Motive sind selbst gezeichnet – keine fremden Bilder.
struct WallpaperArt: View {
    let style: WallpaperStyle
    let verse: String
    let reference: String
    var animated = true
    var showClock = true
    var photo: UIImage? = nil
    var photoOffset: Double = 0
    @Environment(\.accessibilityReduceMotion) private var reduce

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            let textColor: Color = style.darkText ? Color(hex: 0x232031) : .white
            ZStack {
                background(w: w, h: h)
                VStack(spacing: 0) {
                    if showClock {
                        Text("9:41")
                            .font(.app(size: w * 0.2, weight: .semibold))
                            .foregroundStyle(textColor)
                            .shadow(color: .black.opacity(style == .eigenes ? 0.4 : 0), radius: 6)
                            .padding(.top, h * 0.06)
                    }
                    Spacer()
                    if !verse.isEmpty {
                        VStack(spacing: h * 0.008) {
                            Text(verse)
                                .font(.app(size: w * 0.06, design: .serif))
                                .multilineTextAlignment(.center)
                            Text(reference)
                                .font(.app(size: w * 0.032, weight: .medium))
                                .opacity(0.8)
                        }
                        .foregroundStyle(textColor)
                        .shadow(color: .black.opacity(style == .eigenes ? 0.5 : 0), radius: 6)
                        .padding(.horizontal, w * 0.1)
                        .padding(.bottom, h * 0.14)
                    }
                }
            }
            .frame(width: w, height: h)
            .clipped()
        }
    }

    @ViewBuilder
    private func background(w: CGFloat, h: CGFloat) -> some View {
        let move = animated && !reduce
        switch style {
        case .eigenes:
            ZStack {
                Color.black
                if let photo {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                        .frame(width: w, height: h)
                        .offset(x: CGFloat(photoOffset) * w * 0.4)
                        .clipped()
                } else {
                    Image(systemName: "photo.badge.plus").font(.app(size: w * 0.18)).foregroundStyle(.white.opacity(0.6))
                }
                LinearGradient(colors: [.clear, .black.opacity(0.65)], startPoint: .center, endPoint: .bottom)
            }
        case .jesusKopf, .jesusGold, .jesusHell:
            ZStack {
                switch style {
                case .jesusGold:
                    LinearGradient(colors: [Color(hex: 0x1A1420), Color(hex: 0x3A2618), Color(hex: 0x6B4420)], startPoint: .top, endPoint: .bottom)
                case .jesusHell:
                    LinearGradient(colors: [Color(hex: 0xF7F2E9), Color(hex: 0xEADFCB)], startPoint: .top, endPoint: .bottom)
                default:
                    Color(hex: 0x0B0B0D)
                }
                if style != .jesusHell {
                    RadialGradient(colors: [(style == .jesusGold ? Color(hex: 0xE6BE85) : .white).opacity(move ? 0.16 : 0.12), .clear],
                                   center: .init(x: 0.5, y: 0.34), startRadius: 0, endRadius: w * 0.7)
                }
                Image("JesusLinie")
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .foregroundStyle(style == .jesusGold ? Color(hex: 0xF1D3A1) : (style == .jesusHell ? Color(hex: 0x2A2430) : Color.white.opacity(0.94)))
                    .frame(width: w * 1.02)
                    .position(x: w / 2, y: h * 0.53)
                LinearGradient(colors: [.clear, (style == .jesusHell ? Color(hex: 0xEADFCB) : Color.black).opacity(0.75)],
                               startPoint: .init(x: 0.5, y: 0.62), endPoint: .bottom)
            }
        case .profilNacht, .profilGold, .profilHell:
            ZStack {
                switch style {
                case .profilGold:
                    LinearGradient(colors: [Color(hex: 0x1A1420), Color(hex: 0x3A2618), Color(hex: 0x6B4420)], startPoint: .top, endPoint: .bottom)
                case .profilHell:
                    LinearGradient(colors: [Color(hex: 0xF7F2E9), Color(hex: 0xEADFCB)], startPoint: .top, endPoint: .bottom)
                default:
                    LinearGradient(colors: [Color(hex: 0x0B0B0D), Color(hex: 0x15171F)], startPoint: .top, endPoint: .bottom)
                }
                if style != .profilHell {
                    RadialGradient(colors: [(style == .profilGold ? Color(hex: 0xE6BE85) : .white).opacity(0.14), .clear],
                                   center: .init(x: 0.45, y: 0.38), startRadius: 0, endRadius: w * 0.7)
                }
                Image("JesusProfil")
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .foregroundStyle(style == .profilGold ? Color(hex: 0xF1D3A1) : (style == .profilHell ? Color(hex: 0x2A2430) : Color.white.opacity(0.94)))
                    .frame(width: w * 1.05)
                    .position(x: w / 2, y: h * 0.52)
                LinearGradient(colors: [.clear, (style == .profilHell ? Color(hex: 0xEADFCB) : Color.black).opacity(0.75)],
                               startPoint: .init(x: 0.5, y: 0.62), endPoint: .bottom)
            }
        case .dornen:
            ZStack {
                Color(hex: 0x0B0B0D)
                SketchCross(seed: 7).stroke(Color.white.opacity(0.16), lineWidth: 1.2)
                    .frame(width: w * 0.5, height: h * 0.55).position(x: w / 2, y: h * 0.47)
                ThornCrown(seed: 3).stroke(Color.white.opacity(0.92), style: StrokeStyle(lineWidth: max(1, w * 0.004), lineCap: .round))
                    .frame(width: w * 0.78, height: w * 0.42)
                    .position(x: w / 2, y: h * 0.42)
                    .shadow(color: .white.opacity(0.15), radius: 8)
            }
        case .kreuzSkizze:
            ZStack {
                Color(hex: 0x0B0B0D)
                SketchCross(seed: 11).stroke(Color.white.opacity(0.9), style: StrokeStyle(lineWidth: max(1, w * 0.004), lineCap: .round))
                    .frame(width: w * 0.55, height: h * 0.6)
                    .position(x: w / 2, y: h * 0.45)
                SketchHatch(seed: 5).stroke(Color.white.opacity(0.18), lineWidth: 1)
                    .frame(width: w, height: h * 0.18).position(x: w / 2, y: h * 0.82)
            }
        case .golgatha:
            ZStack {
                LinearGradient(colors: [Color(hex: 0x1A0F1C), Color(hex: 0x6B2A2A), Color(hex: 0xC8703F)],
                               startPoint: .top, endPoint: .bottom)
                SunGlow(move: move).frame(width: w * 0.7, height: w * 0.7).position(x: w / 2, y: h * 0.62)
                Hill().fill(Color(hex: 0x120B10)).frame(width: w * 1.2, height: h * 0.3).position(x: w / 2, y: h * 0.86)
                CrossShape().fill(Color(hex: 0x120B10)).frame(width: w * 0.2, height: h * 0.3).position(x: w / 2, y: h * 0.6)
                CrossShape().fill(Color(hex: 0x120B10)).frame(width: w * 0.13, height: h * 0.2).position(x: w * 0.25, y: h * 0.68)
                CrossShape().fill(Color(hex: 0x120B10)).frame(width: w * 0.13, height: h * 0.2).position(x: w * 0.75, y: h * 0.68)
            }
        case .grab:
            ZStack {
                LinearGradient(colors: [Color(hex: 0x2A3A5C), Color(hex: 0xC98B6B), Color(hex: 0xF3D3A0)],
                               startPoint: .top, endPoint: .bottom)
                SunGlow(move: move).frame(width: w, height: w).position(x: w * 0.35, y: h * 0.6)
                RoundedRectangle(cornerRadius: w * 0.3).fill(Color(hex: 0x3B2E2A))
                    .frame(width: w * 0.9, height: h * 0.4).position(x: w * 0.45, y: h * 0.82)
                Ellipse().fill(Color(hex: 0x120D0C)).frame(width: w * 0.28, height: h * 0.15).position(x: w * 0.4, y: h * 0.74)
                Circle().fill(Color(hex: 0x5A4A42)).frame(width: w * 0.34).position(x: w * 0.8, y: h * 0.76)
                Rectangle().fill(Color(hex: 0x2A201D)).frame(height: h * 0.12).position(x: w / 2, y: h * 0.96)
            }
        case .licht:
            ZStack {
                Color(hex: 0x141A2A)
                TimelineView(.animation(paused: !move)) { ctx in
                    let angle = move ? ctx.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 60) * 6 : 0
                    AngularGradient(gradient: Gradient(colors: Array(repeating: [Color(hex: 0xF0C88C).opacity(0.12), .clear, .clear], count: 12).flatMap { $0 }),
                                    center: .center)
                        .frame(width: w * 2, height: w * 2)
                        .clipShape(Circle())
                        .rotationEffect(.degrees(angle))
                }
                .position(x: w / 2, y: h * 0.46)
                RadialGradient(colors: [Color(hex: 0xF0C88C).opacity(0.45), .clear], center: .center, startRadius: 0, endRadius: w * 0.45)
                    .position(x: w / 2, y: h * 0.46)
                CrossShape().fill(Color(hex: 0xF4DDB3)).frame(width: w * 0.24, height: h * 0.22).position(x: w / 2, y: h * 0.46)
            }
        case .stern:
            ZStack {
                LinearGradient(colors: [Color(hex: 0x0C1226), Color(hex: 0x1D2747)], startPoint: .top, endPoint: .bottom)
                Stars(move: move, w: w, h: h)
                RadialGradient(colors: [Color(hex: 0xFFF1CF).opacity(0.5), .clear], center: .center, startRadius: 0, endRadius: w * 0.3)
                    .frame(width: w * 0.6, height: w * 0.6).position(x: w * 0.6, y: h * 0.33)
                Image(systemName: "sparkle").font(.app(size: w * 0.14)).foregroundStyle(Color(hex: 0xFFF1CF))
                    .position(x: w * 0.6, y: h * 0.33)
                Stable().fill(Color(hex: 0x070A14)).frame(width: w * 0.5, height: h * 0.16).position(x: w * 0.45, y: h * 0.78)
                Rectangle().fill(Color(hex: 0x070A14)).frame(height: h * 0.16).position(x: w / 2, y: h * 0.94)
            }
        case .taube:
            ZStack {
                LinearGradient(colors: [Color(hex: 0xF4EFE6), Color(hex: 0xE3D8C6)], startPoint: .top, endPoint: .bottom)
                RadialGradient(colors: [Color.white, .clear], center: .center, startRadius: 0, endRadius: w * 0.5)
                    .position(x: w / 2, y: h * 0.42)
                Image(systemName: "bird.fill").font(.app(size: w * 0.3)).foregroundStyle(Color(hex: 0x9A8B73))
                    .rotationEffect(.degrees(-12)).position(x: w / 2, y: h * 0.42)
            }
        case .fisch:
            ZStack {
                Color(hex: 0xE8DCC6)
                Ichthys().stroke(Color(hex: 0x5C4A35), style: StrokeStyle(lineWidth: w * 0.012, lineCap: .round))
                    .frame(width: w * 0.55, height: w * 0.25).position(x: w / 2, y: h * 0.45)
            }
        case .morgen:
            ZStack {
                LinearGradient(colors: [Color(hex: 0x232445), Color(hex: 0x6E4A62), Color(hex: 0xD99A74)], startPoint: .top, endPoint: .bottom)
                SunGlow(move: move).frame(width: w * 0.36, height: w * 0.36).position(x: w / 2, y: h * 0.7)
                Rectangle().fill(Color(hex: 0x3A2838)).frame(height: h * 0.22).position(x: w / 2, y: h * 0.89)
            }
        case .berge:
            ZStack {
                Color(hex: 0x17223A)
                Stars(move: move, w: w, h: h)
                Mountain(points: [0, 0.45, 0.3, 0.1, 0.55, 0.5, 0.75, 0.2, 1, 0.55]).fill(Color(hex: 0x273A5A))
                    .frame(width: w * 1.2, height: h * 0.3).position(x: w / 2, y: h * 0.62)
                Mountain(points: [0, 0.3, 0.4, 0, 0.7, 0.35, 1, 0.1]).fill(Color(hex: 0x101A2C))
                    .frame(width: w, height: h * 0.32).position(x: w / 2, y: h * 0.84)
            }
        case .friede:
            ZStack {
                Color(hex: 0xEAE3D6)
                Image(systemName: "leaf")
                    .font(.app(size: w * 0.22, weight: .ultraLight))
                    .foregroundStyle(Color(hex: 0x6B7A4B))
                    .rotationEffect(.degrees(-35))
                    .position(x: w / 2, y: h * 0.45)
            }
        case .advent:
            ZStack {
                Color(hex: 0x1D1830)
                HStack(alignment: .bottom, spacing: w * 0.03) {
                    ForEach(0..<4, id: \.self) { i in
                        VStack(spacing: 2) {
                            Flame(move: move, delay: Double(i) * 0.3).frame(width: w * 0.035, height: w * 0.06)
                            RoundedRectangle(cornerRadius: 3).fill(i == 3 ? Color(hex: 0xE2B9CF) : Color(hex: 0x9C86CF))
                                .frame(width: w * 0.045, height: h * [0.09, 0.11, 0.1, 0.12][i])
                        }
                    }
                }
                .position(x: w / 2, y: h * 0.48)
            }
        case .wasser:
            ZStack {
                LinearGradient(colors: [Color(hex: 0x16324A), Color(hex: 0x0E1B2C)], startPoint: .top, endPoint: .bottom)
                Waves().stroke(Color.white.opacity(0.18), lineWidth: 1.5)
                    .frame(width: w, height: h * 0.3).position(x: w / 2, y: h * 0.6)
            }
        default:
            if let scene = style.sceneAsset {
                ZStack {
                    Image(scene)
                        .resizable()
                        .scaledToFill()
                        .frame(width: w, height: h)
                        .clipped()
                    LinearGradient(colors: [.clear, .black.opacity(0.45)], startPoint: .init(x: 0.5, y: 0.7), endPoint: .bottom)
                }
            } else if let m = style.motif {
                ZStack {
                    LinearGradient(colors: [Color(hex: m.top), Color(hex: m.bottom)], startPoint: .top, endPoint: .bottom)
                    if !m.light {
                        RadialGradient(colors: [Color(hex: 0xFFE6BE).opacity(0.20), .clear],
                                       center: .init(x: 0.5, y: 0.45), startRadius: 0, endRadius: w * 0.6)
                            .scaleEffect(move ? 1.05 : 1)
                    }
                    Image(m.asset)
                        .resizable()
                        .renderingMode(.template)
                        .scaledToFit()
                        .foregroundStyle(m.light ? Color(hex: 0x3A2E20) : Color(hex: 0xF1D3A1))
                        .frame(width: w * 0.74)
                        .position(x: w / 2, y: h * 0.46)
                }
            } else {
                Color.black
            }
        }
    }
}

// MARK: - Formen

struct CrossShape: Shape {
    func path(in r: CGRect) -> Path {
        let bw = r.width * 0.16
        var p = Path()
        p.addRoundedRect(in: CGRect(x: r.midX - bw / 2, y: r.minY, width: bw, height: r.height), cornerSize: CGSize(width: bw / 3, height: bw / 3))
        p.addRoundedRect(in: CGRect(x: r.minX, y: r.minY + r.height * 0.22, width: r.width, height: bw),
                         cornerSize: CGSize(width: bw / 3, height: bw / 3))
        return p
    }
}

/// Handgezeichnet wirkendes Kreuz aus vielen leicht versetzten Linien.
struct SketchCross: Shape {
    let seed: UInt64
    func path(in r: CGRect) -> Path {
        var rnd = SeededRandom(seed)
        var p = Path()
        let bw = r.width * 0.16
        let x0 = r.midX - bw / 2, x1 = r.midX + bw / 2
        let yb = r.minY + r.height * 0.22
        let outline: [CGPoint] = [
            CGPoint(x: x0, y: r.minY), CGPoint(x: x1, y: r.minY), CGPoint(x: x1, y: yb),
            CGPoint(x: r.maxX, y: yb), CGPoint(x: r.maxX, y: yb + bw), CGPoint(x: x1, y: yb + bw),
            CGPoint(x: x1, y: r.maxY), CGPoint(x: x0, y: r.maxY), CGPoint(x: x0, y: yb + bw),
            CGPoint(x: r.minX, y: yb + bw), CGPoint(x: r.minX, y: yb), CGPoint(x: x0, y: yb)
        ]
        for pass in 0..<3 {
            for i in 0..<outline.count {
                let a = outline[i], b = outline[(i + 1) % outline.count]
                let j = Double(pass + 1) * 2.2
                p.move(to: CGPoint(x: a.x + rnd.range(-j, j), y: a.y + rnd.range(-j, j)))
                p.addLine(to: CGPoint(x: b.x + rnd.range(-j, j), y: b.y + rnd.range(-j, j)))
            }
        }
        // Schraffur im Kreuz
        var y = r.minY + 6
        while y < r.maxY - 4 {
            let inBar = y > yb && y < yb + bw
            let left = inBar ? r.minX + 4 : x0 + 3
            let right = inBar ? r.maxX - 4 : x1 - 3
            if rnd.next() > 0.35 {
                p.move(to: CGPoint(x: left + rnd.range(0, 6), y: y))
                p.addLine(to: CGPoint(x: right - rnd.range(0, 6), y: y - rnd.range(4, 10)))
            }
            y += CGFloat(rnd.range(5, 9))
        }
        return p
    }
}

/// Dornenkrone aus verflochtenen Zweigen mit Stacheln.
struct ThornCrown: Shape {
    let seed: UInt64
    func path(in r: CGRect) -> Path {
        var rnd = SeededRandom(seed)
        var p = Path()
        let cx = r.midX, cy = r.midY, rx = r.width / 2, ry = r.height / 2
        for strand in 0..<9 {
            let phase = Double(strand) * 0.7
            var first = true
            var a = 0.0
            while a <= Double.pi * 2 + 0.01 {
                let wob = sin(a * 3 + phase) * 0.08 + rnd.range(-0.02, 0.02)
                let x = cx + rx * (1 + wob) * cos(a)
                let y = cy + ry * (1 + wob * 1.4) * sin(a)
                if first { p.move(to: CGPoint(x: x, y: y)); first = false } else { p.addLine(to: CGPoint(x: x, y: y)) }
                a += 0.12
            }
        }
        // Dornen
        for _ in 0..<70 {
            let a = rnd.range(0, Double.pi * 2)
            let x = cx + rx * cos(a), y = cy + ry * sin(a)
            let len = rnd.range(8, 22)
            let dir = a + rnd.range(-0.9, 0.9)
            p.move(to: CGPoint(x: x, y: y))
            p.addLine(to: CGPoint(x: x + len * cos(dir), y: y + len * sin(dir) * 0.8))
        }
        return p
    }
}

struct SketchHatch: Shape {
    let seed: UInt64
    func path(in r: CGRect) -> Path {
        var rnd = SeededRandom(seed)
        var p = Path()
        for _ in 0..<60 {
            let x = rnd.range(Double(r.minX), Double(r.maxX)), y = rnd.range(Double(r.minY), Double(r.maxY))
            let len = rnd.range(10, 40)
            p.move(to: CGPoint(x: x, y: y))
            p.addLine(to: CGPoint(x: x + len, y: y - len * 0.2))
        }
        return p
    }
}

struct Hill: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.minX, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX, y: r.minY + r.height * 0.6))
        p.addQuadCurve(to: CGPoint(x: r.maxX, y: r.minY + r.height * 0.6), control: CGPoint(x: r.midX, y: r.minY - r.height * 0.2))
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
        p.closeSubpath()
        return p
    }
}

struct Stable: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.minX, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX + r.width * 0.08, y: r.minY + r.height * 0.4))
        p.addLine(to: CGPoint(x: r.midX, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX - r.width * 0.08, y: r.minY + r.height * 0.4))
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
        p.closeSubpath()
        return p
    }
}

struct Ichthys: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.minX, y: r.minY))
        p.addQuadCurve(to: CGPoint(x: r.maxX * 0.98, y: r.midY), control: CGPoint(x: r.midX, y: r.maxY + r.height * 0.4))
        p.move(to: CGPoint(x: r.minX, y: r.maxY))
        p.addQuadCurve(to: CGPoint(x: r.maxX * 0.98, y: r.midY), control: CGPoint(x: r.midX, y: r.minY - r.height * 0.4))
        return p
    }
}

private struct SunGlow: View {
    let move: Bool
    @State private var up = false
    var body: some View {
        ZStack {
            Circle().fill(RadialGradient(colors: [Color(hex: 0xF6D49C).opacity(0.55), .clear], center: .center, startRadius: 0, endRadius: 200))
            Circle().fill(Color(hex: 0xF6D49C)).scaleEffect(0.35)
        }
        .offset(y: up || !move ? 0 : 30)
        .onAppear { withAnimation(.easeOut(duration: 3)) { up = true } }
    }
}

private struct Flame: View {
    let move: Bool
    let delay: Double
    @State private var f = false
    var body: some View {
        Ellipse().fill(Color(hex: 0xF6D49C))
            .scaleEffect(x: f ? 0.9 : 1.05, y: f ? 1.08 : 0.94, anchor: .bottom)
            .onAppear {
                guard move else { return }
                withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true).delay(delay)) { f = true }
            }
    }
}

private struct Stars: View {
    let move: Bool
    let w: CGFloat
    let h: CGFloat
    @State private var on = false
    var body: some View {
        let pts: [(CGFloat, CGFloat, Double)] = [(0.2, 0.3, 0), (0.68, 0.22, 0.8), (0.4, 0.38, 1.4), (0.85, 0.42, 0.4),
                                                  (0.35, 0.18, 1.1), (0.12, 0.44, 0.6), (0.9, 0.15, 0.9)]
        ZStack {
            ForEach(0..<pts.count, id: \.self) { i in
                Circle().fill(.white).frame(width: 3, height: 3)
                    .opacity(on ? 1 : 0.3)
                    .animation(move ? .easeInOut(duration: 1.3).repeatForever(autoreverses: true).delay(pts[i].2) : nil, value: on)
                    .position(x: w * pts[i].0, y: h * pts[i].1)
            }
        }
        .onAppear { on = true }
    }
}

private struct Mountain: Shape {
    let points: [CGFloat]
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.minX, y: r.maxY))
        stride(from: 0, to: points.count - 1, by: 2).forEach { i in
            p.addLine(to: CGPoint(x: r.minX + points[i] * r.width, y: r.minY + points[i + 1] * r.height))
        }
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
        p.closeSubpath()
        return p
    }
}

private struct Waves: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        for line in 0..<6 {
            let y = r.minY + CGFloat(line) * r.height / 6
            p.move(to: CGPoint(x: r.minX, y: y))
            for x in stride(from: 0, through: r.width, by: 6) {
                p.addLine(to: CGPoint(x: r.minX + x, y: y + sin((x / r.width) * .pi * 4 + CGFloat(line)) * 8))
            }
        }
        return p
    }
}

// MARK: - Ansichten

struct WallpaperChoice: Identifiable {
    let id = UUID()
    let style: WallpaperStyle
    let photo: UIImage?
}

struct WallpaperView: View {
    @AppStorage("lang") private var lang = "de"
    @AppStorage("translation") private var translation = "de"
    @Environment(\.dismiss) private var dismiss
    @State private var filter = "alle"
    @State private var chosen: WallpaperChoice? = nil
    @State private var pickerItem: PhotosPickerItem? = nil
    @State private var locked: WallpaperStyle? = nil
    @ObservedObject private var game = GameStore.shared

    private var t: Loc { Loc(lang) }
    private var en: Bool { lang != "de" }
    private var verse: DailyVerse { VerseStore.verse(for: Date()) }

    var body: some View {
        let bEn = Tr.en(translation)
        let styles = WallpaperStyle.drawn.filter { filter == "alle" || $0.group == filter }
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 10) {
                    Button { dismiss() } label: { Image(systemName: "chevron.left") }
                        .buttonStyle(RoundIconButtonStyle())
                        .accessibilityLabel(t("Zurück", "Back"))
                    Text("Wallpaper").font(.app(size: 26, weight: .bold)).foregroundStyle(Theme.text)
                }
                .padding(.top, 12)
                ScrollView(.horizontal) {
                    HStack(spacing: 8) {
                        Chip(title: t("Alle", "All"), selected: filter == "alle") { filter = "alle" }
                        Chip(title: t("\(PaintingItem.all.count) Gemälde", "\(PaintingItem.all.count) paintings"), selected: filter == "gemaelde") { filter = "gemaelde" }
                        Chip(title: t("Bilder", "Pictures"), selected: filter == "bilder") { filter = "bilder" }
                        Chip(title: t("Jesus & Kreuz", "Jesus & cross"), selected: filter == "jesus") { filter = "jesus" }
                        Chip(title: t("Biblisch", "Biblical"), selected: filter == "bibel") { filter = "bibel" }
                        Chip(title: t("Feste", "Feasts"), selected: filter == "feste") { filter = "feste" }
                        Chip(title: t("Natur", "Nature"), selected: filter == "natur") { filter = "natur" }
                    }
                    .padding(.horizontal, 20)
                }
                .scrollIndicators(.hidden)
                .padding(.horizontal, -20)

                NavigationLink { StudioView() } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "paintpalette")
                            .font(.app(size: 20)).foregroundStyle(Theme.gold)
                            .frame(width: 44, height: 44)
                            .background(Theme.gold.opacity(0.15), in: RoundedRectangle(cornerRadius: 14))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(t("Wallpaper-Studio", "Wallpaper studio")).font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.text)
                            Text(t("Selbst gestalten: Farben, Schriften, Emojis, Motive", "Design your own: colors, fonts, emojis, art")).font(.app(size: 12)).foregroundStyle(Theme.muted)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").font(.app(size: 13, weight: .semibold)).foregroundStyle(Theme.muted)
                    }
                    .padding(12).card(radius: 20)
                }
                .buttonStyle(.plain)

                PhotosPicker(selection: $pickerItem, matching: .images) {
                    HStack(spacing: 12) {
                        Image(systemName: "photo.badge.plus")
                            .font(.app(size: 20)).foregroundStyle(Theme.gold)
                            .frame(width: 44, height: 44)
                            .background(Theme.gold.opacity(0.15), in: RoundedRectangle(cornerRadius: 14))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(t("Eigenes Bild mit Tagesvers", "Your own photo with today's verse"))
                                .font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.text)
                            Text(t("Foto aus deiner Galerie wählen", "Pick a photo from your library"))
                                .font(.app(size: 12)).foregroundStyle(Theme.muted)
                        }
                        Spacer()
                    }
                    .padding(12)
                    .card(Theme.goldSoft, stroke: Theme.gold.opacity(0.25), radius: 20)
                }
                .onChange(of: pickerItem) { _, item in
                    guard let item else { return }
                    Task {
                        if let data = try? await item.loadTransferable(type: Data.self), let img = UIImage(data: data) {
                            chosen = WallpaperChoice(style: .eigenes, photo: img)
                        }
                        pickerItem = nil
                    }
                }

                MyPicturesStrip { img in chosen = WallpaperChoice(style: .eigenes, photo: img) }

                if filter == "gemaelde" {
                    PaintingGallery { img in chosen = WallpaperChoice(style: .eigenes, photo: img) }
                } else {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
                    ForEach(styles) { s in
                        let open = game.isUnlocked(level: s.requiredLevel)
                        Button {
                            if open { chosen = WallpaperChoice(style: s, photo: nil) } else { locked = s }
                        } label: {
                            WallpaperArt(style: s, verse: verse.kern(bEn), reference: verse.reference(bEn, short: true))
                                .aspectRatio(9 / 19.5, contentMode: .fit)
                                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(alignment: .bottom) {
                                    Text(s.name(en))
                                        .font(.app(size: 10.5, weight: .semibold))
                                        .lineLimit(1)
                                        .padding(.horizontal, 8).padding(.vertical, 3)
                                        .background(.ultraThinMaterial, in: Capsule())
                                        .padding(.bottom, 6)
                                }
                                .overlay {
                                    if !open {
                                        ZStack {
                                            RoundedRectangle(cornerRadius: 18, style: .continuous).fill(.black.opacity(0.45))
                                            VStack(spacing: 4) {
                                                Image(systemName: "lock.fill").font(.app(size: 16))
                                                Text(t("Stufe \(s.requiredLevel)", "Rank \(s.requiredLevel)")).font(.app(size: 10.5, weight: .semibold))
                                            }
                                            .foregroundStyle(.white)
                                        }
                                    }
                                }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .riseIn(0)
                }
                Text(t("Tippe auf ein Motiv, um es mit dem heutigen Vers in deinen Fotos zu speichern. Danach in den Einstellungen → Hintergrundbild auswählen.",
                       "Tap a design to save it with today's verse to your photos. Then pick it in Settings → Wallpaper."))
                    .font(.app(size: 12.5)).foregroundStyle(Theme.muted)
            }
            .padding(.horizontal, 20)
            .tabBarSpace()
        }
        .scrollIndicators(.hidden)
        .background(AppBackground())
        .toolbar(.hidden, for: .navigationBar)
        .sheet(item: $chosen) { c in WallpaperDetail(style: c.style, photo: c.photo) }
        .alert(t("Noch gesperrt", "Still locked"), isPresented: Binding(get: { locked != nil }, set: { if !$0 { locked = nil } })) {
            Button("OK", role: .cancel) { locked = nil }
        } message: {
            if let l = locked {
                Text(t("„\(l.name(false))“ wird ab Stufe \(l.requiredLevel) „\(Ranks.rank(l.requiredLevel).de)“ frei – oder mit deinem Freischalt-Code.",
                       "\"\(l.name(true))\" unlocks at rank \(l.requiredLevel) – or with your unlock code."))
            }
        }
    }
}

struct WallpaperDetail: View {
    let style: WallpaperStyle
    var photo: UIImage? = nil
    @AppStorage("lang") private var lang = "de"
    @AppStorage("translation") private var translation = "de"
    @State private var withVerse = true
    @State private var saved = false
    @State private var offset = 0.0
    @State private var verseIndex = 0
    @State private var look: PhotoLook = .original
    @State private var processed: UIImage? = nil

    private var shownPhoto: UIImage? { look == .original ? photo : (processed ?? photo) }

    var body: some View {
        let t = Loc(lang)
        let bEn = Tr.en(translation)
        let list = [VerseStore.verse(for: Date())] + VerseStore.regular
        let verse = list[verseIndex % list.count]
        VStack(spacing: 14) {
            WallpaperArt(style: style, verse: withVerse ? verse.kern(bEn) : "", reference: withVerse ? verse.reference(bEn) : "",
                         photo: shownPhoto, photoOffset: offset)
                .aspectRatio(9 / 19.5, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
                .padding(.horizontal, 44)
            if photo != nil {
                HStack(spacing: 6) {
                    ForEach(PhotoLook.allCases, id: \.self) { l in
                        Chip(title: l.title(lang != "de"), selected: look == l) {
                            look = l
                            processed = photo.flatMap { l.apply($0) }
                        }
                    }
                }
                HStack {
                    Image(systemName: "arrow.left.and.right").foregroundStyle(Theme.muted)
                    Slider(value: $offset, in: -1...1)
                }
                .padding(.horizontal, 30)
                .accessibilityLabel(t("Bildausschnitt verschieben", "Move image"))
            }
            HStack(spacing: 10) {
                Toggle(t("Vers zeigen", "Show verse"), isOn: $withVerse)
                Button {
                    verseIndex += 1
                } label: { Image(systemName: "shuffle") }
                    .buttonStyle(RoundIconButtonStyle())
                    .accessibilityLabel(t("Anderer Vers", "Another verse"))
                    .disabled(!withVerse)
            }
            .padding(.horizontal, 30)
            Button {
                save(verse: verse, bEn: bEn)
            } label: {
                Label(saved ? t("Gespeichert ✓", "Saved ✓") : t("In Fotos speichern", "Save to Photos"),
                      systemImage: saved ? "checkmark" : "square.and.arrow.down")
            }
            .buttonStyle(PrimaryButtonStyle())
            .sensoryFeedback(.success, trigger: saved)
        }
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppBackground())
        .presentationDragIndicator(.visible)
    }

    @MainActor
    private func save(verse: DailyVerse, bEn: Bool) {
        let art = WallpaperArt(style: style,
                               verse: withVerse ? verse.kern(bEn) : "",
                               reference: withVerse ? verse.reference(bEn) : "",
                               animated: false, showClock: false,
                               photo: shownPhoto, photoOffset: offset)
            .frame(width: 430, height: 932)
        let renderer = ImageRenderer(content: art)
        renderer.scale = 3
        if let image = renderer.uiImage {
            UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
            saved = true
        }
    }
}


// MARK: - Eigene Bilder

/// Bild-Looks für eigene Fotos (z. B. dein T-Shirt-Motiv als weiße Linien auf Schwarz).
enum PhotoLook: String, CaseIterable {
    case original, kontrast, linien, gold
    func title(_ en: Bool) -> String {
        switch self {
        case .original: return "Original"
        case .kontrast: return en ? "Contrast" : "Kontrast"
        case .linien: return en ? "Lines" : "Linien"
        case .gold: return "Gold"
        }
    }
    func apply(_ img: UIImage) -> UIImage? {
        guard self != .original, let ci = CIImage(image: img) else { return img }
        let ctx = CIContext()
        var out: CIImage
        switch self {
        case .kontrast:
            out = ci.applyingFilter("CIPhotoEffectNoir")
                .applyingFilter("CIColorControls", parameters: [kCIInputContrastKey: 1.6, kCIInputBrightnessKey: -0.08])
        case .linien, .gold:
            let gray = ci.applyingFilter("CIPhotoEffectMono")
                .applyingFilter("CIColorControls", parameters: [kCIInputContrastKey: 2.2, kCIInputBrightnessKey: -0.12])
            // helle Linien bleiben hell, alles andere wird schwarz
            let lines = gray.applyingFilter("CIColorMatrix", parameters: [
                "inputRVector": CIVector(x: 1.6, y: 0, z: 0, w: 0),
                "inputGVector": CIVector(x: 0, y: 1.6, z: 0, w: 0),
                "inputBVector": CIVector(x: 0, y: 0, z: 1.6, w: 0),
                "inputBiasVector": CIVector(x: -0.55, y: -0.55, z: -0.55, w: 0)])
            if self == .gold {
                out = lines.applyingFilter("CIColorMatrix", parameters: [
                    "inputRVector": CIVector(x: 0.95, y: 0, z: 0, w: 0),
                    "inputGVector": CIVector(x: 0, y: 0.78, z: 0, w: 0),
                    "inputBVector": CIVector(x: 0, y: 0, z: 0.5, w: 0)])
            } else {
                out = lines
            }
        default:
            out = ci
        }
        guard let cg = ctx.createCGImage(out, from: ci.extent) else { return img }
        return UIImage(cgImage: cg, scale: img.scale, orientation: img.imageOrientation)
    }
}

/// Speichert eigene Wallpaper-Fotos in der App.
enum MyPictures {
    static var folder: URL {
        let base = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let url = base.appendingPathComponent("MeineBilder", isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }
    static func all() -> [URL] {
        let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: [.creationDateKey])) ?? []
        return files.filter { $0.pathExtension == "jpg" }.sorted { $0.lastPathComponent > $1.lastPathComponent }
    }
    static func add(_ img: UIImage) {
        let name = String(Int(Date().timeIntervalSince1970 * 1000)) + ".jpg"
        if let d = img.jpegData(compressionQuality: 0.9) { try? d.write(to: folder.appendingPathComponent(name)) }
    }
    static func remove(_ url: URL) { try? FileManager.default.removeItem(at: url) }
}

struct MyPicturesStrip: View {
    let onPick: (UIImage) -> Void
    @AppStorage("lang") private var lang = "de"
    @State private var items: [URL] = []
    @State private var picker: [PhotosPickerItem] = []

    var body: some View {
        let t = Loc(lang)
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(t("Meine Bilder", "My pictures")).font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.text)
                Spacer()
                Text(t("Lange drücken zum Löschen", "Long-press to delete")).font(.app(size: 11)).foregroundStyle(Theme.muted)
            }
            ScrollView(.horizontal) {
                HStack(spacing: 10) {
                    PhotosPicker(selection: $picker, maxSelectionCount: 10, matching: .images) {
                        VStack(spacing: 6) {
                            Image(systemName: "plus").font(.app(size: 22, weight: .semibold))
                            Text(t("Bilder\nhinzufügen", "Add\npictures")).font(.app(size: 11, weight: .semibold)).multilineTextAlignment(.center)
                        }
                        .foregroundStyle(Theme.gold)
                        .frame(width: 84, height: 150)
                        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Theme.gold.opacity(0.5), style: StrokeStyle(lineWidth: 1.5, dash: [5])))
                    }
                    ForEach(items, id: \.self) { url in
                        if let img = UIImage(contentsOfFile: url.path) {
                            Button { onPick(img) } label: {
                                Image(uiImage: img).resizable().scaledToFill()
                                    .frame(width: 84, height: 150)
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                            }
                            .buttonStyle(.plain)
                            .contextMenu {
                                Button(role: .destructive) { MyPictures.remove(url); items = MyPictures.all() } label: {
                                    Label(t("Löschen", "Delete"), systemImage: "trash")
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
            .scrollIndicators(.hidden)
            .padding(.horizontal, -20)
            Text(t("Tipp: Foto von deinem Lieblingsmotiv aufnehmen und den Look „Linien“ oder „Gold“ wählen.",
                   "Tip: take a photo of your favorite design and choose the \"Lines\" or \"Gold\" look."))
                .font(.app(size: 11.5)).foregroundStyle(Theme.muted)
        }
        .onAppear { items = MyPictures.all() }
        .onChange(of: picker) { _, list in
            guard !list.isEmpty else { return }
            Task {
                for item in list {
                    if let data = try? await item.loadTransferable(type: Data.self), let img = UIImage(data: data) {
                        MyPictures.add(img)
                    }
                }
                picker = []
                items = MyPictures.all()
            }
        }
    }
}


// MARK: - 350 gemeinfreie Gemälde (Wikimedia Commons), werden erst beim Anschauen geladen

struct PaintingItem: Decodable, Identifiable, Hashable {
    let id: String
    let de: String
    let en: String
    let a: String
    let u: String
    let w: Int?
    /// Themen: w Weihnachten, o Ostern, m Maria
    let k: String?
    /// Groß genug für jedes Handy, aber nie das riesige Original (spart Zeit und Speicher)
    var full: URL? {
        guard (w ?? 0) > 1920, let r = u.range(of: "/commons/") else { return URL(string: u) }
        let path = String(u[r.upperBound...]), name = path.split(separator: "/").last.map(String.init) ?? ""
        return URL(string: "https://upload.wikimedia.org/wikipedia/commons/thumb/\(path)/1920px-\(name)")
    }
    /// Kleines Vorschaubild (330 px) von Wikimedia
    var thumb: URL? {
        if u.contains("/thumb/") { return URL(string: u.replacingOccurrences(of: #"/\d+px-"#, with: "/330px-", options: .regularExpression)) }
        guard let r = u.range(of: "/commons/") else { return full }
        let path = String(u[r.upperBound...]); let name = path.split(separator: "/").last.map(String.init) ?? ""
        return URL(string: "https://upload.wikimedia.org/wikipedia/commons/thumb/\(path)/330px-\(name)")
    }
    static let all: [PaintingItem] = {
        guard let url = Bundle.main.url(forResource: "paintings_extra", withExtension: "json"),
              let d = try? Data(contentsOf: url) else { return [] }
        return (try? JSONDecoder().decode([PaintingItem].self, from: d)) ?? []
    }()
}

struct PaintingGallery: View {
    let onPick: (UIImage) -> Void
    @AppStorage("lang") private var lang = "de"
    @State private var artist = "alle"
    @State private var loadingID: String? = nil
    @State private var failed = false
    private var en: Bool { lang != "de" }

    var body: some View {
        let t = Loc(lang)
        let list = PaintingItem.all.filter { artist == "alle" || $0.a == artist || (artist.count == 1 && ($0.k ?? "").contains(artist)) || (artist == "meister" && !["James Tissot", "Carl Bloch", "Gustave Doré"].contains($0.a)) }
        VStack(alignment: .leading, spacing: 12) {
            Text(t("\(PaintingItem.all.count) echte Gemälde – gemeinfrei über Wikimedia Commons. Antippen, Vers dazu, speichern. Braucht Internet.",
                   "\(PaintingItem.all.count) real paintings – public domain via Wikimedia Commons. Tap, add a verse, save. Needs internet."))
                .font(.app(size: 12.5)).foregroundStyle(Theme.muted)
            ScrollView(.horizontal) { HStack(spacing: 8) {
                ForEach([("alle", t("Alle", "All")), ("w", t("Weihnachten", "Christmas")), ("o", t("Ostern", "Easter")), ("m", t("Maria", "Mary")), ("James Tissot", "Tissot"), ("Carl Bloch", "Bloch"), ("Gustave Doré", "Doré"), ("meister", t("Alte Meister", "Old masters"))], id: \.0) { k, title in
                    Chip(title: title, selected: artist == k) { artist = k }
                }
            } }.scrollIndicators(.hidden)
            if failed {
                Label(t("Bild konnte nicht geladen werden – bitte Internet prüfen.", "Could not load the picture – please check your internet."), systemImage: "wifi.exclamationmark")
                    .font(.app(size: 13)).foregroundStyle(Theme.rose)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
                ForEach(list) { p in
                    Button { load(p) } label: {
                        ZStack(alignment: .bottom) {
                            AsyncImage(url: p.thumb) { phase in
                                switch phase {
                                case .success(let img): img.resizable().scaledToFill()
                                case .failure: LinearGradient(colors: [Color(hex: 0x2A3554), Color(hex: 0x0E1220)], startPoint: .top, endPoint: .bottom)
                                default: Theme.card2.overlay(ProgressView().tint(Theme.gold))
                                }
                            }
                            .frame(minWidth: 0, maxWidth: .infinity).aspectRatio(9 / 16, contentMode: .fill)
                            .clipped()
                            VStack(spacing: 1) {
                                Text(en ? p.en : p.de).font(.app(size: 10, weight: .semibold)).lineLimit(2).multilineTextAlignment(.center)
                                Text(p.a).font(.app(size: 9)).opacity(0.8)
                            }
                            .foregroundStyle(.white).padding(6).frame(maxWidth: .infinity)
                            .background(LinearGradient(colors: [.clear, .black.opacity(0.75)], startPoint: .top, endPoint: .bottom))
                            if loadingID == p.id { Color.black.opacity(0.4); ProgressView().tint(.white).padding(.bottom, 60) }
                        }
                        .aspectRatio(9 / 16, contentMode: .fit)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .disabled(loadingID != nil)
                }
            }
        }
    }

    private func load(_ p: PaintingItem) {
        guard let url = p.full else { return }
        loadingID = p.id; failed = false
        Task {
            var req = URLRequest(url: url); req.setValue("JesusBibelVerse/3.0 (iOS)", forHTTPHeaderField: "User-Agent")
            let img = (try? await URLSession.shared.data(for: req)).flatMap { UIImage(data: $0.0) }
            await MainActor.run {
                loadingID = nil
                if let img { onPick(img) } else { failed = true }
            }
        }
    }
}
