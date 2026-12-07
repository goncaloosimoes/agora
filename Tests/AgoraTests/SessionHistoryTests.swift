import Foundation
import Testing
@testable import Agora

@MainActor
struct SessionHistoryTests {
    @MainActor
    private final class RecordingSessionNotifier: SessionNotifying {
        private(set) var completedSessions: [TimerSession] = []

        func notifySessionCompleted(_ session: TimerSession) {
            completedSessions.append(session)
        }
    }

    private var fixedCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }

    private func makeDate(year: Int, month: Int, day: Int, hour: Int, minute: Int = 0) -> Date {
        let components = DateComponents(
            timeZone: fixedCalendar.timeZone,
            year: year,
            month: month,
            day: day,
            hour: hour,
            minute: minute
        )
        return fixedCalendar.date(from: components)!
    }

    private func makeTempStorageURL() -> URL {
        FileManager.default.temporaryDirectory
            .appendingPathComponent("AgoraTests-\(UUID().uuidString)", isDirectory: true)
            .appendingPathComponent("session-history.json", isDirectory: false)
    }

    @Test func persistsAndReloadsCompletedSessions() throws {
        let storageURL = makeTempStorageURL()
        defer { try? FileManager.default.removeItem(at: storageURL.deletingLastPathComponent()) }

        let firstDate = makeDate(year: 2026, month: 12, day: 6, hour: 10, minute: 25)
        let secondDate = makeDate(year: 2026, month: 12, day: 7, hour: 9, minute: 30)

        let store = SessionHistoryStore(storageURL: storageURL)
        store.record(CompletedFocusSession(completedAt: firstDate, duration: 25 * 60))
        store.record(CompletedFocusSession(completedAt: secondDate, duration: 45 * 60))

        let reloadedStore = SessionHistoryStore(storageURL: storageURL)
        #expect(reloadedStore.totalCompletedSessions == 2)
        #expect(reloadedStore.totalFocusTime == 70 * 60)
        #expect(reloadedStore.sessions.map(\.completedAt) == [secondDate, firstDate])
        #expect(reloadedStore.sessions.first?.startedAt == secondDate.addingTimeInterval(-45 * 60))
    }

    @Test func calculatesDailyAndTotalFocusMetrics() throws {
        let storageURL = makeTempStorageURL()
        defer { try? FileManager.default.removeItem(at: storageURL.deletingLastPathComponent()) }

        let dayOneMorning = makeDate(year: 2026, month: 12, day: 5, hour: 9, minute: 0)
        let dayOneEvening = makeDate(year: 2026, month: 12, day: 5, hour: 18, minute: 0)
        let dayTwo = makeDate(year: 2026, month: 12, day: 7, hour: 11, minute: 0)

        let store = SessionHistoryStore(storageURL: storageURL)
        store.record(CompletedFocusSession(completedAt: dayOneMorning, duration: 25 * 60))
        store.record(CompletedFocusSession(completedAt: dayOneEvening, duration: 30 * 60))
        store.record(CompletedFocusSession(completedAt: dayTwo, duration: 50 * 60))

        #expect(store.completedSessionCount(on: dayOneMorning, calendar: fixedCalendar) == 2)
        #expect(store.focusTime(on: dayOneMorning, calendar: fixedCalendar) == 55 * 60)
        #expect(store.completedSessionCount(on: dayTwo, calendar: fixedCalendar) == 1)
        #expect(store.focusTime(on: dayTwo, calendar: fixedCalendar) == 50 * 60)
        #expect(store.totalCompletedSessions == 3)
        #expect(store.totalFocusTime == 105 * 60)

        let summaries = store.dailySummaries(calendar: fixedCalendar)
        #expect(summaries.count == 2)
        #expect(summaries[0].date == fixedCalendar.startOfDay(for: dayTwo))
        #expect(summaries[0].sessionCount == 1)
        #expect(summaries[0].totalDuration == 50 * 60)
        #expect(summaries[1].date == fixedCalendar.startOfDay(for: dayOneMorning))
        #expect(summaries[1].sessionCount == 2)
        #expect(summaries[1].totalDuration == 55 * 60)
    }

    @Test func handlesCorruptStorageAndClearsHistory() throws {
        let storageURL = makeTempStorageURL()
        defer { try? FileManager.default.removeItem(at: storageURL.deletingLastPathComponent()) }

        try FileManager.default.createDirectory(
            at: storageURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try Data("not-json".utf8).write(to: storageURL)

        let store = SessionHistoryStore(storageURL: storageURL)
        #expect(store.sessions.isEmpty)

        store.record(CompletedFocusSession(completedAt: makeDate(year: 2026, month: 12, day: 7, hour: 12), duration: 1500))
        #expect(store.totalCompletedSessions == 1)

        store.clearHistory()
        #expect(store.sessions.isEmpty)
        #expect(store.totalFocusTime == 0)

        let reloaded = SessionHistoryStore(storageURL: storageURL)
        #expect(reloaded.sessions.isEmpty)
    }

    @Test func timerViewModelTracksFocusCompletionAndMidnightRollover() throws {
        let storageURL = makeTempStorageURL()
        defer { try? FileManager.default.removeItem(at: storageURL.deletingLastPathComponent()) }

        let defaultsSuite = "AgoraTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: defaultsSuite)!
        defer { defaults.removePersistentDomain(forName: defaultsSuite) }
        defaults.set(false, forKey: PreferenceKey.autoStartsNextSession)

        var currentDate = makeDate(year: 2026, month: 12, day: 6, hour: 23, minute: 30)
        let store = SessionHistoryStore(storageURL: storageURL)
        let notifier = RecordingSessionNotifier()
        let configuration = TimerConfiguration(
            focusDuration: 25 * 60,
            shortBreakDuration: 5 * 60,
            longBreakDuration: 15 * 60,
            longBreakInterval: 4
        )

        let viewModel = TimerViewModel(
            configuration: configuration,
            historyStore: store,
            sessionNotifier: notifier,
            calendar: fixedCalendar,
            defaults: defaults,
            now: { currentDate }
        )

        viewModel.toggleTimer()
        currentDate = currentDate.addingTimeInterval(25 * 60)
        viewModel.refreshRemaining()

        #expect(viewModel.phase == .finished)
        #expect(viewModel.completedFocusSessionsToday == 1)
        #expect(viewModel.focusTimeToday == 25 * 60)
        #expect(viewModel.totalCompletedFocusSessions == 1)
        #expect(viewModel.totalFocusTime == 25 * 60)

        // Advance to next session (short break) and complete it: should NOT record focus session
        viewModel.toggleTimer()
        #expect(viewModel.session == .shortBreak)
        viewModel.toggleTimer()
        currentDate = currentDate.addingTimeInterval(5 * 60)
        viewModel.refreshRemaining()

        #expect(viewModel.totalCompletedFocusSessions == 1)

        // Advance into the next day and verify daily rollover while preserving total history
        currentDate = makeDate(year: 2026, month: 12, day: 7, hour: 8, minute: 0)
        viewModel.refreshCurrentDate()

        #expect(viewModel.completedFocusSessionsToday == 0)
        #expect(viewModel.focusTimeToday == 0)
        #expect(viewModel.totalCompletedFocusSessions == 1)
        #expect(viewModel.totalFocusTime == 25 * 60)
        #expect(viewModel.dailyFocusSummaries.count == 1)
    }

    @Test func skipAndResetDoNotRecordCompletedFocusSessions() {
        let storageURL = makeTempStorageURL()
        defer { try? FileManager.default.removeItem(at: storageURL.deletingLastPathComponent()) }

        let defaultsSuite = "AgoraTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: defaultsSuite)!
        defer { defaults.removePersistentDomain(forName: defaultsSuite) }

        let currentDate = makeDate(year: 2026, month: 12, day: 7, hour: 10, minute: 0)
        let store = SessionHistoryStore(storageURL: storageURL)
        let notifier = RecordingSessionNotifier()
        let viewModel = TimerViewModel(
            configuration: .standard,
            historyStore: store,
            sessionNotifier: notifier,
            calendar: fixedCalendar,
            defaults: defaults,
            now: { currentDate }
        )

        #expect(viewModel.projectedEndTime == nil)
        viewModel.toggleTimer()
        #expect(viewModel.projectedEndTime != nil)
        viewModel.reset()
        #expect(viewModel.projectedEndTime == nil)
        viewModel.skip()

        #expect(viewModel.completedFocusSessionsToday == 0)
        #expect(viewModel.totalCompletedFocusSessions == 0)
        #expect(viewModel.totalFocusTime == 0)
        #expect(notifier.completedSessions.isEmpty)
    }

    @Test func timeFormatterFormatsRelativeDayLabels() {
        let reference = makeDate(year: 2026, month: 12, day: 7, hour: 14, minute: 0)
        let today = makeDate(year: 2026, month: 12, day: 7, hour: 8, minute: 30)
        let yesterday = makeDate(year: 2026, month: 12, day: 6, hour: 21, minute: 15)
        let earlier = makeDate(year: 2026, month: 12, day: 1, hour: 12, minute: 0)

        #expect(TimeFormatter.dayLabel(for: today, relativeTo: reference, calendar: fixedCalendar) == "Today")
        #expect(TimeFormatter.dayLabel(for: yesterday, relativeTo: reference, calendar: fixedCalendar) == "Yesterday")
        #expect(TimeFormatter.dayLabel(for: earlier, relativeTo: reference, calendar: fixedCalendar) != "Today")
        #expect(TimeFormatter.dayLabel(for: earlier, relativeTo: reference, calendar: fixedCalendar) != "Yesterday")
    }

    @Test func autoStartRecordsFocusSessionOnceAndStartsBreak() {
        let storageURL = makeTempStorageURL()
        defer { try? FileManager.default.removeItem(at: storageURL.deletingLastPathComponent()) }

        let defaultsSuite = "AgoraTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: defaultsSuite)!
        defer { defaults.removePersistentDomain(forName: defaultsSuite) }
        defaults.set(true, forKey: PreferenceKey.autoStartsNextSession)

        var currentDate = makeDate(year: 2026, month: 12, day: 7, hour: 14, minute: 0)
        let store = SessionHistoryStore(storageURL: storageURL)
        let notifier = RecordingSessionNotifier()
        let viewModel = TimerViewModel(
            configuration: .standard,
            historyStore: store,
            sessionNotifier: notifier,
            calendar: fixedCalendar,
            defaults: defaults,
            now: { currentDate }
        )

        viewModel.toggleTimer()
        currentDate = currentDate.addingTimeInterval(25 * 60)
        viewModel.refreshRemaining()

        #expect(viewModel.session == .shortBreak)
        #expect(viewModel.phase == .running)
        #expect(viewModel.completedFocusSessionsToday == 1)
        #expect(viewModel.focusTimeToday == 25 * 60)
        #expect(viewModel.totalCompletedFocusSessions == 1)
        #expect(notifier.completedSessions == [.focus])
    }

    @Test func notifiesWhenFocusAndBreakSessionsComplete() {
        let defaultsSuite = "AgoraTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: defaultsSuite)!
        defer { defaults.removePersistentDomain(forName: defaultsSuite) }
        defaults.set(false, forKey: PreferenceKey.autoStartsNextSession)

        var currentDate = makeDate(year: 2026, month: 12, day: 7, hour: 14, minute: 0)
        let notifier = RecordingSessionNotifier()
        let viewModel = TimerViewModel(
            configuration: TimerConfiguration(
                focusDuration: 60,
                shortBreakDuration: 30,
                longBreakDuration: 45,
                longBreakInterval: 2
            ),
            sessionNotifier: notifier,
            defaults: defaults,
            now: { currentDate }
        )

        viewModel.toggleTimer()
        currentDate = currentDate.addingTimeInterval(60)
        viewModel.refreshRemaining()
        viewModel.toggleTimer()
        viewModel.toggleTimer()
        currentDate = currentDate.addingTimeInterval(30)
        viewModel.refreshRemaining()
        viewModel.toggleTimer()
        viewModel.toggleTimer()
        currentDate = currentDate.addingTimeInterval(60)
        viewModel.refreshRemaining()
        #expect(viewModel.session == .longBreak)
        viewModel.toggleTimer()
        viewModel.toggleTimer()
        currentDate = currentDate.addingTimeInterval(45)
        viewModel.refreshRemaining()

        #expect(notifier.completedSessions == [.focus, .shortBreak, .focus, .longBreak])
    }

    @Test func recordsStartedDurationWhenConfigChangesMidSession() {
        let storageURL = makeTempStorageURL()
        defer { try? FileManager.default.removeItem(at: storageURL.deletingLastPathComponent()) }

        let defaultsSuite = "AgoraTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: defaultsSuite)!
        defer { defaults.removePersistentDomain(forName: defaultsSuite) }
        defaults.set(false, forKey: PreferenceKey.autoStartsNextSession)

        var currentDate = makeDate(year: 2026, month: 12, day: 7, hour: 15, minute: 0)
        let store = SessionHistoryStore(storageURL: storageURL)
        let notifier = RecordingSessionNotifier()
        let viewModel = TimerViewModel(
            configuration: .standard,
            historyStore: store,
            sessionNotifier: notifier,
            calendar: fixedCalendar,
            defaults: defaults,
            now: { currentDate }
        )

        viewModel.toggleTimer()
        viewModel.applyConfiguration(
            TimerConfiguration(
                focusDuration: 10 * 60,
                shortBreakDuration: 5 * 60,
                longBreakDuration: 15 * 60,
                longBreakInterval: 4
            )
        )
        currentDate = currentDate.addingTimeInterval(25 * 60)
        viewModel.refreshRemaining()

        #expect(viewModel.totalCompletedFocusSessions == 1)
        #expect(viewModel.totalFocusTime == 25 * 60)
    }
}
