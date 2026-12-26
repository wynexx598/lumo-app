import SwiftUI

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        let r = Double((hex >> 16) & 0xFF) / 255
        let g = Double((hex >> 8) & 0xFF) / 255
        let b = Double(hex & 0xFF) / 255
        self.init(.sRGB, red: r, green: g, blue: b, opacity: opacity)
    }

    static let ink = Color(hex: 0x2F2A3A)
    static let inkSoft = Color(hex: 0x857D90)
    static let brand = Color(hex: 0xFF8A3D)
    static let brandDark = Color(hex: 0xE06A1E)
    static let paper = Color(hex: 0xFFF8EE)
}

extension LinearGradient {
    static let appBackground = LinearGradient(
        colors: [Color(hex: 0xFFF8EE), Color(hex: 0xFFE9D2)],
        startPoint: .top,
        endPoint: .bottom
    )
}
