import CoreLocation
import Foundation
import VRockNavigationCore

@MainActor
final class DemoLocationSource: NSObject, NavigationLocationSampleSource, @preconcurrency CLLocationManagerDelegate {
    var usesGPS = false
    var onError: ((DemoLocationError) -> Void)?
    var onSimulatedStop: (() -> Void)?

    private var continuation: AsyncStream<NavigationLocation>.Continuation?
    private var activeID: UUID?
    private var manager: CLLocationManager?
    private lazy var simulator = DemoTapLocationSimulator(
        onLocation: { [weak self] location in self?.continuation?.yield(location) },
        onStop: { [weak self] in self?.onSimulatedStop?() }
    )

    func locationSamples() -> AsyncStream<NavigationLocation> {
        finish()
        let id = UUID()
        let (stream, continuation) = AsyncStream.makeStream(of: NavigationLocation.self)
        activeID = id
        self.continuation = continuation
        continuation.onTermination = { @Sendable [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, self.activeID == id else { return }
                self.finish()
            }
        }

        if usesGPS {
            let manager = CLLocationManager()
            self.manager = manager
            manager.desiredAccuracy = kCLLocationAccuracyBest
            manager.activityType = .automotiveNavigation
            manager.delegate = self
            updateAuthorization(for: manager)
        }
        return stream
    }

    func send(_ coordinate: NavigationCoordinate) {
        guard !usesGPS, continuation != nil else { return }
        simulator.tap(coordinate)
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        guard manager === self.manager else { return }
        updateAuthorization(for: manager)
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard manager === self.manager,
              let location = locations.last, location.horizontalAccuracy >= 0,
              location.timestamp.timeIntervalSinceNow > -15,
              let coordinate = NavigationCoordinate(
                latitude: location.coordinate.latitude,
                longitude: location.coordinate.longitude
              )
        else { return }
        continuation?.yield(NavigationLocation(
            coordinate: coordinate,
            timestamp: location.timestamp,
            horizontalAccuracyMeters: location.horizontalAccuracy,
            speedMetersPerSecond: location.speed
        ))
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
        guard manager === self.manager else { return }
        let locationError = error as? CLError
        guard locationError?.code != .locationUnknown else { return }
        fail(locationError?.code == .denied ? .permissionDenied : .unavailable)
    }

    private func updateAuthorization(for manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            manager.startUpdatingLocation()
        case .denied, .restricted:
            fail(.permissionDenied)
        @unknown default:
            fail(.unavailable)
        }
    }

    private func fail(_ error: DemoLocationError) {
        finish()
        onError?(error)
    }

    private func finish() {
        simulator.reset()
        activeID = nil
        manager?.stopUpdatingLocation()
        manager?.delegate = nil
        manager = nil
        continuation?.finish()
        continuation = nil
    }
}
