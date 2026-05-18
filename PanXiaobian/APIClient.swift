import Foundation

enum APIClientError: LocalizedError {
    case badURL
    case badStatus(Int, String)

    var errorDescription: String? {
        switch self {
        case .badURL:
            return "本地服务地址不可用。"
        case let .badStatus(code, message):
            return "请求失败 \(code)：\(message)"
        }
    }
}

actor APIClient {
    static let shared = APIClient()

    var baseURL = URL(string: "http://localhost:3000")!

    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }()

    private let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        return encoder
    }()

    func listReports(limit: Int = 30) async throws -> [DailyReportRow] {
        try await get("/api/reports?limit=\(limit)", as: ReportsResponse.self).reports
    }

    func generateDailyReport() async throws -> DailyReportRow {
        let body = ["source": "ios-manual-demo"]
        return try await post("/api/jobs/generate-daily-report", body: body, as: GenerateReportResponse.self).report
    }

    func listWatchlist() async throws -> [WatchlistItem] {
        try await get("/api/watchlist", as: WatchlistResponse.self).items
    }

    func searchStocks(query: String) async throws -> [StockCatalogItem] {
        guard let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
            return []
        }
        return try await get("/api/stocks/search?q=\(encoded)", as: StockSearchResponse.self).stocks
    }

    func addWatchlist(input: String) async throws -> [WatchlistItem] {
        try await post("/api/watchlist", body: ["input": input], as: WatchlistResponse.self).items
    }

    func deleteWatchlist(id: String) async throws {
        guard let url = URL(string: "/api/watchlist/\(id)", relativeTo: baseURL) else {
            throw APIClientError.badURL
        }
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        _ = try await send(request, as: EmptyResponse.self)
    }

    func askEditor(question: String) async throws -> String {
        try await post("/api/chat", body: ["question": question], as: ChatResponse.self).answer
    }

    private func get<T: Decodable>(_ path: String, as type: T.Type) async throws -> T {
        guard let url = URL(string: path, relativeTo: baseURL) else {
            throw APIClientError.badURL
        }
        return try await send(URLRequest(url: url), as: type)
    }

    private func post<Body: Encodable, T: Decodable>(_ path: String, body: Body, as type: T.Type) async throws -> T {
        guard let url = URL(string: path, relativeTo: baseURL) else {
            throw APIClientError.badURL
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try encoder.encode(body)
        return try await send(request, as: type)
    }

    private func send<T: Decodable>(_ request: URLRequest, as type: T.Type) async throws -> T {
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw APIClientError.badStatus(-1, "没有收到 HTTP 响应。")
        }
        guard (200..<300).contains(http.statusCode) else {
            let message = String(data: data, encoding: .utf8) ?? "未知错误"
            throw APIClientError.badStatus(http.statusCode, message)
        }
        if T.self == EmptyResponse.self {
            return EmptyResponse() as! T
        }
        return try decoder.decode(T.self, from: data)
    }
}

struct EmptyResponse: Decodable {}
