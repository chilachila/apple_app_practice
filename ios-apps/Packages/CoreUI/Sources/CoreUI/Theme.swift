import SwiftUI

// MARK: - AppTheme

public enum AppTheme {
    public static let primaryColor = Color(hex : "#4ECDC4")
    public static let backgroundColor = Color(hex : "#2D3436")
    public static let textColor = Color.white
    public static let secondaryTextColor = Color(hex : "#B2BEC3")
    public static let errorColor = Color(hex : "#FF6B6B")

    public static let cornerRadius : CGFloat = 12
    public static let padding : CGFloat = 16
}

extension Color {
    init(hex : String) {
        let hex = hex.trimmingCharacters(in : CharacterSet(charactersIn : "#"))
        let scanner = Scanner(string : hex)
        var rgbValue : UInt64 = 0
        scanner.scanHexInt64(&rgbValue)
        let r = Double((rgbValue & 0xFF0000) >> 16) / 255.0
        let g = Double((rgbValue & 0x00FF00) >> 8) / 255.0
        let b = Double(rgbValue & 0x0000FF) / 255.0
        self.init(red : r , green : g , blue : b)
    }
}
