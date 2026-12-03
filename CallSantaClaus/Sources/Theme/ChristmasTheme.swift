import SwiftUI

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }

    static let christmasRed = Color(hex: 0xD32F2F)
    static let christmasDarkRed = Color(hex: 0x8E0000)
    static let christmasGreen = Color(hex: 0x1B5E20)
    static let christmasDarkGreen = Color(hex: 0x0F3815)
    static let christmasGold = Color(hex: 0xFFD54F)
    static let christmasWarmGold = Color(hex: 0xFFA000)
    static let christmasCream = Color(hex: 0xFFF8E7)
    static let christmasDarkBg = Color(hex: 0x0B1410)
    static let christmasSurface = Color(hex: 0x14241C)
    static let christmasCardBg = Color(hex: 0x1A3326)
    static let christmasTextPrimary = Color(hex: 0xFFFFFF)
    static let christmasTextSecondary = Color(hex: 0xE0E0E0)
    static let callAcceptGreen = Color(hex: 0x2E7D32)
    static let callDeclineRed = Color(hex: 0xC62828)
}
