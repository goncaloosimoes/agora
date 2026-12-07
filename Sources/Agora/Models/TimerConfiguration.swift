import Foundation

struct TimerConfiguration: Equatable, Sendable {
    var focusDuration: TimeInterval = 25 * 60
    var shortBreakDuration: TimeInterval = 5 * 60
    var longBreakDuration: TimeInterval = 15 * 60
    var longBreakInterval: Int = 4

    static let standard = TimerConfiguration()

    static let focusMinutesRange = 1...120
    static let shortBreakMinutesRange = 1...60
    static let longBreakMinutesRange = 1...60
    static let sessionsPerCycleRange = 1...12

    static func persisted(defaults: UserDefaults = .standard) -> TimerConfiguration {
        let focusMinutes = storedMinutes(
            forKey: PreferenceKey.focusMinutes,
            fallback: 25,
            range: focusMinutesRange,
            defaults: defaults
        )
        let shortBreakMinutes = storedMinutes(
            forKey: PreferenceKey.shortBreakMinutes,
            fallback: 5,
            range: shortBreakMinutesRange,
            defaults: defaults
        )
        let longBreakMinutes = storedMinutes(
            forKey: PreferenceKey.longBreakMinutes,
            fallback: 15,
            range: longBreakMinutesRange,
            defaults: defaults
        )
        let sessionsPerCycle = storedMinutes(
            forKey: PreferenceKey.sessionsPerCycle,
            fallback: 4,
            range: sessionsPerCycleRange,
            defaults: defaults
        )

        return TimerConfiguration(
            focusDuration: TimeInterval(focusMinutes * 60),
            shortBreakDuration: TimeInterval(shortBreakMinutes * 60),
            longBreakDuration: TimeInterval(longBreakMinutes * 60),
            longBreakInterval: sessionsPerCycle
        )
    }

    func duration(for session: TimerSession) -> TimeInterval {
        switch session {
        case .focus:
            return focusDuration
        case .shortBreak:
            return shortBreakDuration
        case .longBreak:
            return longBreakDuration
        }
    }

    private static func storedMinutes(
        forKey key: String,
        fallback: Int,
        range: ClosedRange<Int>,
        defaults: UserDefaults
    ) -> Int {
        let storedValue = defaults.integer(forKey: key)
        let resolvedValue = storedValue == 0 ? fallback : storedValue
        return min(max(resolvedValue, range.lowerBound), range.upperBound)
    }
}
