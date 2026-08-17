import Foundation
import WebKit
import SwiftUI

/// Observable state bridge between `WKWebView` (UIKit) and SwiftUI.
///
/// Holds a weak reference to the underlying web view and exposes the
/// navigation controls and state that the SwiftUI toolbar binds to.
final class WebViewNavigator: ObservableObject {
    weak var webView: WKWebView?

    @Published var canGoBack: Bool = false
    @Published var canGoForward: Bool = false
    @Published var isLoading: Bool = false
    @Published var estimatedProgress: Double = 0
    @Published var title: String = ""

    func goBack() {
        webView?.goBack()
    }

    func goForward() {
        webView?.goForward()
    }

    func reload() {
        if webView?.url != nil {
            webView?.reload()
        }
    }
}
