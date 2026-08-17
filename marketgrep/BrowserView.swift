import SwiftUI

/// Shared browser content: a `WKWebView` plus a top loading progress bar and a
/// bottom toolbar (back / forward / reload).
///
/// It is used directly as the detail pane on iPad (where `NavigationSplitView`
/// supplies the navigation bar) and is wrapped in a `NavigationStack` by
/// `BrowserView` for the iPhone tab pages.
struct BrowserContentView: View {
    let url: URL
    let fallbackTitle: String

    @StateObject private var navigator = WebViewNavigator()

    var body: some View {
        VStack(spacing: 0) {
            if navigator.isLoading {
                ProgressView(value: navigator.estimatedProgress)
                    .progressViewStyle(.linear)
                    .tint(Color("AccentColor"))
                    .frame(height: 2)
                    .animation(.easeInOut, value: navigator.estimatedProgress)
            }

            WebView(url: url, navigator: navigator)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .navigationTitle(navigator.title.isEmpty ? fallbackTitle : navigator.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .bottomBar) {
                Button {
                    navigator.goBack()
                } label: {
                    Label("返回", systemImage: "chevron.left")
                }
                .disabled(!navigator.canGoBack)

                Button {
                    navigator.goForward()
                } label: {
                    Label("前进", systemImage: "chevron.right")
                }
                .disabled(!navigator.canGoForward)

                Spacer()

                Button {
                    navigator.reload()
                } label: {
                    Label("刷新", systemImage: "arrow.clockwise")
                }
            }
        }
    }
}

/// iPhone tab page: wraps `BrowserContentView` in a `NavigationStack` so it
/// gets its own navigation bar and bottom toolbar, and each tab keeps its
/// own web view instance and browsing history.
struct BrowserView: View {
    let url: URL
    let fallbackTitle: String

    var body: some View {
        NavigationStack {
            BrowserContentView(url: url, fallbackTitle: fallbackTitle)
        }
    }
}
