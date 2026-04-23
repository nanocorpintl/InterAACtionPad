//
//  SecureWebView.swift
//  InterAACtionPad
//

import SwiftUI
import WebKit

struct SecureWebView: UIViewRepresentable {
    let module: Module

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        configuration.preferences.isFraudulentWebsiteWarningEnabled = true
        configuration.upgradeKnownHostsToHTTPS = true
        configuration.websiteDataStore = .nonPersistent()

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.isInspectable = false
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.bounces = false

        load(into: webView, coordinator: context.coordinator)
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        guard context.coordinator.currentModuleID != module.id else { return }
        load(into: webView, coordinator: context.coordinator)
    }

    private func load(into webView: WKWebView, coordinator: Coordinator) {
        coordinator.currentModuleID = module.id
        guard let url = module.bundleURL() else {
            webView.loadHTMLString(Self.errorHTML, baseURL: nil)
            return
        }
        let readAccess = url.deletingLastPathComponent()
        webView.loadFileURL(url, allowingReadAccessTo: readAccess)
    }

    private static let errorHTML = """
    <!doctype html><html><head><meta charset="utf-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <style>body{font-family:-apple-system;padding:2rem;color:#333}</style>
    </head><body>
    <h1>Ressource introuvable</h1>
    <p>Le contenu du module n'a pas pu être chargé depuis le bundle.</p>
    </body></html>
    """

    final class Coordinator: NSObject, WKNavigationDelegate {
        var currentModuleID: String?

        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void
        ) {
            guard let url = navigationAction.request.url else {
                decisionHandler(.cancel); return
            }
            if url.isFileURL || url.absoluteString == "about:blank" {
                decisionHandler(.allow)
            } else if (url.scheme == "http" || url.scheme == "https"),
                      navigationAction.navigationType == .linkActivated {
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
            } else {
                decisionHandler(.cancel)
            }
        }
    }
}
