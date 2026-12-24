import Foundation

// MARK: - Farbthema

enum AccentTheme: String, CaseIterable {
    case gold, salbei, lavendel, rose, himmel, glut, purpur, tuerkis, oliv, bordeaux, mitternacht, koralle, silber, wueste, smaragd, ozean, sonne, rubin, petrol, kupfer, minze, himbeere, schiefer, weinrot,
         graphit, nebel, stein, asche, sand, taupe, leinen, moos, daemmerung, rosenholz, schilf, perle

    static var current: AccentTheme {
        AccentTheme(rawValue: UserDefaults.standard.string(forKey: "accentTheme") ?? "gold") ?? .gold
    }

    var rewardID: String { "theme.\(rawValue)" }

    var light: UInt32 {
        switch self {
        case .gold: return 0x9A6B24
        case .salbei: return 0x355E4E
        case .lavendel: return 0x5F4BA6
        case .rose: return 0xA34F4F
        case .himmel: return 0x2F5F8F
        case .glut: return 0xB5512A
        case .purpur: return 0x6B3FA0
        case .tuerkis: return 0x1F7A78
        case .oliv: return 0x5E6B2A
        case .bordeaux: return 0x7A2238
        case .mitternacht: return 0x2B3F8C
        case .koralle: return 0xC0503A
        case .silber: return 0x5B6370
        case .wueste: return 0x8A6A3A
        case .smaragd: return 0x1E7A52
        case .ozean: return 0x1F5F8F
        case .sonne: return 0x9A7A10
        case .rubin: return 0x9A1C3A
        case .petrol: return 0x16656E
        case .kupfer: return 0x9A5A2A
        case .minze: return 0x2E8A6E
        case .himbeere: return 0xA02A6A
        case .schiefer: return 0x44506A
        case .weinrot: return 0x6E1E2E
        case .graphit: return 0x4A4D52
        case .nebel: return 0x5E6672
        case .stein: return 0x6A6560
        case .asche: return 0x57575A
        case .sand: return 0x7D6A50
        case .taupe: return 0x6E5F58
        case .leinen: return 0x7A7262
        case .moos: return 0x55634A
        case .daemmerung: return 0x4E5677
        case .rosenholz: return 0x8A5E62
        case .schilf: return 0x5C6E66
        case .perle: return 0x6E6A78
        }
    }
    var dark: UInt32 {
        switch self {
        case .gold: return 0xE6BE85
        case .salbei: return 0xA7C4B5
        case .lavendel: return 0xC9BBEE
        case .rose: return 0xE3A6A6
        case .himmel: return 0x9FC0E0
        case .glut: return 0xF0A57A
        case .purpur: return 0xC7A6F0
        case .tuerkis: return 0x8FDCD6
        case .oliv: return 0xC8D48E
        case .bordeaux: return 0xE79AAE
        case .mitternacht: return 0xA9B9F5
        case .koralle: return 0xFFAE98
        case .silber: return 0xD3D9E2
        case .wueste: return 0xE8CFA2
        case .smaragd: return 0x7FD8A8
        case .ozean: return 0x8CC8F0
        case .sonne: return 0xF2D36B
        case .rubin: return 0xF08AA4
        case .petrol: return 0x7CC8CF
        case .kupfer: return 0xE8A877
        case .minze: return 0xA2E8CF
        case .himbeere: return 0xF09AC8
        case .schiefer: return 0xB6C2DA
        case .weinrot: return 0xD98A9A
        case .graphit: return 0xC4C7CC
        case .nebel: return 0xB9C1CC
        case .stein: return 0xCFC8BF
        case .asche: return 0xA9A9AE
        case .sand: return 0xD9C7AA
        case .taupe: return 0xC9B8AE
        case .leinen: return 0xE3DAC6
        case .moos: return 0xB8C6A8
        case .daemmerung: return 0xB4BADA
        case .rosenholz: return 0xDDB8BC
        case .schilf: return 0xB5CAC1
        case .perle: return 0xD6D2DE
        }
    }
    var onDark: UInt32 {
        switch self {
        case .gold: return 0x2A1F10
        case .salbei: return 0x14201C
        case .lavendel: return 0x1F1A33
        case .rose: return 0x2E1A1A
        case .himmel: return 0x102030
        case .glut: return 0x2A140A
        case .purpur: return 0x1E1230
        case .tuerkis: return 0x0C2423
        case .oliv: return 0x1C2010
        case .bordeaux: return 0x2A0C14
        case .mitternacht: return 0x0E1430
        case .koralle: return 0x2E120C
        case .silber: return 0x1C1F24
        case .wueste: return 0x2A2012
        case .smaragd: return 0x0C2418
        case .ozean: return 0x0A1A2A
        case .sonne: return 0x2A2208
        case .rubin: return 0x2A0812
        case .petrol: return 0x08201F
        case .kupfer: return 0x2A160A
        case .minze: return 0x0C241C
        case .himbeere: return 0x2A0A1C
        case .schiefer: return 0x141922
        case .weinrot: return 0x200A10
        case .graphit: return 0x18191B
        case .nebel: return 0x16191D
        case .stein: return 0x1E1C19
        case .asche: return 0x161617
        case .sand: return 0x241D13
        case .taupe: return 0x201915
        case .leinen: return 0x221F18
        case .moos: return 0x171D12
        case .daemmerung: return 0x141726
        case .rosenholz: return 0x24161A
        case .schilf: return 0x15201C
        case .perle: return 0x1C1A21
        }
    }
    var softLight: UInt32 {
        switch self {
        case .gold: return 0xF4E7D2
        case .salbei: return 0xE4EFE8
        case .lavendel: return 0xEEE9FA
        case .rose: return 0xF6E4E4
        case .himmel: return 0xE3EDF7
        case .glut: return 0xF8E6DC
        case .purpur: return 0xEFE6FA
        case .tuerkis: return 0xDDF3F1
        case .oliv: return 0xEEF1DC
        case .bordeaux: return 0xF5DDE3
        case .mitternacht: return 0xE1E6FA
        case .koralle: return 0xFBE3DC
        case .silber: return 0xEBEEF2
        case .wueste: return 0xF5EBDA
        case .smaragd: return 0xDDF3E8
        case .ozean: return 0xE0EEF8
        case .sonne: return 0xF8F0D0
        case .rubin: return 0xF8DDE4
        case .petrol: return 0xDBEEF0
        case .kupfer: return 0xF6E4D6
        case .minze: return 0xE0F5EE
        case .himbeere: return 0xF8DDEC
        case .schiefer: return 0xE6E9F0
        case .weinrot: return 0xF2DCE0
        case .graphit: return 0xECEDEF
        case .nebel: return 0xE9ECF0
        case .stein: return 0xEFEDE9
        case .asche: return 0xEBEBEC
        case .sand: return 0xF3ECE0
        case .taupe: return 0xF0E9E5
        case .leinen: return 0xF5F1E7
        case .moos: return 0xE8EEE2
        case .daemmerung: return 0xE7E9F3
        case .rosenholz: return 0xF4E7E8
        case .schilf: return 0xE6EFEB
        case .perle: return 0xF0EFF3
        }
    }
    var softDark: UInt32 {
        switch self {
        case .gold: return 0x2A2519
        case .salbei: return 0x1C2A28
        case .lavendel: return 0x221F33
        case .rose: return 0x2E1E22
        case .himmel: return 0x1A2433
        case .glut: return 0x2E1E16
        case .purpur: return 0x241A33
        case .tuerkis: return 0x162827
        case .oliv: return 0x22261A
        case .bordeaux: return 0x2C1820
        case .mitternacht: return 0x1A1F38
        case .koralle: return 0x30201B
        case .silber: return 0x24272C
        case .wueste: return 0x2B251B
        case .smaragd: return 0x16281F
        case .ozean: return 0x172430
        case .sonne: return 0x2C2814
        case .rubin: return 0x2E161C
        case .petrol: return 0x14272A
        case .kupfer: return 0x2E2118
        case .minze: return 0x182B26
        case .himbeere: return 0x2E1826
        case .schiefer: return 0x20242E
        case .weinrot: return 0x2A161A
        case .graphit: return 0x232427
        case .nebel: return 0x22262B
        case .stein: return 0x282623
        case .asche: return 0x222224
        case .sand: return 0x2A251D
        case .taupe: return 0x2A2320
        case .leinen: return 0x2A2821
        case .moos: return 0x21271D
        case .daemmerung: return 0x20233A
        case .rosenholz: return 0x2C2023
        case .schilf: return 0x1F2A26
        case .perle: return 0x26242C
        }
    }

