import Foundation

enum TimerSession: String, CaseIterable, Identifiable, Sendable {
    case focus
    case shortBreak
    case longBreak

    var id: String { rawValue }

    var title: String {
        switch self {
        case .focus:
            return "Focus"
        case .shortBreak:
            return "Short break"
        case .longBreak:
            return "Long break"
        }
    }

    var headerTitle: String {
        "\(title) session"
    }

    var badgeTitle: String {
        switch self {
        case .focus:
            return "FOCUS"
        case .shortBreak:
            return "SHORT BREAK"
        case .longBreak:
            return "LONG BREAK"
        }
    }

    var defaultDuration: TimeInterval {
        switch self {
        case .focus:
            return 25 * 60
        case .shortBreak:
            return 5 * 60
        case .longBreak:
            return 15 * 60
        }
    }
}
