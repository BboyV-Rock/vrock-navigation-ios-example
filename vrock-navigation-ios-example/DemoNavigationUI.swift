import Foundation

enum DemoNavigationUI: CaseIterable, Identifiable {
    case swiftUI
    case uiKit

    var id: Self { self }

    var label: String {
        switch self {
        case .swiftUI: String(localized: "demo.ui.swiftui")
        case .uiKit: String(localized: "demo.ui.uikit")
        }
    }
}