    private var englishTitle: String? {
        switch self {
        case .salbei: return "Sage"
        case .lavendel: return "Lavender"
        case .himmel: return "Sky"
        case .glut: return "Ember"
        case .purpur: return "Purple"
        case .tuerkis: return "Turquoise"
        case .oliv: return "Mount of Olives"
        case .mitternacht: return "Midnight"
        case .koralle: return "Coral"
        case .silber: return "Silver"
        case .wueste: return "Desert"
        case .smaragd: return "Emerald"
        case .ozean: return "Ocean"
        case .sonne: return "Sun"
        case .rubin: return "Ruby"
        case .kupfer: return "Copper"
        case .minze: return "Mint"
        case .himbeere: return "Raspberry"
        case .schiefer: return "Slate"
        case .weinrot: return "Wine"
        case .graphit: return "Graphite"
        case .nebel: return "Mist"
        case .stein: return "Stone"
        case .asche: return "Ash"
        default: return nil
        }
    }

    var title: String {
        if (UserDefaults.standard.string(forKey: "lang") ?? "de") != "de", let e = englishTitle { return e }
        switch self {
        case .gold: return "Gold"
        case .salbei: return "Salbei"
        case .lavendel: return "Lavendel"
        case .rose: return "Rosé"
        case .himmel: return "Himmel"
        case .glut: return "Glut"
        case .purpur: return "Purpur"
        case .tuerkis: return "Türkis"
        case .oliv: return "Ölberg"
        case .bordeaux: return "Bordeaux"
        case .mitternacht: return "Mitternacht"
        case .koralle: return "Koralle"
        case .silber: return "Silber"
        case .wueste: return "Wüste"
        case .smaragd: return "Smaragd"
        case .ozean: return "Ozean"
        case .sonne: return "Sonne"
        case .rubin: return "Rubin"
        case .petrol: return "Petrol"
        case .kupfer: return "Kupfer"
        case .minze: return "Minze"
        case .himbeere: return "Himbeere"
        case .schiefer: return "Schiefer"
        case .weinrot: return "Weinrot"
        case .graphit: return "Graphit"
        case .nebel: return "Nebel"
        case .stein: return "Stein"
        case .asche: return "Asche"
        case .sand: return "Sand"
        case .taupe: return "Taupe"
        case .leinen: return "Leinen"
        case .moos: return "Moos"
        case .daemmerung: return "Dämmerung"
        case .rosenholz: return "Rosenholz"
        case .schilf: return "Schilf"
        case .perle: return "Perle"
        }
    }
}
