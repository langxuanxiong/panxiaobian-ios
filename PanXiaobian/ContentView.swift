import SwiftUI

enum MainTab {
    case reports
    case chat
    case afterClose
    case watchlist
}

struct ContentView: View {
    @State private var selectedTab: MainTab = .reports

    var body: some View {
        TabView(selection: $selectedTab) {
            ReportsView()
                .tabItem {
                    Label("日报", systemImage: "book.pages")
                }
                .tag(MainTab.reports)

            ChatView()
                .tabItem {
                    Label("小编", systemImage: "bubble.left.and.bubble.right")
                }
                .tag(MainTab.chat)

            AfterCloseView()
                .tabItem {
                    Label("收盘以后", systemImage: "moon")
                }
                .tag(MainTab.afterClose)

            WatchlistView()
                .tabItem {
                    Label("自选", systemImage: "star")
                }
                .tag(MainTab.watchlist)
        }
        .tint(AppTheme.gold)
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
}
