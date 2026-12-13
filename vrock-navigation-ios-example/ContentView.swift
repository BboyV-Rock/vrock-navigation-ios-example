//
//  ContentView.swift
//  vrock-navigation-ios-example
//
//  Created by BboyFlash on 12/4/26.
//

import SwiftUI
import VRockNavigationCore
import VRockNavigationSwiftUI
import VRockNavigationVoice

struct ContentView: View {
    @State private var model = DemoNavigationModel()
    @State private var selectedUI: DemoNavigationUI = .swiftUI
    @State private var showsSettings = false
    private let centersOnCurrentLocation: Bool

    init(centersOnCurrentLocation: Bool = true) {
        self.centersOnCurrentLocation = centersOnCurrentLocation
    }

    var body: some View {
        let revision = model.requestRevision

        VStack(spacing: 12) {
            if !model.isDriving {
                plannerHeader
            }

            Group {
                switch selectedUI {
                case .swiftUI:
                    VRockNavigationSwiftUI.NavigationView(
                        session: model.session, mapFactory: model.mapFactory, voiceSettings: model.voiceGuidance.settings,
                        measurementSystem: model.appearance.measurementSystem
                    )
                case .uiKit:
                    UIKitNavigationScreen(
                        session: model.session, mapFactory: model.mapFactory, voiceSettings: model.voiceGuidance.settings,
                        measurementSystem: model.appearance.measurementSystem
                    )
                    .ignoresSafeArea(.container, edges: model.isDriving ? .horizontal : [.horizontal, .bottom])
                }
            }
            .id(model.appearance)
            .id(model.routeProvider)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .sheet(isPresented: $showsSettings) {
            DemoAppearanceSettingsView(settings: model.appearance, onSave: model.applyAppearance)
        }
        .task {
            if centersOnCurrentLocation { model.requestInitialLocation() }
        }
        .task(id: revision) { await model.buildRoute(revision: revision) }
    }

    private var plannerHeader: some View {
        VStack(spacing: 12) {
            HStack {
                Picker(String(localized: "demo.ui.choice"), selection: $selectedUI) {
                    ForEach(DemoNavigationUI.allCases) { mode in
                        Text(mode.label).tag(mode)
                    }
                }
                .pickerStyle(.segmented)

                Button {
                    showsSettings = true
                } label: {
                    Image(systemName: "gearshape")
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(String(localized: "demo.settings.title"))
            }

            routePlanner(model: model)

            if let error = model.error {
                Text(error).font(.footnote).foregroundStyle(.red)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
    }

    @ViewBuilder
    private func routePlanner(model: DemoNavigationModel) -> some View {
        @Bindable var model = model
        Picker(String(localized: "demo.provider.choice"), selection: Binding(
            get: { model.routeProvider },
            set: { model.selectRouteProvider($0) }
        )) {
            ForEach(DemoRoutingProvider.allCases) { provider in
                Text(provider.label).tag(provider)
            }
        }

        if model.routeProvider == .osrm {
            TextField(String(localized: "demo.osrm.endpoint"), text: $model.endpoint)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.URL)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.go)
                .onSubmit { model.rebuildRoute() }

            TextField(String(localized: "demo.osrm.custom_query"), text: $model.customQuery)
                .textFieldStyle(.roundedBorder)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.go)
                .onSubmit { model.rebuildRoute() }
        }

        HStack {
            Button(String(localized: "demo.route.undo")) { model.undoPoint() }
                .disabled(model.selectedPoints.isEmpty)
            Button(String(localized: "demo.route.clear")) { model.clearPoints() }
                .disabled(model.selectedPoints.isEmpty)
            if model.isLoading { ProgressView() }
        }
        .buttonStyle(.bordered)

        HStack {
            Button(String(localized: "demo.route.tap_to_drive")) { Task { await model.startTapToDrive() } }
                .accessibilityHint(String(localized: "demo.route.tap_hint"))
            Button(String(localized: "demo.route.gps")) { Task { await model.startGPS() } }
            if model.isAuthorizingTrip { ProgressView() }
        }
        .buttonStyle(.bordered)
        .disabled(model.route == nil || model.isLoading || model.isAuthorizingTrip)

        Text(plannerHint)
            .font(.footnote)
            .foregroundStyle(.secondary)
        if let route = model.session.route ?? model.route,
           let distance = route.distanceMeters, let duration = route.durationSeconds,
           let formattedDistance = model.appearance.measurementSystem.formatDistance(distance) {
            let formattedDuration = Duration.seconds(duration)
                .formatted(.units(allowed: [.hours, .minutes], width: .abbreviated))
            Text(String(localized: "demo.route.summary", defaultValue: "\(formattedDistance) · \(formattedDuration)"))
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    private var plannerHint: String {
        switch model.selectedPoints.count {
        case 0: String(localized: "demo.route.pick_start")
        case 1: String(localized: "demo.route.pick_destination")
        default: String(localized: "demo.route.add_point")
        }
    }
}

#Preview {
    ContentView(centersOnCurrentLocation: false)
}
