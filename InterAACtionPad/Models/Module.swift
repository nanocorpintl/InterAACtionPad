//
//  Module.swift
//  InterAACtionPad
//

import Foundation

struct Module: Identifiable, Hashable, Sendable {
    let id: String
    let titleKey: LocalizedStringResource
    let subtitleKey: LocalizedStringResource
    let imageResource: String
    let indexFile: String
    let subdirectory: String?

    static let augCom = Module(
        id: "augcom",
        titleKey: "module.augcom.title",
        subtitleKey: "module.augcom.subtitle",
        imageResource: "augCom_Logo",
        indexFile: "index",
        subdirectory: "www"
    )

    static let visualScene = Module(
        id: "visual-scene",
        titleKey: "module.visual_scene.title",
        subtitleKey: "module.visual_scene.subtitle",
        imageResource: "visuelSceneDisplay",
        indexFile: "index",
        subdirectory: "www/InterAACtionScene"
    )

    static let mediaPlayer = Module(
        id: "media-player",
        titleKey: "module.media_player.title",
        subtitleKey: "module.media_player.subtitle",
        imageResource: "gazeMediaPlayer",
        indexFile: "index",
        subdirectory: "www/InterAACtionPlayer"
    )

    static let all: [Module] = [.augCom, .visualScene, .mediaPlayer]

    func bundleURL() -> URL? {
        Bundle.main.url(
            forResource: indexFile,
            withExtension: "html",
            subdirectory: subdirectory
        )
    }
}
