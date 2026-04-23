//
//  EyeTrackViewModel.swift
//  InterAACtionPad
//

import AVFoundation
import Observation
import SwiftUI

enum CameraAuthorizationState: Equatable {
    case notDetermined
    case denied
    case restricted
    case authorized
}

@MainActor
@Observable
final class EyeTrackViewModel {

    private(set) var authorization: CameraAuthorizationState = .notDetermined
    private(set) var isAvailable: Bool = false

    init() {
        refreshAuthorization()
        isAvailable = Self.isFaceTrackingAvailable()
    }

    func refreshAuthorization() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .notDetermined: authorization = .notDetermined
        case .denied:        authorization = .denied
        case .restricted:    authorization = .restricted
        case .authorized:    authorization = .authorized
        @unknown default:    authorization = .denied
        }
    }

    func requestAuthorization() async {
        let granted = await AVCaptureDevice.requestAccess(for: .video)
        authorization = granted ? .authorized : .denied
    }

    private static func isFaceTrackingAvailable() -> Bool {
        #if targetEnvironment(simulator)
        return false
        #else
        return true
        #endif
    }
}
