//
//  ContentView.swift
//  InterAACtionPad
//
//  Created by Julien Fieschi on 11/11/2021.
//

import SwiftUI

struct ContentView: View {

    @Environment(AppState.self) private var appState

    var body: some View {
        @Bindable var appState = appState
        NavigationSplitView {
            ModuleListView(selection: $appState.selectedModule)
                .navigationTitle("app.title")
                .toolbar { toolbar }
        } detail: {
            if let module = appState.selectedModule {
                ModuleDetailView(module: module)
                    .id(module.id)
            } else {
                WelcomeView()
            }
        }
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            NavigationLink {
                CalibrationView()
            } label: {
                Label("toolbar.calibration", systemImage: "cursorarrow.motionlines.click")
            }
            .accessibilityLabel(Text("a11y.calibration"))
        }
        ToolbarItem(placement: .topBarTrailing) {
            SettingsMenu()
        }
    }
}

struct ModuleListView: View {
    @Binding var selection: Module?

    var body: some View {
        List(Module.all, selection: $selection) { module in
            NavigationLink(value: module) {
                ModuleRowView(module: module)
            }
            .accessibilityHint(Text("a11y.module.hint"))
        }
        .listStyle(.sidebar)
    }
}

struct ModuleRowView: View {
    let module: Module

    var body: some View {
        HStack(spacing: 16) {
            Image(module.imageResource)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxWidth: 96, maxHeight: 96)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(module.titleKey)
                    .font(.title3.weight(.semibold))
                Text(module.subtitleKey)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 8)
    }
}

struct WelcomeView: View {
    var body: some View {
        ContentUnavailableView {
            Label("welcome.title", systemImage: "square.grid.2x2")
        } description: {
            Text("welcome.description")
        }
    }
}

struct SettingsMenu: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        @Bindable var appState = appState
        Menu {
            Toggle(isOn: $appState.isEyeTrackingEnabled) {
                Label("settings.eye_tracking", systemImage: "eye")
            }
            Toggle(isOn: $appState.showsGazeCursor) {
                Label("settings.gaze_cursor", systemImage: "circle.dashed")
            }
            .disabled(!appState.isEyeTrackingEnabled)
            Divider()
            Picker("settings.appearance", selection: $appState.preferredColorSchemeRaw) {
                Text("settings.appearance.system").tag("system")
                Text("settings.appearance.light").tag("light")
                Text("settings.appearance.dark").tag("dark")
            }
        } label: {
            Label("toolbar.settings", systemImage: "gearshape")
        }
    }
}

struct ModuleDetailView: View {
    let module: Module

    var body: some View {
        SecureWebView(module: module)
            .ignoresSafeArea(edges: .bottom)
            .navigationTitle(Text(module.titleKey))
            .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    ContentView()
        .environment(AppState())
}
