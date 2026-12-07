import Foundation
import Observation

@MainActor
@Observable
final class TimerViewModel {
    private(set) var configuration: TimerConfiguration
    let historyStore: SessionHistoryStore
    private let sessionNotifier: any SessionNotifying

    private(set) var session: TimerSession = .focus
    private(set) var remainingSeconds: Int
    private(set) var isRunning = false
    private(set) var completedFocusSessionsInCycle = 0
    private(set) var referenceDate: Date

    @ObservationIgnored private let calendar: Calendar
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private var ticker: Timer?
    @ObservationIgnored private var endDate: Date?
    @ObservationIgnored private var sessionStartedAt: Date?
    @ObservationIgnored private var activeSessionDuration: TimeInterval?

    init(
        configuration: TimerConfiguration = .persisted(),
        historyStore: SessionHistoryStore = SessionHistoryStore(),
        sessionNotifier: any SessionNotifying,
        calendar: Calendar = .current,
        defaults: UserDefaults = .standard,
        now: @escaping () -> Date = Date.init
    ) {
        self.configuration = configuration
        self.historyStore = historyStore
        self.sessionNotifier = sessionNotifier
        self.calendar = calendar
        self.defaults = defaults
        self.now = now
        self.referenceDate = now()
        self.remainingSeconds = Int(configuration.focusDuration)
    }

    var completedFocusSessionsToday: Int {
        historyStore.completedSessionCount(on: referenceDate, calendar: calendar)
    }

    var focusTimeToday: TimeInterval {
        historyStore.focusTime(on: referenceDate, calendar: calendar)
    }

    var totalCompletedFocusSessions: Int {
        historyStore.totalCompletedSessions
    }

    var totalFocusTime: TimeInterval {
        historyStore.totalFocusTime
    }

    var dailyFocusSummaries: [DailyFocusSummary] {
        historyStore.dailySummaries(calendar: calendar)
    }

    var completedSessionsHistory: [CompletedFocusSession] {
        historyStore.sessions
    }

    var totalSeconds: Int {
        max(1, Int(configuration.duration(for: session)))
    }

    var progress: Double {
        min(max(Double(remainingSeconds) / Double(totalSeconds), 0), 1)
    }

    var phase: TimerPhase {
        if remainingSeconds <= 0 {
            return .finished
        }

        if isRunning {
            return .running
        }

        return remainingSeconds == totalSeconds ? .idle : .paused
    }

    var formattedRemaining: String {
        TimeFormatter.clock(remainingSeconds)
    }

    var projectedEndTime: String? {
        guard isRunning, let endDate, remainingSeconds > 0 else { return nil }
        return TimeFormatter.timeOfDay(for: endDate)
    }

    var cycleNumber: Int {
        min(completedFocusSessionsInCycle + 1, configuration.longBreakInterval)
    }

    var primaryActionTitle: String {
        switch phase {
        case .running:
            return "Pause"
        case .paused:
            return "Resume"
        case .finished:
            return session == .focus ? "Take a break" : "Back to focus"
        case .idle:
            return session == .focus ? "Start focus" : "Start break"
        }
    }

    var primaryActionIcon: String {
        switch phase {
        case .running:
            return "pause.fill"
        case .finished:
            return "arrow.right"
        case .idle, .paused:
            return "play.fill"
        }
    }

    var nextSession: TimerSession {
        switch session {
        case .focus:
            return completedFocusSessionsInCycle >= configuration.longBreakInterval ? .longBreak : .shortBreak
        case .shortBreak, .longBreak:
            return .focus
        }
    }

    func toggleTimer() {
        switch phase {
        case .running:
            pause()
        case .finished:
            advanceToNextSession()
        case .idle, .paused:
            start()
        }
    }

    func reset() {
        stopTicker()
        isRunning = false
        endDate = nil
        sessionStartedAt = nil
        activeSessionDuration = nil
        remainingSeconds = totalSeconds
    }

    func applyConfiguration(_ newConfiguration: TimerConfiguration) {
        guard newConfiguration != configuration else { return }

        let wasRunning = isRunning
        let wasPaused = !isRunning && remainingSeconds > 0 && remainingSeconds < totalSeconds

        configuration = newConfiguration

        if !wasRunning && !wasPaused {
            remainingSeconds = totalSeconds
            activeSessionDuration = nil
        } else if wasPaused && remainingSeconds > totalSeconds {
            remainingSeconds = totalSeconds
            activeSessionDuration = TimeInterval(totalSeconds)
        }

        completedFocusSessionsInCycle = min(
            completedFocusSessionsInCycle,
            newConfiguration.longBreakInterval
        )
    }

    func skip() {
        advanceToNextSession()
    }

    func refreshCurrentDate() {
        referenceDate = now()
    }

    func clearHistory() {
        historyStore.clearHistory()
    }

    private func start() {
        guard remainingSeconds > 0 else { return }

        let currentDate = now()
        referenceDate = currentDate
        if sessionStartedAt == nil {
            sessionStartedAt = currentDate
        }
        if activeSessionDuration == nil {
            activeSessionDuration = configuration.duration(for: session)
        }

        endDate = currentDate.addingTimeInterval(TimeInterval(remainingSeconds))
        isRunning = true
        scheduleTicker()
    }

    private func pause() {
        refreshRemaining()
        stopTicker()
        isRunning = false
        endDate = nil
    }

    private func advanceToNextSession() {
        let upNext = nextSession

        if session == .longBreak {
            completedFocusSessionsInCycle = 0
        }

        stopTicker()
        isRunning = false
        endDate = nil
        sessionStartedAt = nil
        activeSessionDuration = nil
        session = upNext
        remainingSeconds = totalSeconds
    }

    private func scheduleTicker() {
        stopTicker()

        let timer = Timer(timeInterval: 0.25, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.refreshRemaining()
            }
        }

        RunLoop.main.add(timer, forMode: .common)
        ticker = timer
    }

    private func stopTicker() {
        ticker?.invalidate()
        ticker = nil
    }

    func refreshRemaining() {
        guard let endDate else { return }

        let currentDate = now()
        referenceDate = currentDate
        let updatedRemaining = max(0, Int(ceil(endDate.timeIntervalSince(currentDate))))

        if updatedRemaining != remainingSeconds {
            remainingSeconds = updatedRemaining
        }

        if updatedRemaining == 0 {
            finishCurrentSession()
        }
    }

    private func finishCurrentSession() {
        let completionDate = now()
        referenceDate = completionDate
        stopTicker()
        isRunning = false
        endDate = nil
        sessionNotifier.notifySessionCompleted(session)

        switch session {
        case .focus:
            completedFocusSessionsInCycle = min(
                completedFocusSessionsInCycle + 1,
                configuration.longBreakInterval
            )
            let completedDuration = activeSessionDuration ?? configuration.duration(for: .focus)
            let recordedSession = CompletedFocusSession(
                startedAt: sessionStartedAt ?? completionDate.addingTimeInterval(-completedDuration),
                completedAt: completionDate,
                duration: completedDuration
            )
            historyStore.record(recordedSession)
        case .longBreak:
            completedFocusSessionsInCycle = 0
        case .shortBreak:
            break
        }

        sessionStartedAt = nil
        activeSessionDuration = nil

        guard defaults.bool(forKey: PreferenceKey.autoStartsNextSession) else {
            return
        }

        advanceToNextSession()
        start()
    }
}
