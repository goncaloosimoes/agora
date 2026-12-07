import SwiftUI

struct SessionIndicator: View {
    let index: Int
    let completedCount: Int
    let totalCount: Int
    let accent: Color
    var ink: Color = AgoraTheme.Colors.accentInk

    private var isCompleted: Bool {
        index < completedCount
    }

    private var isCurrent: Bool {
        index == completedCount && completedCount < totalCount
    }

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    isCompleted
                        ? AnyShapeStyle(accent)
                        : AnyShapeStyle(Color.white.opacity(isCurrent ? 0.05 : 0.025))
                )

            Circle()
                .strokeBorder(
                    isCompleted
                        ? accent.opacity(0.9)
                        : (isCurrent ? accent.opacity(0.55) : Color.white.opacity(0.09)),
                    lineWidth: 1
                )

            if isCompleted {
                Image(systemName: "checkmark")
                    .font(.system(size: 8, weight: .bold))
                    .foregroundStyle(ink)
            } else if isCurrent {
                Circle()
                    .fill(accent)
                    .frame(width: 5, height: 5)
            } else {
                Text("\(index + 1)")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(AgoraTheme.Colors.textTertiary)
                    .monospacedDigit()
            }
        }
        .frame(width: 20, height: 20)
        .accessibilityLabel("Session \(index + 1)")
        .accessibilityValue(isCompleted ? "Completed" : (isCurrent ? "Current" : "Upcoming"))
    }
}
