import Foundation
import ServiceManagement

enum LaunchAtLoginService {
    static func setEnabled(_ isEnabled: Bool) {
        do {
            if isEnabled {
                if SMAppService.mainApp.status != .enabled {
                    try SMAppService.mainApp.register()
                }
            } else if SMAppService.mainApp.status == .enabled {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            NSLog("Agora: failed to update launch-at-login setting: %@", error.localizedDescription)
        }
    }

    static func syncWithPreference() {
        let isEnabled = UserDefaults.standard.object(forKey: PreferenceKey.launchAtLogin) as? Bool ?? true
        setEnabled(isEnabled)
    }
}
