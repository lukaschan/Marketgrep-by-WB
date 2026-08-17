import SwiftUI
import WebKit

/// SwiftUI wrapper around `WKWebView`.
///
/// - Loads the given URL on creation.
/// - Allows in-page link navigation (default `WKWebView` behaviour).
/// - Enables swipe-to-go-back/forward gestures.
/// - Adds native pull-to-refresh (`UIRefreshControl`) on the scroll view.
/// - Publishes loading state, progress, title and back/forward availability
///   through the supplied `WebViewNavigator`.
struct WebView: UIViewRepresentable {
    let url: URL
    @ObservedObject var navigator: WebViewNavigator

    func makeCoordinator() -> Coordinator {
        Coordinator(navigator: navigator)
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.contentInsetAdjustmentBehavior = .automatic
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator

        let keyPaths: [String] = [
            #keyPath(WKWebView.estimatedProgress),
            #keyPath(WKWebView.title),
            #keyPath(WKWebView.canGoBack),
            #keyPath(WKWebView.canGoForward),
            #keyPath(WKWebView.isLoading)
        ]
        for keyPath in keyPaths {
            webView.addObserver(context.coordinator, forKeyPath: keyPath, options: .new, context: nil)
        }

        // Pull-to-refresh: native UIRefreshControl attached to the web view's
        // scroll view; tinted with the app accent colour.
        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(context.coordinator, action: #selector(Coordinator.handleRefresh), for: .valueChanged)
        if let accent = UIColor(named: "AccentColor") {
            refreshControl.tintColor = accent
        }
        webView.scrollView.refreshControl = refreshControl
        webView.scrollView.bounces = true

        navigator.webView = webView
        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        // Navigation is driven by `WebViewNavigator`; nothing to sync here.
    }

    static func dismantleUIView(_ uiView: WKWebView, coordinator: Coordinator) {
        let keyPaths: [String] = [
            #keyPath(WKWebView.estimatedProgress),
            #keyPath(WKWebView.title),
            #keyPath(WKWebView.canGoBack),
            #keyPath(WKWebView.canGoForward),
            #keyPath(WKWebView.isLoading)
        ]
        for keyPath in keyPaths {
            uiView.removeObserver(coordinator, forKeyPath: keyPath)
        }
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        let navigator: WebViewNavigator

        init(navigator: WebViewNavigator) {
            self.navigator = navigator
        }

        /// Triggered by pull-to-refresh; reloads the current page.
        @objc func handleRefresh() {
            navigator.webView?.reload()
        }

        override func observeValue(
            forKeyPath keyPath: String?,
            of object: Any?,
            change: [NSKeyValueChangeKey: Any]?,
            context: UnsafeMutableRawPointer?
        ) {
            guard let webView = object as? WKWebView else { return }
            DispatchQueue.main.async {
                switch keyPath {
                case #keyPath(WKWebView.estimatedProgress):
                    self.navigator.estimatedProgress = min(1.0, webView.estimatedProgress)
                case #keyPath(WKWebView.title):
                    self.navigator.title = webView.title ?? ""
                case #keyPath(WKWebView.canGoBack):
                    self.navigator.canGoBack = webView.canGoBack
                case #keyPath(WKWebView.canGoForward):
                    self.navigator.canGoForward = webView.canGoForward
                case #keyPath(WKWebView.isLoading):
                    self.navigator.isLoading = webView.isLoading
                    // Dismiss the pull-to-refresh spinner once loading ends.
                    if !webView.isLoading {
                        webView.scrollView.refreshControl?.endRefreshing()
                    }
                default:
                    break
                }
            }
        }

        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
        ) {
            // Allow all in-page navigation to happen within this web view.
            decisionHandler(.allow)
        }
    }
}
