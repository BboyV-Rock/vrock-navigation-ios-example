import Foundation

enum DemoNavigationColor: String, Codable {
    case route
    case position
    case positionOutline
    case turnArrow
    case turnArrowOutline
    case maneuverBackground
    case maneuverText
    case tripPanelBackground
    case tripPanelText
    case mapButtonBackground
    case mapButtonContent
    case screenBackground

    var label: String {
        switch self {
        case .route: String(localized: "demo.settings.color.route")
        case .position: String(localized: "demo.settings.color.position")
        case .positionOutline: String(localized: "demo.settings.color.position_outline")
        case .turnArrow: String(localized: "demo.settings.color.turn_arrow")
        case .turnArrowOutline: String(localized: "demo.settings.color.turn_arrow_outline")
        case .maneuverBackground: String(localized: "demo.settings.color.maneuver_background")
        case .maneuverText: String(localized: "demo.settings.color.maneuver_text")
        case .tripPanelBackground: String(localized: "demo.settings.color.trip_panel_background")
        case .tripPanelText: String(localized: "demo.settings.color.trip_panel_text")
        case .mapButtonBackground: String(localized: "demo.settings.color.map_button_background")
        case .mapButtonContent: String(localized: "demo.settings.color.map_button_content")
        case .screenBackground: String(localized: "demo.settings.color.screen_background")
        }
    }
}
