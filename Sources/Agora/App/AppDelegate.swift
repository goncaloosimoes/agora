import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var timerViewModel: TimerViewModel?
    private var statusBarController: StatusBarPopoverController?
    private var sessionNotificationService: SessionNotificationService?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        NSApp.appearance = NSAppearance(named: .darkAqua)

        LaunchAtLoginService.syncWithPreference()

        let notificationService = SessionNotificationService()
        notificationService.requestAuthorization()
        self.sessionNotificationService = notificationService

        let viewModel = TimerViewModel(sessionNotifier: notificationService)
        self.timerViewModel = viewModel
        self.statusBarController = StatusBarPopoverController(viewModel: viewModel)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }
}
