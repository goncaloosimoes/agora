import Foundation

enum TimeFormatter {
    static func clock(_ seconds: Int) -> String {
        let clamped = max(0, seconds)
        let minutes = clamped / 60
        let secondsRemainder = clamped % 60
        return String(format: "%02d:%02d", minutes, secondsRemainder)
    }

    static func compactDuration(_ seconds: TimeInterval) -> String {
        let totalMinutes = max(0, Int(seconds) / 60)
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60

        if hours == 0 {
            return "\(minutes)m"
        }

        if minutes == 0 {
            return "\(hours)h"
        }

        return "\(hours)h \(minutes)m"
    }

    static func sessionCount(_ count: Int) -> String {
        "\(count) \(count == 1 ? "session" : "sessions")"
    }

    static func dayLabel(
        for date: Date,
        relativeTo referenceDate: Date = Date(),
        calendar: Calendar = .current
    ) -> String {
        if calendar.isDate(date, inSameDayAs: referenceDate) {
            return "Today"
        }

        if let yesterday = calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: referenceDate)),
           calendar.isDate(date, inSameDayAs: yesterday) {
            return "Yesterday"
        }

        let sameYear = calendar.component(.year, from: date) == calendar.component(.year, from: referenceDate)
        let formatStyle: Date.FormatStyle = sameYear
            ? .dateTime.weekday(.abbreviated).month(.abbreviated).day()
            : .dateTime.month(.abbreviated).day().year()
        return date.formatted(formatStyle)
    }

    static func timeOfDay(for date: Date) -> String {
        date.formatted(date: .omitted, time: .shortened)
    }
}
