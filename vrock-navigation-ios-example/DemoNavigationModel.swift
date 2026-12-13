import Foundation
import Observation
import VRockNavigationCore
import VRockNavigationGoogleMaps
import VRockNavigationLicense
import VRockNavigationMapLibre
import VRockNavigationRoutingGoogle
import VRockNavigationRoutingOSRM
import VRockNavigationSpeedLimitsOSM
import VRockNavigationVoice

@MainActor
@Observable
final class DemoNavigationModel {
    let session: NavigationSession
    let voiceGuidance: NavigationVoiceGuidance
    var endpoint = "https://routing.openstreetmap.de/routed-car/"
    var customQuery = ""
    private(set) var routeProvider: DemoRoutingProvider = .osrm
    private(set) var appearance = DemoAppearanceSettings.load()
    private var routePlan: DemoRoutePlan?
    var route: NavigationRoute? { routePlan?.route }
    private(set) var isLoading = false
    private(set) var isAuthorizingTrip = false
    private(set) var error: String?
    private(set) var selectedPoints: [NavigationCoordinate] = []
    private(set) var requestRevision = UUID()
    private var isTapMode = false

    private let locations: DemoLocationSource
    private let initialLocationSource = DemoInitialLocationSource()
    private var initialMapCenter: NavigationCoordinate?
    @ObservationIgnored private var requestedInitialLocation = false
    private let googleAPIKey: String?
    private static let initialMapZoom = 11.0

    var mapFactory: any NavigationMapFactory {
        switch routeProvider {
        case .osrm: mapLibreFactory
        case .google: googleMapFactory
        }
    }

    private var mapLibreFactory: MapLibreTripMapFactory {
        MapLibreTripMapFactory(
            fallbackStyleURL: URL(string: "https://tiles.openfreemap.org/styles/liberty")!,
            theme: appearance.theme,
            colors: appearance.colors,
            initialCameraMode: appearance.cameraMode,
            tripOptions: appearance.tripMapOptions,
            initialZoom: Self.initialMapZoom,
            initialPreviewCenter: { [weak self] in self?.initialMapCenter },
            previewPoints: { [weak self] in self?.plannerPoints ?? [] },
            onMapTap: { [weak self] coordinate in self?.handleMapTap(coordinate) }
        )
    }

    private var googleMapFactory: GoogleTripMapFactory {
        GoogleTripMapFactory(
            theme: appearance.theme,
            colors: appearance.colors,
            initialCenter: selectedPoints.first,
            initialZoom: Float(Self.initialMapZoom),
            initialCameraMode: appearance.cameraMode,
            tripOptions: appearance.tripMapOptions,
            initialPreviewCenter: { [weak self] in self?.initialMapCenter },
            previewPoints: { [weak self] in self?.plannerPoints ?? [] },
            onMapTap: { [weak self] coordinate in self?.handleMapTap(coordinate) }
        )
    }

    private var plannerPoints: [NavigationCoordinate] {
        isDriving ? [] : selectedPoints
    }

    var isDriving: Bool {
        if case .navigating = session.state { return true }
        return false
    }

    var acceptsMapTaps: Bool { isTapMode && isDriving }

    init(
        googleAPIKey: String? = Bundle.main.object(forInfoDictionaryKey: "GOOGLE_API_KEY") as? String,
        activationKey: String? = Bundle.main.object(forInfoDictionaryKey: "VROCK_ACTIVATION_KEY") as? String
    ) {
        NavigationLicense.configure(activationKey: activationKey)
        let key = googleAPIKey?.trimmingCharacters(in: .whitespacesAndNewlines)
        self.googleAPIKey = key?.isEmpty == false ? key : nil
        let locations = DemoLocationSource()
        self.locations = locations
        let session = NavigationSession(locationSource: locations)
        self.session = session
        voiceGuidance = NavigationVoiceGuidance(session: session)
        locations.onError = { [weak self] error in self?.error = error.message }
        locations.onSimulatedStop = { [weak session] in session?.updateSpeed(metersPerSecond: 0) }
    }

    func applyAppearance(_ settings: DemoAppearanceSettings) {
        guard appearance != settings else { return }
        appearance = settings
        settings.save()
    }

    func requestInitialLocation() {
        guard !requestedInitialLocation, !isDriving, selectedPoints.isEmpty else { return }
        requestedInitialLocation = true
        initialLocationSource.request { [weak self] center in
            self?.initialMapCenter = center
        }
    }

    func selectRouteProvider(_ provider: DemoRoutingProvider) {
        guard !isDriving, routeProvider != provider else { return }

        if provider == .google {
            guard let googleAPIKey else {
                error = String(localized: "demo.error.google_missing_key")
                return
            }
            do {
                try GoogleMapsSDK.configure(apiKey: googleAPIKey)
            } catch {
                self.error = String(localized: "demo.error.google_map_setup")
                return
            }
        }

        routeProvider = provider
        rebuildRoute()
    }

