import SwiftData
import SwiftUI

@main
struct PanXiaobianApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [
            WatchlistStock.self,
            CachedReport.self,
            ChatMessageRecord.self,
            AfterCloseRecord.self
        ])
    }
}
