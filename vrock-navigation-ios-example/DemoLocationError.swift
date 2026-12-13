import Foundation

enum DemoLocationError {
    case permissionDenied
    case unavailable

    var message: String {
        switch self {
        case .permissionDenied: String(localized: "demo.gps.permission_denied")
        case .unavailable: String(localized: "demo.gps.unavailable")
        }
    }
}
