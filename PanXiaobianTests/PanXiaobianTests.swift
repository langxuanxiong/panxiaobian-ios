import SwiftData
import XCTest
@testable import PanXiaobian

final class PanXiaobianTests: XCTestCase {
    func testDailyReportDecodesSnakeCaseJSON() throws {
        let json = """
        {
          "id": "r1",
          "user_id": "u1",
          "report_date": "2026-05-18",
          "status": "completed",
          "created_at": "2026-05-18T08:00:00.000Z",
          "report_json": {
            "date": "2026-05-18",
            "market_weather": { "emoji": "🌫", "label": "震荡观望", "reason": "热点轮动较快" },
            "editor_brief": "今天市场更像是在试探方向。",
            "what_happened": "演示数据与公开信息整理。",
            "daily_story": { "title": "资金寻找确定性", "body": "先看事实。" },
            "watchlist_updates": [
              { "code": "600519.SH", "name": "贵州茅台", "status": "平稳观察", "plain_explanation": "跟随消费方向波动。", "risk_note": "以公告为准。" }
            ],
            "risk_notes": ["不因为一天涨跌改变全部判断。"],
            "closing_letter": "今晚先把生活还给自己。",
            "source_urls": ["https://www.sse.com.cn/"]
          }
        }
        """.data(using: .utf8)!

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        let report = try decoder.decode(DailyReportRow.self, from: json)

        XCTAssertEqual(report.reportDate, "2026-05-18")
        XCTAssertEqual(report.reportJson.marketWeather.label, "震荡观望")
        XCTAssertEqual(report.reportJson.watchlistUpdates.first?.name, "贵州茅台")
    }

    func testWatchlistModelStoresStockIdentity() throws {
        let stock = WatchlistStock(code: "300750.SZ", name: "宁德时代", market: "SZ", sector: "新能源 / 动力电池")

        XCTAssertEqual(stock.code, "300750.SZ")
        XCTAssertEqual(stock.name, "宁德时代")
        XCTAssertEqual(stock.market, "SZ")
    }

    func testAfterCloseRecordPersistsInMemory() throws {
        let schema = Schema([AfterCloseRecord.self])
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        let context = ModelContext(container)

        let record = AfterCloseRecord(
            dayKey: "2026-05-18",
            mood: "平静",
            reflection: "只记录事实。",
            reminder: "少看盘半小时"
        )
        context.insert(record)
        try context.save()

        let descriptor = FetchDescriptor<AfterCloseRecord>()
        let saved = try context.fetch(descriptor)

        XCTAssertEqual(saved.count, 1)
        XCTAssertEqual(saved.first?.reminder, "少看盘半小时")
    }
}
