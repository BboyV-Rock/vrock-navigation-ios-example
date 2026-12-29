# VRock Navigation iOS Example

[VRock Navigation](https://vrocknavigation.com/?utm_source=github&utm_medium=referral&utm_campaign=ios_example) · [Interactive demo](https://vrocknavigation.com/?utm_source=github&utm_medium=referral&utm_campaign=ios_example#demo) · [iOS integration guide](https://vrocknavigation.com/ios-navigation-sdk/?utm_source=github&utm_medium=referral&utm_campaign=ios_example) · [Plans and pricing](https://vrocknavigation.com/?utm_source=github&utm_medium=referral&utm_campaign=ios_example#pricing)

Plan a route by tapping the map, then follow it with live GPS or **Tap to drive**. The app runs the same trip in **SwiftUI** and **UIKit** with **OSRM + MapLibre** or **Google Routes + Google Maps**. It shows how to embed the SDK's navigation screens and how to use the same session in your own UI.

[Quick start](#quick-start) · [Try the demo](#try-the-demo) · [Use the SDK in your app](#use-the-sdk-in-your-app) · [Build and test Release](#build-and-test-release)

## Quick start

Use **Xcode 27.2 or newer**. The example targets **iOS 27.2**. The SDK's minimum deployment target is **iOS 17**.

Xcode downloads VRock Navigation SDK **0.1.3** from its public binary Swift package. Package downloads are anonymous. [VRock Navigation SDK](https://github.com/BboyV-Rock/vrock-navigation-sdk-ios-distribution)

```sh
git clone https://github.com/BboyV-Rock/vrock-navigation-ios-example.git
cd vrock-navigation-ios-example
open vrock-navigation-ios-example.xcodeproj
```

Select the **vrock-navigation-ios-example** scheme and use the **Debug** configuration. You can also compile for iPhone from Terminal.

```sh
xcodebuild -project vrock-navigation-ios-example.xcodeproj \
  -scheme vrock-navigation-ios-example \
  -configuration Debug \
  -destination 'generic/platform=iOS' \
  CODE_SIGNING_ALLOWED=NO build
```

The default **OSRM + MapLibre** mode uses a public OSRM endpoint for evaluation. In **Debug**, you can calculate a route and use **Tap to drive** without a Google key, a VRock activation key or GPS permission. Route requests and online map tiles need internet access.

## Try the demo

### Choose a trip screen and plan a route

| Screen | Integration |
| --- | --- |
| **SwiftUI** | Embed `VRockNavigationSwiftUI.NavigationView` in a SwiftUI flow. |
| **UIKit** | Present or embed `NavigationViewController`. The demo hosts it inside SwiftUI through `UIViewControllerRepresentable`. |

Both screens use one `NavigationSession`. The demo expands the navigator to fill the screen when the trip starts. In portrait, the map meets the maneuver card and trip panel. In landscape, the maneuver card overlays the leading side of the map.

1. Choose **SwiftUI** or **UIKit**, then select **OSRM + MapLibre** or **Google Routes + Google Maps**.
2. With location access, the planner uses a recent location or waits for the first usable update and centers once at city scale. Panning or selecting a route point takes priority over automatic centering.
3. Tap the map to pick a start and a destination. Each additional tap becomes the new destination, and the points in between become waypoints in tap order. The preview rebuilds automatically. Use **Undo** to remove the last point or **Clear** to remove them all.
4. Choose **Tap to drive**, then tap forward along the route to simulate movement. For **GPS**, grant precise location access on an iPhone and start near the route.
5. Tap **End trip** to return to the planner.

### Follow the trip

| Feature | What to try |
| --- | --- |
| Maneuvers and voice | The maneuver card shows the upcoming instruction and its distance. Within 150 m of the turn, look for the arrow on the road and listen for the voice prompt. Use the speaker button to mute or unmute it. Arrival has its own announcement. |
| Position and remaining route | Watch the vehicle and route line update together as you move. The trip panel shows the estimated time left, remaining distance and current speed. |
| Camera | Switch between **2D** and **3D**. Pan, zoom or rotate to pause following, then tap **Recenter**. The follow camera smooths small movements between nearby locations. |
| Rerouting | In **Tap to drive**, tap three consecutive locations over 50 m from the active route. The replacement keeps the destination and unvisited waypoints. GPS uses the same logic with sufficiently accurate fixes. |
| Posted speed limits | Enable **Show speed limits** in Settings. A sign appears when a posted limit is available for the matched road. |

### Customize the map and trip

Open **Settings** with the gear button on the planner and tap **Save** to apply your changes. The demo retains the planned route and saves the settings across launches. Both UI modes and map providers share them.

| Setting | Options and defaults |
| --- | --- |
| Map style | **Standard** by default. **Game Radar** changes the base map and fades the route into the selected color just ahead of the vehicle. |
| Map theme | **Light** by default. Choose **Dark** or **Automatic** with configurable night hours in local time. |
| Initial camera | **3D** by default. Choose **2D** for a north-up view. |
| Trip controls | Adaptive zoom, destination pin, and panning with recentering start enabled. With panning turned off, the camera keeps following during the trip. |
| Measurement system | **Metric** uses meters, kilometers and km/h. **Imperial** uses feet, miles and mph. The setting also applies to the route summary and posted speed limits. |
| Palette | Use **Match map style** or select a palette independently. Change the route, vehicle, turn arrow, cards, map buttons and screen background. **Clear custom colors** restores the selected palette. |
| Speed limits | Off by default. The demo sends route-matched positions to the public OpenStreetMap Overpass service when enabled. |

In **Tap to drive**, speed comes from the distance and elapsed time between taps. Pause for two seconds to bring the speed back to zero and let adaptive zoom return to its base level. **Reset settings** restores the demo defaults.

### Use a custom OSRM endpoint

With **OSRM + MapLibre** selected, enter the server base URL in **OSRM server URL**. Enter optional URL-encoded `name=value` pairs separated by `&` in **Custom OSRM query (optional)**, with no leading `?`.

```text
fleet_profile=eco&priority=low
```

Submit the field to rebuild the route with the selected points. To restore the evaluation server, use `https://routing.openstreetmap.de/routed-car/` and clear the query. The planner uses the standard OSRM response format. See [Configure OSRM in code](#configure-osrm-in-code) for authentication and a custom response schema.

### Enable Google Routes and Google Maps

Copy the [local configuration template](Config/Secrets.xcconfig.example) if `Config/Secrets.xcconfig` does not exist.

```sh
cp -n Config/Secrets.xcconfig.example Config/Secrets.xcconfig
```

Enable **Routes API** and **Maps SDK for iOS** for the same key, set `GOOGLE_API_KEY` in the local file, and rebuild. The app reads that value from its built `Info.plist` for both routing and map initialization. Git ignores the local file. Select **Google Routes + Google Maps** to rebuild the preview with the chosen points.

### Troubleshoot the demo

| What you see | What to check |
| --- | --- |
| Xcode cannot resolve the package | Confirm internet access and use **File → Packages → Resolve Package Versions** in Xcode. |
| **GPS** and **Tap to drive** are disabled | Add at least two points and wait for the preview. If routing fails, check internet access and the selected endpoint or Google key. |
| GPS waits for a position | Enable Location Services and Precise Location for the app. Start close to the route or use **Tap to drive** to test without GPS. |
| Tap to drive is standing still | Tap forward along the route after the full-screen trip opens. |
| Google routing or the map fails | Confirm both APIs are enabled for `GOOGLE_API_KEY` and that the key restrictions match the app's bundle ID. |
| A posted limit is missing | Check that the setting is enabled and that Overpass has an explicit limit for the matched road. |
| Release reports a license error | Check the activation key and the installed build's bundle ID. The first activation needs connectivity to the VRock licensing server. |

## Use the SDK in your app

### Add the Swift package

In Xcode, use **File → Add Package Dependencies** with `https://github.com/BboyV-Rock/vrock-navigation-sdk-ios-distribution.git` and select version **0.1.3**. Select the products your app imports.

| Product | When to add it |
| --- | --- |
| `VRockNavigationCore` | Route and location models, `NavigationSession` and support for a custom UI. |
| `VRockNavigationSwiftUI` / `VRockNavigationUIKit` | The SDK's ready-made screen for your UI framework. |
| `VRockNavigationRoutingOSRM` + `VRockNavigationMapLibre` | Calculate OSRM routes and render the trip through MapLibre. |
| `VRockNavigationRoutingGoogle` + `VRockNavigationGoogleMaps` | Calculate Google routes and render the trip through Google Maps. |
| `VRockNavigationVoice` | Spoken instructions and the SDK screen's mute toggle. |
| `VRockNavigationSpeedLimitsOSM` | Posted limits from an Overpass endpoint. |
| `VRockNavigationLicense` | Configure release activation and authorize a trip explicitly. |

The SDK handles route matching, progress and rerouting. The host app supplies location samples, obtains GPS permission, manages the screen's presentation, and chooses when to plan, start or stop a trip. [Package reference in this demo](vrock-navigation-ios-example.xcodeproj/project.pbxproj)

### Calculate, preview and start a trip

Implement `NavigationLocationSampleSource` to return a fresh `AsyncStream<NavigationLocation>` per trip. For GPS, set `NSLocationWhenInUseUsageDescription` and pass the coordinate, timestamp, horizontal accuracy in meters and speed in meters per second from Core Location. For simulated driving, send locations from your map-tap handler. [DemoLocationSource.swift](vrock-navigation-ios-example/DemoLocationSource.swift)

Keep the session and voice controller for as long as the trip screen is visible. Build a `RouteRequest(origin:destination:waypoints:)` from the planner points. Call `preview` when the points change, then call `start` with that route and request when the driver selects a driving mode. Passing the original request and provider lets the session recalculate the route automatically.

```swift
import Foundation
import VRockNavigationCore
import VRockNavigationLicense
import VRockNavigationMapLibre
import VRockNavigationRoutingOSRM
import VRockNavigationVoice

@MainActor
final class Trip {
    let session: NavigationSession
    let voice: NavigationVoiceGuidance
    let map = MapLibreTripMapFactory(
        fallbackStyleURL: URL(string: "https://tiles.openfreemap.org/styles/liberty")!,
        initialCameraMode: .threeDimensional
    )

    private let routing: OSRMRoutingProvider

    init(locations: any NavigationLocationSampleSource, endpoint: URL) {
        let session = NavigationSession(locationSource: locations)
        self.session = session
        voice = NavigationVoiceGuidance(session: session)
        routing = OSRMRoutingProvider(endpoint: endpoint)
    }

    func preview(_ request: RouteRequest) async throws -> NavigationRoute {
        let route = try await routing.calculateRoute(request)
        session.preview(route: route)
        return route
    }

    func start(_ route: NavigationRoute, request: RouteRequest) async throws {
        try await NavigationLicense.authorize()
        session.start(route: route, request: request, routingProvider: routing)
    }
}
```

### Show the ready-made SwiftUI screen

Use the session from `Trip` in your SwiftUI layout or present the view with `fullScreenCover`. Pass the same session as the planner to keep the route and progress in sync. [ContentView.swift](vrock-navigation-ios-example/ContentView.swift)

```swift
import SwiftUI
import VRockNavigationSwiftUI

@MainActor
func tripView(_ trip: Trip) -> some View {
    VRockNavigationSwiftUI.NavigationView(
        session: trip.session,
        mapFactory: trip.map,
        voiceSettings: trip.voice.settings,
        measurementSystem: .metric
    )
}
```

### Show the ready-made UIKit screen

Present the controller full screen, push it onto a navigation stack, or embed it as a child. For a SwiftUI host, wrap the controller in `UIViewControllerRepresentable` as the demo does. [UIKitNavigationScreen.swift](vrock-navigation-ios-example/UIKitNavigationScreen.swift)

```swift
import UIKit
import VRockNavigationUIKit

@MainActor
func presentTrip(_ trip: Trip, from host: UIViewController) {
    let controller = NavigationViewController(
        session: trip.session,
        mapFactory: trip.map,
        voiceSettings: trip.voice.settings,
        measurementSystem: .imperial
    )
    controller.modalPresentationStyle = .fullScreen
    host.present(controller, animated: true)
}
```

### Build your own navigation UI

Observe the session's `state`, `route`, `reroutingStatus` and `licenseError`. Use `NavigationProgress` from `.navigating` for the vehicle position, remaining geometry, maneuver, distance, time, speed and posted limit. Render those values in your own map and controls. You can also implement `NavigationMapFactory` to insert your map into a ready-made screen.

```swift
import SwiftUI
import VRockNavigationCore

struct TripSummary: View {
    let session: NavigationSession

    var body: some View {
        VStack {
            if case let .navigating(progress?) = session.state {
                if let instruction = progress.nextManeuver?.instruction {
                    Text(instruction)
                }
                if let distance = NavigationMeasurementSystem.metric
                    .formatDistance(progress.remainingDistanceMeters) {
                    Text(distance)
                }
                Button(String(localized: "trip.end", defaultValue: "End trip")) {
                    session.stop()
                }
            }
        }
    }
}
```

The built-in screens also call `session.stop()` from **End trip**. Observe `.stopped` to dismiss the trip screen or return to your planner. Use `.arrived` to show the trip result. Observe `reroutingStatus` to show recalculation and errors. If recalculation fails, the session keeps the active route.

### Configure OSRM in code

Pass the base URL and a profile such as `driving`. The SDK appends the OSRM route path and encodes the query values. Set `defaultOptions` on the provider to reuse the same options for the preview and rerouting. The per-request overload accepts `options:` for a single calculation.

```swift
import Foundation
import VRockNavigationRoutingOSRM

func makeOSRMProvider(endpoint: URL) -> OSRMRoutingProvider {
    OSRMRoutingProvider(
        endpoint: endpoint,
        profile: "driving",
        defaultOptions: OSRMRouteOptions(
            extraQuery: [.exclude: "toll"],
            customQuery: ["fleet_profile": "eco"]
        )
    )
}
```

When query names overlap, typed options take precedence, followed by `extraQuery` and then `customQuery`. The SDK requests GeoJSON geometry.

To authenticate, pass a `headers` closure that returns the current request headers. If your server uses a different response schema, supply an `OSRMResponseDecoder` that maps the successful HTTP response to a `NavigationRoute` with ordered geometry, distance in meters and duration in seconds. Implement `RoutingProvider` when the service uses its own URL structure or HTTP method.

```swift
import Foundation
import VRockNavigationRoutingOSRM

func makePrivateOSRMProvider(
    endpoint: URL,
    headers: @escaping @Sendable () async throws -> [String: String],
    decode: @escaping OSRMResponseDecoder
) -> OSRMRoutingProvider {
    OSRMRoutingProvider(endpoint: endpoint, responseDecoder: decode, headers: headers)
}
```

### Configure Google in code

Register the key before creating the first Google map. Use the same key in the routing provider, then pass the factory to your SwiftUI or UIKit screen. Use options such as `avoidTolls`, `avoidHighways`, `avoidFerries` and `languageCode` to configure the driving route.

```swift
import VRockNavigationGoogleMaps
import VRockNavigationRoutingGoogle

@MainActor
func makeGoogleTrip(apiKey: String) throws -> (GoogleRoutingProvider, GoogleTripMapFactory) {
    try GoogleMapsSDK.configure(apiKey: apiKey)
    let routing = GoogleRoutingProvider(
        apiKey: apiKey,
        defaultOptions: GoogleRouteOptions(avoidTolls: true, languageCode: "en")
    )
    let map = GoogleTripMapFactory(initialCameraMode: .threeDimensional)
    return (routing, map)
}
```

### Configure styles, camera and the palette

Give either factory a `MapThemeConfig`, a `NavigationColors` palette and `NavigationTripMapOptions`. `MapLibreStyles` accepts remote or local JSON URLs. For `GoogleMapStyles`, pass local JSON file URLs. The automatic schedule uses the device's local time and supports a night period that crosses midnight.

```swift
import Foundation
import VRockNavigationCore
import VRockNavigationMapLibre

@MainActor
func makeRadarMap(lightStyle: URL?, darkStyle: URL?) -> MapLibreTripMapFactory {
    let schedule = MapThemeSchedule(darkStartsAtMinute: 20 * 60, darkEndsAtMinute: 6 * 60)!
    var colors = NavigationColors.gameRadar()
    colors.route = 0xFF34C8F6
    colors.maneuverBackground = 0xFF10233F

    return MapLibreTripMapFactory(
        fallbackStyleURL: URL(string: "https://tiles.openfreemap.org/styles/liberty")!,
        styles: MapLibreStyles(light: lightStyle, dark: darkStyle),
        theme: MapThemeConfig(mode: .auto, schedule: schedule, preset: .gameRadar),
        colors: colors,
        initialCameraMode: .threeDimensional,
        tripOptions: NavigationTripMapOptions(
            showsDestinationMarker: false,
            allowsCameraGestures: true,
            enablesAdaptiveZoom: true
        )
    )
}
```

Use `initialPreviewCenter` and `initialZoom` to position the planner when a location becomes available. Connect `onMapTap` and `previewPoints` to your own list of route points. To hide readouts in either ready-made screen, set `showsSpeedometer` or `showsSpeedLimit` to `false`. [DemoAppearanceSettings.swift](vrock-navigation-ios-example/DemoAppearanceSettings.swift)

### Add posted speed limits

Pass an `OSMSpeedLimitProvider` to `session.start` with your Overpass interpreter URL. The built-in screen shows the limit when a value is available. For your own data source, implement `NavigationSpeedLimitProvider` and return limits in meters per second. For your own screen, read `NavigationProgress.speedLimitMetersPerSecond` and format it with `NavigationMeasurementSystem.formatSpeedLimit(_:)`.

```swift
import Foundation
import VRockNavigationCore
import VRockNavigationLicense
import VRockNavigationSpeedLimitsOSM

@MainActor
func startWithLimits(
    session: NavigationSession,
    route: NavigationRoute,
    request: RouteRequest,
    routing: any RoutingProvider,
    overpassEndpoint: URL
) async throws {
    try await NavigationLicense.authorize()
    session.start(
        route: route,
        request: request,
        routingProvider: routing,
        speedLimitProvider: OSMSpeedLimitProvider(endpoint: overpassEndpoint)
    )
}
```

## SwiftUI previews and localization

Open [ContentView.swift](vrock-navigation-ios-example/ContentView.swift) for the planner preview or [DemoAppearanceSettingsView.swift](vrock-navigation-ios-example/DemoAppearanceSettingsView.swift) for the settings preview. The planner preview disables the initial location request.

The example resolves its UI text with `String(localized:)`. Add translations to [Localizable.xcstrings](vrock-navigation-ios-example/Localizable.xcstrings) and keep the location permission text in [InfoPlist.xcstrings](vrock-navigation-ios-example/InfoPlist.xcstrings).

## Build and test Release

**Debug** supports navigation without a VRock activation key. Follow these steps to test **Release** on an iPhone.

1. Select your signing team and register the bundle ID of the app you will install in the [VRock cabinet](https://vrocknavigation.com/cabinet/). The example defaults to `com.vrock.navigationexample.vrock-navigation-ios-example`. If you change it for signing, issue the iOS activation key for the new bundle ID.
2. Set `VROCK_ACTIVATION_KEY` in your local `Config/Secrets.xcconfig`. In your own app, call `NavigationLicense.configure(activationKey:)` at startup.
3. Build and install with **Release**. Choose **OSRM + MapLibre**, add two points and start **Tap to drive**. The first license activation needs access to the VRock server. A valid cached license can be reused offline until it expires. Routing and online tiles still need internet access.

## Where to look in the code

| File | What it shows |
| --- | --- |
| [ContentView.swift](vrock-navigation-ios-example/ContentView.swift) | Route planner, UI selection, settings and the SwiftUI trip screen. |
| [DemoNavigationModel.swift](vrock-navigation-ios-example/DemoNavigationModel.swift) | Route requests, OSRM and Google settings, map factories, session and voice setup. |
| [DemoLocationSource.swift](vrock-navigation-ios-example/DemoLocationSource.swift) | Location permissions and live or simulated fixes delivered to the same session. |
| [DemoTapLocationSimulator.swift](vrock-navigation-ios-example/DemoTapLocationSimulator.swift) | Synthetic speed and location updates for Tap to drive. |
| [DemoAppearanceSettingsView.swift](vrock-navigation-ios-example/DemoAppearanceSettingsView.swift) | Settings form, theme schedule, units and color pickers. |
| [DemoAppearanceSettings.swift](vrock-navigation-ios-example/DemoAppearanceSettings.swift) | Saved settings mapped to SDK colors and trip options. |
| [UIKitNavigationScreen.swift](vrock-navigation-ios-example/UIKitNavigationScreen.swift) | Hosting the SDK's UIKit controller in SwiftUI. |
