//
//  AppState.swift
//  InterAACtionPad
//

import Observation
import SwiftUI

@MainActor
@Observable
final class AppState {
    var selectedModule: Module?
    var isEyeTrackingEnabled: Bool = false
    var showsGazeCursor: Bool = true
    var preferredColorSchemeRaw: String = "system"

    var colorScheme: ColorScheme? {
        switch preferredColorSchemeRaw {
        case "light": return .light
        case "dark":  return .dark
        default:      return nil
        }
    }
}
