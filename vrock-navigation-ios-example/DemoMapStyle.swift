import Foundation
import VRockNavigationCore

enum DemoMapStyle: String, CaseIterable, Identifiable, Codable {
    case standard
    case gameRadar

    var id: Self { self }

    var label: String {
        switch self {
        case .standard: String(localized: "demo.settings.style.standard")
        case .gameRadar: String(localized: "demo.settings.style.game_radar")
        }
    }

    var preset: MapStylePreset {
        switch self {
        case .standard: .standard
        case .gameRadar: .gameRadar
        }
    }
}
