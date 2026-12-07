import Foundation

enum PreferenceKey {
    static let showsTimeInMenuBar = "menuBar.showsTime"
    static let launchAtLogin = "general.launchAtLogin"
    static let focusTheme = "appearance.focusTheme"
    static let autoStartsNextSession = "timer.autoStartsNextSession"
    static let focusMinutes = "timer.focusMinutes"
    static let shortBreakMinutes = "timer.shortBreakMinutes"
    static let longBreakMinutes = "timer.longBreakMinutes"
    static let sessionsPerCycle = "timer.sessionsPerCycle"
}
