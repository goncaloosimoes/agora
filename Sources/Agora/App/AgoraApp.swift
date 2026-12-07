import SwiftUI

@main
struct AgoraApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    init() {
        UserDefaults.standard.register(defaults: [
            PreferenceKey.showsTimeInMenuBar: true,
            PreferenceKey.launchAtLogin: true,
            PreferenceKey.focusTheme: FocusTheme.green.rawValue,
            PreferenceKey.autoStartsNextSession: true,
            PreferenceKey.focusMinutes: 30,
            PreferenceKey.shortBreakMinutes: 5,
            PreferenceKey.longBreakMinutes: 20,
            PreferenceKey.sessionsPerCycle: 4
        ])
    }

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}
