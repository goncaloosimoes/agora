import Foundation
import Observation

@MainActor
@Observable
final class SessionHistoryStore {
    private(set) var sessions: [CompletedFocusSession]

    @ObservationIgnored private let storageURL: URL
    @ObservationIgnored private let fileManager: FileManager

    init(storageURL: URL? = nil, fileManager: FileManager = .default) {
        self.fileManager = fileManager
        let resolvedURL = storageURL ?? Self.defaultStorageURL(fileManager: fileManager)
        if storageURL == nil {
            Self.migrateLegacyHistoryIfNeeded(to: resolvedURL, fileManager: fileManager)
        }
        self.storageURL = resolvedURL
        self.sessions = Self.loadSessions(from: resolvedURL, fileManager: fileManager)
    }

    var totalCompletedSessions: Int {
        sessions.count
    }

    var totalFocusTime: TimeInterval {
        sessions.reduce(0) { $0 + $1.duration }
    }

    func record(_ session: CompletedFocusSession) {
        sessions.append(session)
        sessions.sort(by: Self.descendingOrder)
        persistSessions()
    }

    func clearHistory() {
        guard !sessions.isEmpty else { return }
        sessions.removeAll()
        persistSessions()
    }

    func completedSessions(on date: Date, calendar: Calendar = .current) -> [CompletedFocusSession] {
        sessions.filter { calendar.isDate($0.completedAt, inSameDayAs: date) }
    }

    func completedSessionCount(on date: Date, calendar: Calendar = .current) -> Int {
        completedSessions(on: date, calendar: calendar).count
    }

    func focusTime(on date: Date, calendar: Calendar = .current) -> TimeInterval {
        completedSessions(on: date, calendar: calendar).reduce(0) { $0 + $1.duration }
    }

    func dailySummaries(calendar: Calendar = .current) -> [DailyFocusSummary] {
        let grouped = Dictionary(grouping: sessions) { session in
            calendar.startOfDay(for: session.completedAt)
        }

        return grouped
            .map { day, daySessions in
                DailyFocusSummary(
                    date: day,
                    sessions: daySessions.sorted(by: Self.descendingOrder)
                )
            }
            .sorted { $0.date > $1.date }
    }

    static func defaultStorageURL(fileManager: FileManager = .default) -> URL {
        let baseDirectory =
            fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fileManager.temporaryDirectory

        return baseDirectory
            .appendingPathComponent("Agora", isDirectory: true)
            .appendingPathComponent("session-history.json", isDirectory: false)
    }

    private static func migrateLegacyHistoryIfNeeded(to destinationURL: URL, fileManager: FileManager) {
        guard !fileManager.fileExists(atPath: destinationURL.path),
              let baseDirectory = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            return
        }

        let legacyURL = baseDirectory
            .appendingPathComponent("FocusBar", isDirectory: true)
            .appendingPathComponent("session-history.json", isDirectory: false)

        guard fileManager.fileExists(atPath: legacyURL.path) else {
            return
        }

        do {
            try fileManager.createDirectory(
                at: destinationURL.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            try fileManager.copyItem(at: legacyURL, to: destinationURL)
        } catch {
            // Ignore migration errors and start cleanly if legacy file cannot be copied.
        }
    }

    private func persistSessions() {
        do {
            let directoryURL = storageURL.deletingLastPathComponent()
            try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)

            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

            let data = try encoder.encode(sessions)
            try data.write(to: storageURL, options: .atomic)
        } catch {
            // Keep in-memory history intact if persistence temporarily fails.
        }
    }

    private static func loadSessions(from url: URL, fileManager: FileManager) -> [CompletedFocusSession] {
        guard fileManager.fileExists(atPath: url.path) else {
            return []
        }

        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode([CompletedFocusSession].self, from: data)
                .sorted(by: descendingOrder)
        } catch {
            return []
        }
    }

    private static func descendingOrder(lhs: CompletedFocusSession, rhs: CompletedFocusSession) -> Bool {
        if lhs.completedAt != rhs.completedAt {
            return lhs.completedAt > rhs.completedAt
        }

        return lhs.id.uuidString > rhs.id.uuidString
    }
}
