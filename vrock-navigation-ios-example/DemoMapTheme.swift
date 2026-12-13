import Foundation
import VRockNavigationCore

enum DemoMapTheme: String, CaseIterable, Identifiable, Codable {
    case light
    case dark
    case automatic

    var id: Self { self }

    var label: String {
        switch self {
        case .light: String(localized: "demo.settings.theme.light")
        case .dark: String(localized: "demo.settings.theme.dark")
        case .automatic: String(localized: "demo.settings.theme.automatic")
        }
    }

    var mode: MapThemeMode {
        switch self {
        case .light: .light
        case .dark: .dark
        case .automatic: .auto
        }
    }
}
