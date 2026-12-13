import Foundation
import VRockNavigationCore

enum DemoPalettePreset: String, CaseIterable, Identifiable, Codable {
    case matchMap
    case standard
    case gameRadar

    var id: Self { self }

    var label: String {
        switch self {
        case .matchMap: String(localized: "demo.settings.palette.match_map")
        case .standard: DemoMapStyle.standard.label
        case .gameRadar: DemoMapStyle.gameRadar.label
        }
    }

    func colors(for style: DemoMapStyle) -> NavigationColors {
        switch self {
        case .matchMap: style == .gameRadar ? .gameRadar() : .init()
        case .standard: .init()
        case .gameRadar: .gameRadar()
        }
    }
}
