//
//  CalibrationView.swift
//  InterAACtionPad
//
//  Created by Julien Fieschi on 30/01/2022.
//

import SwiftUI

struct CalibrationView: View {

    @State private var viewModel = EyeTrackViewModel()
    @State private var currentTargetIndex: Int = 0
    @State private var isAnimating = false

    private let targets: [UnitPoint] = [
        .topLeading, .top, .topTrailing,
        .leading,    .center, .trailing,
        .bottomLeading, .bottom, .bottomTrailing
    ]

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Color(.systemBackground).ignoresSafeArea()

                if viewModel.authorization == .authorized && viewModel.isAvailable {
                    calibrationTarget(in: proxy.size)
                    overlayInstructions
                } else {
                    authorizationPrompt
                }
            }
        }
        .navigationTitle("calibration.title")
        .navigationBarTitleDisplayMode(.inline)
        .task { viewModel.refreshAuthorization() }
    }

    private func calibrationTarget(in size: CGSize) -> some View {
        let point = targets[currentTargetIndex]
        return Image(systemName: "scope")
            .font(.system(size: 64, weight: .regular))
            .symbolRenderingMode(.hierarchical)
            .foregroundStyle(.tint)
            .scaleEffect(isAnimating ? 0.7 : 1.2)
            .animation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true),
                       value: isAnimating)
            .position(x: point.x * size.width, y: point.y * size.height)
            .onAppear { isAnimating = true }
            .accessibilityLabel(Text("a11y.calibration.target"))
            .contentShape(Rectangle())
            .onTapGesture { advance() }
    }

    private var overlayInstructions: some View {
        VStack {
            Spacer()
            VStack(spacing: 8) {
                Text("calibration.instruction.\(currentTargetIndex + 1)")
                    .font(.headline)
                ProgressView(value: Double(currentTargetIndex + 1),
                             total: Double(targets.count))
                    .progressViewStyle(.linear)
                Text("calibration.progress \(currentTargetIndex + 1) \(targets.count)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding()
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
            .padding()
        }
    }

    private var authorizationPrompt: some View {
        ContentUnavailableView {
            Label("calibration.camera.unavailable", systemImage: "camera.slash")
        } description: {
            Text(authorizationMessage)
        } actions: {
            actionButton
        }
        .padding()
    }

    private var authorizationMessage: LocalizedStringResource {
        switch viewModel.authorization {
        case .notDetermined: return "calibration.camera.request"
        case .denied:        return "calibration.camera.denied"
        case .restricted:    return "calibration.camera.restricted"
        case .authorized:
            return viewModel.isAvailable
                ? "calibration.camera.ready"
                : "calibration.camera.simulator"
        }
    }

    @ViewBuilder
    private var actionButton: some View {
        switch viewModel.authorization {
        case .notDetermined:
            Button("calibration.camera.authorize") {
                Task { await viewModel.requestAuthorization() }
            }
            .buttonStyle(.borderedProminent)
        case .denied:
            Button("calibration.camera.open_settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            .buttonStyle(.borderedProminent)
        default: EmptyView()
        }
    }

    private func advance() {
        guard currentTargetIndex + 1 < targets.count else {
            currentTargetIndex = 0
            return
        }
        currentTargetIndex += 1
    }
}

#Preview {
    NavigationStack { CalibrationView() }
        .environment(AppState())
}
