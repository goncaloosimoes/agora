import SwiftUI

struct TimerFooterView: View {
    let completedSessions: Int
    let focusTime: TimeInterval
    var onOpenHistory: (() -> Void)? = nil

    @State private var isHovering = false

    var body: some View {
        Group {
            if let onOpenHistory {
                Button(action: onOpenHistory) {
                    content
                }
                .buttonStyle(.plain)
                .onHover { hovering in
                    withAnimation(AgoraTheme.Motion.hover) {
                        isHovering = hovering
                    }
                }
                .help("View session history")
                .accessibilityHint("Opens completed focus session history")
            } else {
                content
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Today, \(completedSessions) focus sessions, \(TimeFormatter.compactDuration(focusTime)) focus time")
    }

    private var content: some View {
        HStack(spacing: 0) {
            stat(
                icon: "checkmark.circle",
                label: "Today",
                value: TimeFormatter.sessionCount(completedSessions)
            )

            divider

            stat(
                icon: "clock",
                label: "Focus time",
                value: TimeFormatter.compactDuration(focusTime)
            )

            if onOpenHistory != nil {
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(isHovering ? AgoraTheme.Colors.textSecondary : AgoraTheme.Colors.textTertiary)
                    .padding(.leading, 8)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background {
            RoundedRectangle(cornerRadius: AgoraTheme.Radius.md, style: .continuous)
                .fill(Color.white.opacity(isHovering ? 0.055 : 0.025))
                .overlay {
                    RoundedRectangle(cornerRadius: AgoraTheme.Radius.md, style: .continuous)
                        .strokeBorder(
                            Color.white.opacity(isHovering ? 0.11 : 0.055),
                            lineWidth: 1
                        )
                }
        }
    }

    private var divider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.07))
            .frame(width: 1, height: 24)
            .padding(.horizontal, 12)
    }

    private func stat(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(AgoraTheme.Colors.textTertiary)
                .frame(width: 16)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(AgoraTheme.Colors.textTertiary)

                Text(value)
                    .font(AgoraTheme.Typography.statValue)
                    .foregroundStyle(AgoraTheme.Colors.textPrimary)
                    .monospacedDigit()
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