    func undoPoint() {
        guard !isDriving, !selectedPoints.isEmpty else { return }
        selectedPoints.removeLast()
        rebuildRoute()
    }

    func clearPoints() {
        guard !isDriving, !selectedPoints.isEmpty else { return }
        selectedPoints.removeAll()
        rebuildRoute()
    }

    func rebuildRoute() {
        guard !isDriving else { return }
        requestRevision = UUID()
        routePlan = nil
        error = nil
        isLoading = selectedPoints.count >= 2
        session.clearPreview()
    }

    func buildRoute(revision: UUID) async {
        guard revision == requestRevision, isLoading, !isDriving,
              let origin = selectedPoints.first, let destination = selectedPoints.last
        else { return }
        let request = RouteRequest(origin: origin, destination: destination, waypoints: Array(selectedPoints.dropFirst().dropLast()))
        defer {
            if revision == requestRevision, !Task.isCancelled {
                isLoading = false
            }
        }
        do {
            try Task.checkCancellation()
            guard let provider = try makeRoutingProvider() else { return }
            let result = try await provider.calculateRoute(request)
            try Task.checkCancellation()
            guard revision == requestRevision else { return }
            routePlan = DemoRoutePlan(request: request, route: result, provider: provider)
            session.preview(route: result)
        } catch {
            guard revision == requestRevision, !Task.isCancelled else { return }
            self.error = if let licenseError = error as? NavigationLicenseError {
                licenseError.localizedDescription
            } else if let routingError = error as? OSRMRoutingError, case .invalidEndpoint = routingError {
                String(localized: "demo.error.invalid_endpoint")
            } else if routeProvider == .google {
                String(localized: "demo.error.google_route_failed")
            } else {
                String(localized: "demo.error.route_failed")
            }
        }
    }

    private func makeRoutingProvider() throws -> (any RoutingProvider)? {
        let configuration = URLSessionConfiguration.ephemeral
        if routeProvider == .google {
            guard let googleAPIKey else {
                error = String(localized: "demo.error.google_missing_key")
                return nil
            }
            return GoogleRoutingProvider(
                apiKey: googleAPIKey,
                configuration: configuration,
                defaultOptions: .init(languageCode: Bundle.main.preferredLocalizations.first)
            )
        }

        guard let url = URL(string: endpoint.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            throw OSRMRoutingError.invalidEndpoint
        }

        configuration.httpAdditionalHeaders = ["User-Agent": "VRockNavigationiOSDemo/1.0"]
        let query = customQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let components = URLComponents(string: "?" + query.replacingOccurrences(of: "+", with: "%20")),
              components.fragment == nil else {
            error = String(localized: "demo.error.invalid_custom_query")
            return nil
        }
        var parameters: [String: String] = [:]
        for item in components.queryItems ?? [] where !item.name.isEmpty {
            parameters[item.name] = item.value ?? ""
        }
        return OSRMRoutingProvider(
            endpoint: url,
            configuration: configuration,
            defaultOptions: OSRMRouteOptions(customQuery: parameters)
        )
    }

    func startTapToDrive() async {
        await startTrip(usesGPS: false)
    }

    func startGPS() async {
        await startTrip(usesGPS: true)
    }

    private func startTrip(usesGPS: Bool) async {
        guard let routePlan, !isDriving, !isLoading, !isAuthorizingTrip else { return }
        let revision = requestRevision
        isAuthorizingTrip = true
        error = nil
        defer { isAuthorizingTrip = false }
        do {
            try await NavigationLicense.authorize()
            try Task.checkCancellation()
        } catch {
            if revision == requestRevision, !Task.isCancelled { self.error = error.localizedDescription }
            return
        }
        guard revision == requestRevision, !isDriving else { return }
        initialLocationSource.cancel()
        isTapMode = !usesGPS
        locations.usesGPS = usesGPS
        let speedLimitProvider: OSMSpeedLimitProvider?
        if appearance.showsSpeedLimits {
            let configuration = URLSessionConfiguration.ephemeral
            configuration.timeoutIntervalForResource = 12
            speedLimitProvider = OSMSpeedLimitProvider(
                endpoint: URL(string: "https://overpass-api.de/api/interpreter")!, configuration: configuration
            )
        } else {
            speedLimitProvider = nil
        }
        session.start(
            route: routePlan.route, request: routePlan.request, routingProvider: routePlan.provider,
            speedLimitProvider: speedLimitProvider
        )
    }

    private func handleMapTap(_ coordinate: NavigationCoordinate) {
        if acceptsMapTaps {
            locations.send(coordinate)
        } else if !isDriving, selectedPoints.last != coordinate {
            initialLocationSource.cancel()
            selectedPoints.append(coordinate)
            rebuildRoute()
        }
    }
}
