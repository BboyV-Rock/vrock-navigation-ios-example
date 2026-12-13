import SwiftUI
import UIKit

enum DemoARGBColor {
    nonisolated static func color(_ argb: UInt32) -> Color {
        Color(
            .sRGB,
            red: Double((argb >> 16) & 255) / 255,
            green: Double((argb >> 8) & 255) / 255,
            blue: Double(argb & 255) / 255,
            opacity: Double((argb >> 24) & 255) / 255
        )
    }

    static func value(of color: Color, colorScheme: ColorScheme) -> UInt32? {
        let traits = UITraitCollection(userInterfaceStyle: colorScheme == .dark ? .dark : .light)
        let rgb = UIColor(color).resolvedColor(with: traits)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        guard rgb.getRed(&red, green: &green, blue: &blue, alpha: nil) else { return nil }

        func byte(_ component: CGFloat) -> UInt32 {
            UInt32((min(max(component, 0), 1) * 255).rounded())
        }

        return 0xFF000000 | (byte(red) << 16) | (byte(green) << 8) | byte(blue)
    }
}
