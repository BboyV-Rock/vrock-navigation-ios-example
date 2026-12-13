# VRock Navigation iOS Example

A sample app for the VRock Navigation SDK. It demonstrates the same navigation session
in **SwiftUI** and **UIKit** with **OSRM + MapLibre** or **Google Routes + Google Maps**.

## Quick start

Use Xcode 27.2 or newer. The example targets iOS 27.2. The SDK itself targets iOS 17 and later.
Xcode fetches the SDK from the `master` branch through Swift Package Manager.
Use a GitHub account with read access to the private SDK repository.
[VRock Navigation SDK](https://github.com/BboyV-Rock/vrock-navigation-ios-sdk)

If Xcode prompts for authentication, select an account with access in **Xcode → Settings → Accounts**.

Open [vrock-navigation-ios-example.xcodeproj](vrock-navigation-ios-example.xcodeproj),
select the **vrock-navigation-ios-example** scheme, and build or run the app.
Allow Xcode to resolve the Swift package dependencies. You can also build from Terminal.

```sh
xcodebuild -project vrock-navigation-ios-example.xcodeproj \
  -scheme vrock-navigation-ios-example \
  -configuration Debug \
  -destination 'generic/platform=iOS' \
  CODE_SIGNING_ALLOWED=NO build
```

The example uses a public OSRM endpoint for evaluation without an API key.
Route calculation and map tiles require an internet connection.

## What's included

| Area | What to try |
| --- | --- |
| Route planning | Tap an origin, destination and intermediate waypoints. Switch providers, undo points or clear the route. |
| Maps and routing | OSRM + MapLibre, with a public evaluation endpoint or your own OSRM server. Google Routes + Google Maps uses your own Google API key. |
| Trip screens | Ready-made SwiftUI and UIKit screens, shown full screen during the trip with portrait and landscape layouts. |
| Driving modes | Simulate movement with **Tap to drive** or use live **GPS** on an iPhone. |
| Guidance | Next maneuver, turn arrow, voice prompts, remaining distance and time, speedometer, optional speed limits and rerouting. |
| Appearance | Standard and Game Radar styles, light and dark themes, scheduled night mode, and customizable navigation colors. |
| Camera | 2D and 3D, smooth follow, adaptive zoom, panning and recentering. |
| Units | Metric or imperial for distances and speed. |

## Plan a route and start navigation

On first open, allow location access to center the map on your current position at city scale.
You can pan the map or add a route point while the location request is pending.

1. Choose **SwiftUI** or **UIKit** and select a **Route provider**. OSRM + MapLibre is the default.
2. Tap the map to set the start and destination. Each additional tap sets a new destination. The
   points between the start and destination become waypoints in tap order. The app rebuilds
   the route automatically. Use **Undo** to remove the last point or **Clear** to start over.
3. Choose **Tap to drive**, then tap forward along the route to simulate movement. For a
   live trip, choose **GPS** on an iPhone, allow precise location, and start near the route.
4. The navigator fills the screen during the trip in either SwiftUI or UIKit.
   Tap **End trip** to stop navigation and return to the planner.

## Try the navigation features

- The maneuver card shows the next instruction and distance to the turn. The trip panel
  shows the remaining distance, the estimated time left, and the current speed in the selected units.
  Speed comes from GPS or the **Tap to drive** simulation.
- The remaining route line shortens in sync with the vehicle marker. The camera smooths small
  movements between close points. Tap **2D** or **3D** to switch perspective. Drag, zoom or
  rotate the map to pause following, then tap **Recenter** to resume it. Game Radar fades the
  line just ahead of the marker.
- Within 150 m of the next maneuver, look for a turn arrow on the road and listen for the
  voice instruction. Arrival has its own announcement. Use the speaker button to mute or
  unmute voice guidance.
- To try rerouting in **Tap to drive**, tap three consecutive points more than 50 m from
  the active route. The replacement route starts from the last tap and keeps the remaining
  waypoints. **GPS** uses the same behavior when location fixes are sufficiently accurate.

## Customize the map and navigation

Open **Settings** from the route planner with the gear button. Choose the **Standard**
or **Game Radar** map style, the light or dark theme, and the camera perspective for
the start of a trip. The defaults are **Standard**, **Light**, and **3D**. In **Automatic**
theme mode, set when the night style starts and ends in local time.

In **Trip controls → Measurement system**, choose **Metric** (m, km, km/h) or
**Imperial** (ft, mi, mph). This applies to the route summary, maneuver distances,
speedometer, and posted speed limits. The default is **Metric**.

Enable **Show speed limits** under **Trip controls** to try limits with either routing
provider and either navigation UI. When enabled, the example sends route-matched trip
positions to the public OpenStreetMap Overpass service. The setting is off by default.
The badge appears when a posted limit is available. It works with **Tap to drive** and **GPS**.

Turn off **Show destination marker** to hide the destination pin
during navigation. Turn off **Allow panning and show Recenter** to keep the camera
following while driving. **Adaptive zoom** widens the view as speed increases and zooms
in again as the vehicle slows. GPS uses the measured speed. **Tap to drive** estimates
speed from consecutive taps and returns to zero after two seconds without a tap.
All three switches start enabled and apply only during a trip.

Choose a navigation palette independently of the map style, or use **Match map style**.
You can customize the route line, vehicle and turn arrow colors and outlines, navigation cards,
map buttons and navigation background. **Clear custom colors** restores the selected palette.
**Reset settings** restores the default map, trip and palette settings.

Tap **Save** to apply your settings to the current map while keeping your planned route.
The example saves the settings across launches and shares them between SwiftUI and UIKit,
and between MapLibre and Google Maps.

## Connect a custom OSRM server

Enter your base URL in **OSRM server URL**. In **Custom OSRM query (optional)**, enter
URL-encoded `name=value` pairs separated by `&`, with no leading `?`.

```text
fleet_profile=eco&priority=low
```

Submit the field to rebuild the route using the selected points. The demo passes these
values through `OSRMRouteOptions.customQuery`. Standard SDK options take precedence over
custom values with the same name. To return to the public demo, set the URL to
`https://routing.openstreetmap.de/routed-car/` and clear the custom query.

The example uses the standard OSRM response format. In your own integration, use the
provider's `headers` closure for authentication or supply an `OSRMResponseDecoder` for a
different response schema. See the [SDK README](https://github.com/BboyV-Rock/vrock-navigation-ios-sdk#use-your-own-osrm-server) for those integration APIs.

## Configure the local Google API key

Set `GOOGLE_API_KEY` in `Config/Secrets.xcconfig`, or copy
[the template](Config/Secrets.xcconfig.example) to that path first. Enable Routes API
and Maps SDK for iOS for the same key. Git ignores the local file. Rebuild the app and
select **Google Routes + Google Maps**.

The example reads the same key from the built app's `Info.plist` for routing and map
setup. After switching providers, the planner keeps your selected points and rebuilds
the preview with the chosen provider.

## Activate the Release build

Run the Debug configuration to try navigation without a VRock activation key.
For Release, register the example's Bundle ID under iOS in the VRock cabinet and
add the issued key to your local `Config/Secrets.xcconfig`.

```xcconfig
VROCK_ACTIVATION_KEY = your_activation_key
```

Choose the Release build configuration and select two points on the map. Route
planning and trip start require a valid license. The first activation needs access
to the VRock licensing server. During subsequent offline use, the SDK continues
to accept a valid cached license until it expires. The local secrets file is ignored
by Git.

## Reuse the integration in your own app

The sample creates one `NavigationSession` and shares it between both trip screens. Use
`DemoNavigationModel` as a reference for wiring up the provider, route request, location source,
voice guidance and map factory. Use `UIKitNavigationScreen` as an example of embedding the
SDK's UIKit controller in a SwiftUI app.

To replace the ready-made screen, observe `NavigationSession.state`, `route`, and
`reroutingStatus` in your own UI and draw the map and controls from `NavigationProgress`.
Call `session.stop()` from your own End trip action. The SDK README describes the map factory,
custom route provider and speed-limit provider interfaces.

## SwiftUI previews and localization

Open `ContentView.swift` for the planner preview or `DemoAppearanceSettingsView.swift` for the
settings preview. The planner preview disables the initial location request.
The example's English labels live in [Localizable.xcstrings](vrock-navigation-ios-example/Localizable.xcstrings).
Location permission text lives in [InfoPlist.xcstrings](vrock-navigation-ios-example/InfoPlist.xcstrings).

## Where to look in the code

| File | What it shows |
| --- | --- |
| [ContentView.swift](vrock-navigation-ios-example/ContentView.swift) | The route planner and SwiftUI/UIKit selector. |
| [DemoAppearanceSettingsView.swift](vrock-navigation-ios-example/DemoAppearanceSettingsView.swift) | The settings form and color controls. |
| [DemoAppearanceSettings.swift](vrock-navigation-ios-example/DemoAppearanceSettings.swift) | Persisted settings and their mapping to the SDK's themes and colors. |
| [DemoNavigationModel.swift](vrock-navigation-ios-example/DemoNavigationModel.swift) | Provider selection, route requests, map factories, and shared navigation and voice controllers. |
| [DemoLocationSource.swift](vrock-navigation-ios-example/DemoLocationSource.swift) | Live GPS updates and map taps delivered through the same location source. |
| [UIKitNavigationScreen.swift](vrock-navigation-ios-example/UIKitNavigationScreen.swift) | Hosting the SDK's UIKit navigation controller in the example. |
