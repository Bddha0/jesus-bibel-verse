import SwiftUI

extension Color {
    init(hex: UInt32) { self.init(red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255) }
}
/// Farben für die Uhr (immer dunkel) – gleiche Namen wie in der iPhone-App
enum Theme {
    static let gold = Color(hex: 0xE6BE85)
    static let lav = Color(hex: 0xC9BBEE)
    static let sage = Color(hex: 0xA7C4B5)
    static let rose = Color(hex: 0xE3A6A6)
}
