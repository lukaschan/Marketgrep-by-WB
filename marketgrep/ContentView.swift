import SwiftUI

/// The three web destinations, centralised so iPhone tabs and the iPad
/// sidebar stay in sync.
enum Site: String, CaseIterable, Identifiable {
    case marketgrep
    case liquidity
    case history

    var id: String { rawValue }

    var title: String {
        switch self {
        case .marketgrep: return "MarketGrep"
        case .liquidity: return "流动性"
        case .history: return "市场史"
        }
    }

    var systemImage: String {
        switch self {
        case .marketgrep: return "magnifyingglass"
        case .liquidity: return "dollarsign.circle"
        case .history: return "clock"
        }
    }

    var url: URL {
        switch self {
        case .marketgrep: return URL(string: "https://lite.marketgrep.com")!
        case .liquidity: return URL(string: "https://dollarliquidity.com")!
        case .history: return URL(string: "https://historyofmarket.com")!
        }
    }
}

struct ContentView: View {
    /// Drives the layout choice: a sidebar on iPad (regular width), the
    /// bottom tab bar on iPhone (compact width). This also adapts correctly
    /// when an iPad window is shrunk via Stage Manager / multitasking.
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var selection: Site = .marketgrep

    var body: some View {
        if horizontalSizeClass == .regular {
            iPadLayout(selection: $selection)
        } else {
            iPhoneLayout()
        }
    }
}

/// iPhone / compact-width layout: classic bottom tab bar, each tab keeps its
/// own `WKWebView` instance and browsing history.
private struct iPhoneLayout: View {
    var body: some View {
        TabView {
            ForEach(Site.allCases) { site in
                BrowserView(url: site.url, fallbackTitle: site.title)
                    .tabItem {
                        Label(site.title, systemImage: site.systemImage)
                    }
            }
        }
        .tint(Color("AccentColor"))
    }
}

/// iPad / regular-width layout: an enhanced sidebar that lists the three
/// sites and shows the selected one in the detail pane.
private struct iPadLayout: View {
    @Binding var selection: Site

    var body: some View {
        NavigationSplitView {
            List(Site.allCases, selection: $selection) { site in
                Label(site.title, systemImage: site.systemImage)
                    .tag(site)
            }
            .navigationTitle("MarketGrep")
        } detail: {
            BrowserContentView(url: selection.url, fallbackTitle: selection.title)
                .id(selection) // fresh web view per site selection
        }
        .tint(Color("AccentColor"))
    }
}
