import Foundation

struct CompletedFocusSession: Identifiable, Codable, Equatable, Sendable {
    let id: UUID
    let startedAt: Date
    let completedAt: Date
    let duration: TimeInterval

    init(
        id: UUID = UUID(),
        startedAt: Date? = nil,
        completedAt: Date = Date(),
        duration: TimeInterval
    ) {
        let sanitizedDuration = max(0, duration)
        self.id = id
        self.completedAt = completedAt
        self.duration = sanitizedDuration
        self.startedAt = startedAt ?? completedAt.addingTimeInterval(-sanitizedDuration)
    }
}

struct DailyFocusSummary: Identifiable, Equatable, Sendable {
    let date: Date
    let sessions: [CompletedFocusSession]

    var id: Date { date }

    var sessionCount: Int {
        sessions.count
    }

    var totalDuration: TimeInterval {
        sessions.reduce(0) { $0 + $1.duration }
    }
}
