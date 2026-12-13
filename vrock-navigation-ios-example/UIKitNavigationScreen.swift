import SwiftUI
import VRockNavigationCore
import VRockNavigationUIKit

struct UIKitNavigationScreen: UIViewControllerRepresentable {
    let session: NavigationSession
    let mapFactory: any NavigationMapFactory
    let voiceSettings: NavigationVoiceSettings
    let measurementSystem: NavigationMeasurementSystem

    func makeUIViewController(context: Context) -> NavigationViewController {
        NavigationViewController(
            session: session, mapFactory: mapFactory, voiceSettings: voiceSettings, measurementSystem: measurementSystem
        )
    }

    func updateUIViewController(_ controller: NavigationViewController, context: Context) {}
}
