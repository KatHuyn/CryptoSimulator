import SwiftUI

extension Color {
    // Backgrounds - Fintech Dark Mode
    static let themeBackground = Color(hex: "121212") // Dark gray instead of pure black
    static let themeSecondaryBackground = Color(hex: "1A1A2E") // Dark blue-black
    static let themeTertiaryBackground = Color(hex: "16213E") // Dark navy blue
    
    // Brand
    static let themeAccent = Color(hex: "F0B90B") // Bitcoin Gold
    
    // Status - Neon colors for high visibility
    static let themeGreen = Color(hex: "0ECB81") // Binance Green
    static let themeRed = Color(hex: "F6465D") // Binance Red
    static let themeNeonGreen = Color(hex: "00FF88") // Neon Green for up status
    static let themeNeonRed = Color(hex: "FF6B6B") // Pink-red for down status
    
    // Fear & Greed colors
    static let themeFear = Color(hex: "EA3943") // Red-orange - Fear
    static let themeGreed = Color(hex: "16C784") // Green - Greed
    static let themeNeutral = Color(hex: "808A9D") // Gray - Neutral
    
    // Text
    static let themeForeground = Color.white
    static let themeSecondaryText = Color(hex: "848E9C") // Lighter gray
    
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
