import CoreLocation
import Foundation
import VRockNavigationCore

@MainActor
final class DemoInitialLocationSource: NSObject, @preconcurrency CLLocationManagerDelegate {
    private static let maximumLocationAge: TimeInterval = 60

    private enum Phase {
        case idle
        case requestingAuthorization
        case requestingLocation
    }

    private var phase = Phase.idle
    private var manager: CLLocationManager?
    private var onLocation: ((NavigationCoordinate) -> Void)?

    func request(onLocation: @escaping (NavigationCoordinate) -> Void) {
        guard manager == nil else { return }
        let manager = CLLocationManager()
        self.manager = manager
        self.onLocation = onLocation
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        manager.delegate = self
        updateAuthorization(for: manager)
    }

    func cancel() {
        manager?.delegate = nil
        if phase == .requestingLocation { manager?.stopUpdatingLocation() }
        manager = nil
        phase = .idle
        onLocation = nil
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        guard manager === self.manager else { return }
        updateAuthorization(for: manager)
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard manager === self.manager, phase == .requestingLocation else { return }
        for location in locations.reversed() {
            if deliver(location) { return }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
        guard manager === self.manager, (error as? CLError)?.code != .locationUnknown else { return }
        cancel()
    }

    private func updateAuthorization(for manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .notDetermined:
            guard phase == .idle else { return }
            phase = .requestingAuthorization
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            guard phase != .requestingLocation else { return }
            if let cached = manager.location, deliver(cached) { return }
            phase = .requestingLocation
            manager.startUpdatingLocation()
        case .denied, .restricted:
            cancel()
        @unknown default:
            cancel()
        }
    }

    private func deliver(_ location: CLLocation) -> Bool {
        guard location.horizontalAccuracy >= 0,
              abs(location.timestamp.timeIntervalSinceNow) <= Self.maximumLocationAge,
              let coordinate = NavigationCoordinate(
                  latitude: location.coordinate.latitude, longitude: location.coordinate.longitude
              )
        else { return false }

        let callback = onLocation
        cancel()
        callback?(coordinate)
        return true
    }
}
