import Foundation
import SwiftData

@Model
final class WatchlistStock {
    @Attribute(.unique) var code: String
    var name: String
    var market: String
    var sector: String
    var updatedAt: Date

    init(code: String, name: String, market: String, sector: String, updatedAt: Date = .now) {
        self.code = code
        self.name = name
        self.market = market
        self.sector = sector
        self.updatedAt = updatedAt
    }
}

@Model
final class CachedReport {
    @Attribute(.unique) var reportDate: String
    var title: String
    var summary: String
    var payload: Data
    var updatedAt: Date

    init(reportDate: String, title: String, summary: String, payload: Data, updatedAt: Date = .now) {
        self.reportDate = reportDate
        self.title = title
        self.summary = summary
        self.payload = payload
        self.updatedAt = updatedAt
    }
}

@Model
final class ChatMessageRecord {
    var id: UUID
    var role: String
    var content: String
    var createdAt: Date

    init(id: UUID = UUID(), role: String, content: String, createdAt: Date = .now) {
        self.id = id
        self.role = role
        self.content = content
        self.createdAt = createdAt
    }
}

@Model
final class AfterCloseRecord {
    @Attribute(.unique) var dayKey: String
    var mood: String
    var reflection: String
    var reminder: String
    var updatedAt: Date

    init(dayKey: String, mood: String, reflection: String, reminder: String, updatedAt: Date = .now) {
        self.dayKey = dayKey
        self.mood = mood
        self.reflection = reflection
        self.reminder = reminder
        self.updatedAt = updatedAt
    }
}
