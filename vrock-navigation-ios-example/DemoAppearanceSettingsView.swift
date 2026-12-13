import SwiftUI
import UIKit
import VRockNavigationCore

struct DemoAppearanceSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @State private var draft: DemoAppearanceSettings
    let onSave: (DemoAppearanceSettings) -> Void

    init(settings: DemoAppearanceSettings, onSave: @escaping (DemoAppearanceSettings) -> Void) {
        _draft = State(initialValue: settings)
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                mapSettings
                tripControls
                paletteSettings
                interfaceColors

                Section {
                    Button(String(localized: "demo.settings.palette.reset")) { draft.customColors.removeAll() }
                        .disabled(draft.customColors.isEmpty)
                    Button(String(localized: "demo.settings.reset")) { draft = DemoAppearanceSettings() }
                        .disabled(draft == DemoAppearanceSettings())
                }
            }
            .navigationTitle(String(localized: "demo.settings.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "demo.settings.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "demo.settings.save")) {
                        onSave(draft)
                        dismiss()
                    }
                }
            }
        }
    }

    private var mapSettings: some View {
        Section(String(localized: "demo.settings.map")) {
            Picker(String(localized: "demo.settings.style"), selection: $draft.mapStyle) {
                ForEach(DemoMapStyle.allCases) { style in
                    Text(style.label).tag(style)
                }
            }
            Picker(String(localized: "demo.settings.theme"), selection: $draft.mapTheme) {
                ForEach(DemoMapTheme.allCases) { theme in
                    Text(theme.label).tag(theme)
                }
            }
            if draft.mapTheme == .automatic {
                timePicker(String(localized: "demo.settings.theme.night_start"), minutes: $draft.nightStart)
                timePicker(String(localized: "demo.settings.theme.night_end"), minutes: $draft.nightEnd)
            }
            Picker(String(localized: "demo.settings.camera"), selection: $draft.startsIn3D) {
                Text(String(localized: "demo.settings.camera.2d")).tag(false)
                Text(String(localized: "demo.settings.camera.3d")).tag(true)
            }
        }
    }

    private var tripControls: some View {
        Section(String(localized: "demo.settings.trip_controls")) {
            Picker(String(localized: "demo.settings.units"), selection: $draft.measurementSystem) {
                Text(String(localized: "demo.settings.units.metric")).tag(NavigationMeasurementSystem.metric)
                Text(String(localized: "demo.settings.units.imperial")).tag(NavigationMeasurementSystem.imperial)
            }
            Toggle(isOn: $draft.showsSpeedLimits) {
                Text(String(localized: "demo.settings.trip_controls.speed_limits"))
                Text(String(localized: "demo.settings.trip_controls.speed_limits_detail"))
            }
            Toggle(String(localized: "demo.settings.trip_controls.adaptive_zoom"), isOn: $draft.enablesAdaptiveZoom)
            Toggle(String(localized: "demo.settings.trip_controls.destination"), isOn: $draft.showsDestinationMarker)
            Toggle(String(localized: "demo.settings.trip_controls.recenter"), isOn: $draft.allowsCameraGestures)
        }
    }

    private var paletteSettings: some View {
        let colors = draft.colors

        return Section(String(localized: "demo.settings.palette")) {
            Picker(String(localized: "demo.settings.palette.preset"), selection: $draft.palette) {
                ForEach(DemoPalettePreset.allCases) { palette in
                    Text(palette.label).tag(palette)
                }
            }
            colorPicker(.route, argb: colors.route)
            colorPicker(.position, argb: colors.position)
            colorPicker(.positionOutline, argb: colors.positionOutline)
            colorPicker(.turnArrow, argb: colors.turnArrow)
            colorPicker(.turnArrowOutline, argb: colors.turnArrowOutline)
        }
    }

    private var interfaceColors: some View {
        let colors = draft.colors

        return Section(String(localized: "demo.settings.interface")) {
            colorPicker(.maneuverBackground, argb: colors.maneuverBackground, system: .secondarySystemBackground)
            colorPicker(.maneuverText, argb: colors.maneuverText, system: .label)
            colorPicker(.tripPanelBackground, argb: colors.tripPanelBackground, system: .secondarySystemBackground)
            colorPicker(.tripPanelText, argb: colors.tripPanelText, system: .label)
            colorPicker(.mapButtonBackground, argb: colors.mapButtonBackground, system: .secondarySystemBackground)
            colorPicker(.mapButtonContent, argb: colors.mapButtonContent, system: .label)
            colorPicker(.screenBackground, argb: colors.screenBackground, system: .systemBackground)
        }
    }

    private func timePicker(_ label: String, minutes: Binding<Int>) -> some View {
        // Use a fixed time zone to edit wall-clock times across daylight saving transitions.
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        let date = Binding(
            get: { Date(timeIntervalSinceReferenceDate: TimeInterval(minutes.wrappedValue) * 60) },
            set: { date in
                let time = calendar.dateComponents([.hour, .minute], from: date)
                minutes.wrappedValue = (time.hour ?? 0) * 60 + (time.minute ?? 0)
            }
        )
        return DatePicker(label, selection: date, displayedComponents: .hourAndMinute)
            .environment(\.calendar, calendar)
            .environment(\.timeZone, .gmt)
    }

    private func colorPicker(_ field: DemoNavigationColor, argb: UInt32?, system: UIColor = .clear) -> some View {
        let selection = Binding(
            get: { (draft.customColors[field] ?? argb).map(DemoARGBColor.color) ?? Color(uiColor: system) },
            set: { color in
                guard let argb = DemoARGBColor.value(of: color, colorScheme: colorScheme) else { return }
                draft.customColors[field] = argb
            }
        )
        return ColorPicker(field.label, selection: selection, supportsOpacity: false)
    }
}

#Preview {
    DemoAppearanceSettingsView(settings: DemoAppearanceSettings()) { _ in }
}
