import Foundation

enum TimerPhase: Equatable, Sendable {
    case idle
    case running
    case paused
    case finished

    var label: String {
        switch self {
        case .idle:
            return "Ready"
        case .running:
            return "In progress"
        case .paused:
            return "Paused"
        case .finished:
            return "Session complete"
        }
    }
}
