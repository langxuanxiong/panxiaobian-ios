import Foundation

struct ReportsResponse: Codable {
    let reports: [DailyReportRow]
}

struct ReportResponse: Codable {
    let report: DailyReportRow
}

struct GenerateReportResponse: Codable {
    let status: String
    let report: DailyReportRow
}

struct WatchlistResponse: Codable {
    let items: [WatchlistItem]
}

struct StockSearchResponse: Codable {
    let stocks: [StockCatalogItem]
}

struct ChatResponse: Codable {
    let answer: String
}

struct DailyReportRow: Codable, Identifiable, Equatable {
    let id: String
    let userId: String?
    let reportDate: String
    let reportJson: DailyReport
    let status: String?
    let createdAt: String?
}

struct DailyReport: Codable, Equatable {
    let date: String
    let marketWeather: MarketWeather
    let editorBrief: String
    let whatHappened: String
    let dailyStory: DailyStory
    let watchlistUpdates: [WatchlistUpdate]
    let riskNotes: [String]
    let closingLetter: String
    let sourceUrls: [String]
}

struct MarketWeather: Codable, Equatable {
    let emoji: String
    let label: String
    let reason: String
}

struct DailyStory: Codable, Equatable {
    let title: String
    let body: String
}

struct WatchlistUpdate: Codable, Identifiable, Equatable {
    var id: String { code }
    let code: String
    let name: String
    let status: String
    let plainExplanation: String
    let riskNote: String
}

struct WatchlistItem: Codable, Identifiable, Equatable {
    let id: String
    let userId: String?
    let code: String
    let name: String
    let market: String
    let sector: String
    let createdAt: String?
}

struct StockCatalogItem: Codable, Identifiable, Equatable {
    var id: String { code }
    let code: String
    let name: String
    let market: String
    let sector: String
}
