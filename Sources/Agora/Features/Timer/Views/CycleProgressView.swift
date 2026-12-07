import SwiftUI

struct CycleProgressView: View {
    let completedCount: Int
    let totalCount: Int
    let cycleNumber: Int

    @Environment(\.focusThemePalette) private var palette

    var body: some View {
        GlassCard(padding: 12, cornerRadius: AgoraTheme.Radius.md) {
            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    Text("Focus cycle")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(AgoraTheme.Colors.textSecondary)

                    Spacer(minLength: 8)

                    Text("\(cycleNumber) of \(totalCount)")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(AgoraTheme.Colors.textTertiary)
                        .monospacedDigit()
                }

                if totalCount <= 6 {
                    HStack(spacing: 0) {
                        ForEach(0..<totalCount, id: \.self) { index in
                            SessionIndicator(
                                index: index,
                                completedCount: completedCount,
                                totalCount: totalCount,
                                accent: palette.accent,
                                ink: palette.accentInk
                            )

                            if index < totalCount - 1 {
                                Rectangle()
                                    .fill(
                                        index < completedCount
                                            ? palette.accent.opacity(0.45)
                                            : Color.white.opacity(0.08)
                                    )
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 1.5)
                                    .padding(.horizontal, 6)
                            }
                        }
                    }
                } else {
                    HStack(spacing: 4) {
                        ForEach(0..<totalCount, id: \.self) { index in
                            let isCompleted = index < completedCount
                            let isCurrent = index == completedCount && completedCount < totalCount

                            Capsule(style: .continuous)
                                .fill(
                                    isCompleted
                                        ? palette.accent
                                        : (isCurrent ? palette.accent.opacity(0.35) : Color.white.opacity(0.08))
                                )
                                .frame(height: 6)
                        }
                    }
                    .padding(.vertical, 6)
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Focus cycle")
        .accessibilityValue("\(completedCount) of \(totalCount) focus sessions completed")
    }
}
