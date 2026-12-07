import SwiftUI

struct TimerDisplay: View {
    let session: TimerSession
    let remaining: String
    let phaseLabel: String
    let projectedEndTime: String?
    let isRunning: Bool
    let progress: Double

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.focusThemePalette) private var palette

    private var accent: Color {
        session.accentColor(in: palette)
    }

    private var statusText: String {
        if let projectedEndTime {
            return "Ends at \(projectedEndTime)"
        }

        return phaseLabel
    }

    var body: some View {
        ZStack {
            TickRing(progress: progress, diameter: 212, accent: accent)

            CircularProgressView(
                progress: progress,
                accent: accent,
                highlight: session.accentHighlight(in: palette)
            )
            .frame(width: 188, height: 188)

            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.white.opacity(0.03),
                            accent.opacity(isRunning ? 0.03 : 0.012),
                            .clear
                        ],
                        center: .center,
                        startRadius: 4,
                        endRadius: 92
                    )
                )
                .frame(width: 168, height: 168)

            VStack(spacing: 4) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(isRunning ? accent : accent.opacity(0.55))
                        .frame(width: 5, height: 5)

                    Text(session.title)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(accent)
                }

                Text(remaining)
                    .font(AgoraTheme.Typography.timer)
                    .monospacedDigit()
                    .foregroundStyle(AgoraTheme.Colors.textPrimary)
                    .contentTransition(.numericText(countsDown: true))
                    .animation(reduceMotion ? nil : AgoraTheme.Motion.digits, value: remaining)
                    .accessibilityLabel("\(session.title), \(remaining) remaining")

                Text(statusText)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(isRunning ? AgoraTheme.Colors.textSecondary : AgoraTheme.Colors.textTertiary)
                    .monospacedDigit()
            }
        }
        .frame(width: 214, height: 214)
        .animation(reduceMotion ? nil : AgoraTheme.Motion.mode, value: session)
        .accessibilityElement(children: .combine)
    }
}
