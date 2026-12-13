import Foundation

enum DemoRoutingProvider: CaseIterable, Identifiable {
    case osrm
    case google

    var id: Self { self }

    var label: String {
        switch self {
        case .osrm: String(localized: "demo.provider.osrm")
        case .google: String(localized: "demo.provider.google")
        }
    }
}
