import Foundation
import VRockNavigationCore

struct DemoAppearanceSettings: Codable, Hashable {
    private static let storageKey = "demo.appearance"

    var mapStyle: DemoMapStyle = .standard
    var mapTheme: DemoMapTheme = .light
    var nightStart = MapThemeSchedule().darkStartsAtMinute
    var nightEnd = MapThemeSchedule().darkEndsAtMinute
    var startsIn3D = true
    var showsDestinationMarker = true
    var allowsCameraGestures = true
    var enablesAdaptiveZoom = true
    var measurementSystem: NavigationMeasurementSystem = .metric
    var showsSpeedLimits = false
    var palette: DemoPalettePreset = .matchMap
    var customColors: [DemoNavigationColor: UInt32] = [:]

    init() {}

    init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        mapStyle = try values.decode(DemoMapStyle.self, forKey: .mapStyle)
        mapTheme = try values.decode(DemoMapTheme.self, forKey: .mapTheme)
        nightStart = try values.decode(Int.self, forKey: .nightStart)
        nightEnd = try values.decode(Int.self, forKey: .nightEnd)
        startsIn3D = try values.decode(Bool.self, forKey: .startsIn3D)
        palette = try values.decode(DemoPalettePreset.self, forKey: .palette)
        customColors = try values.decode([DemoNavigationColor: UInt32].self, forKey: .customColors)
        showsDestinationMarker = try values.decodeIfPresent(Bool.self, forKey: .showsDestinationMarker) ?? true
        allowsCameraGestures = try values.decodeIfPresent(Bool.self, forKey: .allowsCameraGestures) ?? true
        enablesAdaptiveZoom = try values.decodeIfPresent(Bool.self, forKey: .enablesAdaptiveZoom) ?? true
        measurementSystem = try values.decodeIfPresent(NavigationMeasurementSystem.self, forKey: .measurementSystem) ?? .metric
        showsSpeedLimits = try values.decodeIfPresent(Bool.self, forKey: .showsSpeedLimits) ?? false
    }

    var tripMapOptions: NavigationTripMapOptions {
        NavigationTripMapOptions(
            showsDestinationMarker: showsDestinationMarker,
            allowsCameraGestures: allowsCameraGestures,
            enablesAdaptiveZoom: enablesAdaptiveZoom
        )
    }

    var theme: MapThemeConfig {
        MapThemeConfig(
            mode: mapTheme.mode,
            schedule: MapThemeSchedule(darkStartsAtMinute: nightStart, darkEndsAtMinute: nightEnd) ?? .init(),
            preset: mapStyle.preset
        )
    }

    var cameraMode: NavigationCameraMode {
        startsIn3D ? .threeDimensional : .twoDimensional
    }

    var colors: NavigationColors {
        var colors = palette.colors(for: mapStyle)
        colors.route = customColors[.route] ?? colors.route
        colors.position = customColors[.position] ?? colors.position
        colors.positionOutline = customColors[.positionOutline] ?? colors.positionOutline
        colors.turnArrow = customColors[.turnArrow] ?? colors.turnArrow
        colors.turnArrowOutline = customColors[.turnArrowOutline] ?? colors.turnArrowOutline
        colors.maneuverBackground = customColors[.maneuverBackground] ?? colors.maneuverBackground
        colors.maneuverText = customColors[.maneuverText] ?? colors.maneuverText
        colors.tripPanelBackground = customColors[.tripPanelBackground] ?? colors.tripPanelBackground
        colors.tripPanelText = customColors[.tripPanelText] ?? colors.tripPanelText
        colors.mapButtonBackground = customColors[.mapButtonBackground] ?? colors.mapButtonBackground
        colors.mapButtonContent = customColors[.mapButtonContent] ?? colors.mapButtonContent
        colors.screenBackground = customColors[.screenBackground]
        return colors
    }

    static func load(from defaults: UserDefaults = .standard) -> Self {
        guard let data = defaults.data(forKey: storageKey),
              let settings = try? JSONDecoder().decode(Self.self, from: data)
        else { return Self() }
        return settings
    }

    func save(to defaults: UserDefaults = .standard) {
        guard let data = try? JSONEncoder().encode(self) else { return }
        defaults.set(data, forKey: Self.storageKey)
    }
}
