import CoreLocation
import Foundation
import VRockNavigationCore

@MainActor
final class DemoTapLocationSimulator {
    private let onLocation: (NavigationLocation) -> Void
    private let onStop: () -> Void
    private var previous: (location: CLLocation, at: ContinuousClock.Instant)?
    private var stopTask: Task<Void, Never>?

    init(onLocation: @escaping (NavigationLocation) -> Void, onStop: @escaping () -> Void) {
        self.onLocation = onLocation
        self.onStop = onStop
    }

    func tap(_ coordinate: NavigationCoordinate) {
        let now = ContinuousClock.now
        let location = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        let speed = previous.map { previous in
            let elapsed = previous.at.duration(to: now).components
            let seconds = Double(elapsed.seconds) + Double(elapsed.attoseconds) / 1e18
            return min(location.distance(from: previous.location) / max(seconds, 0.25), 110 / 3.6)
        } ?? 0
        previous = (location, now)
        stopTask?.cancel()
        onLocation(NavigationLocation(coordinate: coordinate, horizontalAccuracyMeters: 0, speedMetersPerSecond: speed))
        stopTask = Task { [weak self] in
            do { try await Task.sleep(for: .seconds(2)) } catch { return }
            self?.onStop()
        }
    }

    func reset() {
        stopTask?.cancel()
        stopTask = nil
        previous = nil
    }
}
