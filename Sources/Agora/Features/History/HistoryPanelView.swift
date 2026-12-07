import SwiftUI

struct HistoryPanelView: View {
    let viewModel: TimerViewModel
    let onClose: () -> Void

    @Environment(\.focusThemePalette) private var palette
    @State private var selectedDay: Date?
    @State private var showsAllSessions = false
    @State private var isConfirmingClear = false

    private var summaries: [DailyFocusSummary] {
        viewModel.dailyFocusSummaries
    }

    private var maxDailyDuration: TimeInterval {
        max(1, summaries.map(\.totalDuration).max() ?? 1)
    }

    private var visibleSessions: [CompletedFocusSession] {
        if let selectedDay,
           let summary = summaries.first(where: { $0.date == selectedDay }) {
            return summary.sessions
        }

        let allSessions = viewModel.completedSessionsHistory
        if showsAllSessions || allSessions.count <= 20 {
            return allSessions
        }

        return Array(allSessions.prefix(20))
    }

    private var hasTruncatedSessions: Bool {
        selectedDay == nil && !showsAllSessions && viewModel.completedSessionsHistory.count > 20
    }

    var body: some View {
        VStack(spacing: 14) {
            header

            ScrollView(.vertical) {
                VStack(alignment: .leading, spacing: 14) {
                    if viewModel.completedSessionsHistory.isEmpty {
                        emptyStateCard
                    } else {
                        overviewCard
                        dailyBreakdownCard
                        sessionLogCard
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, 2)
            }

            footer
        }
        .padding(.horizontal, 18)
        .padding(.top, 15)
        .padding(.bottom, 16)
        .frame(width: 360, height: 478)
        .onDisappear {
            isConfirmingClear = false
        }
    }

    private var header: some View {
        HStack(spacing: 10) {
            HeaderIconButton(
                systemImage: "chevron.left",
                help: "Back to timer",
                accessibilityLabel: "Back to timer",
                action: onClose
            )

            VStack(alignment: .leading, spacing: 2) {
                Text("History")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(AgoraTheme.Colors.textPrimary)

                Text("Completed focus sessions.")
                    .font(.system(size: 10.5))
                    .foregroundStyle(AgoraTheme.Colors.textTertiary)
            }

            Spacer(minLength: 8)

            BrandMark(size: 23)
        }
        .frame(height: 34)
    }

    private var emptyStateCard: some View {
        GlassCard(padding: 18, cornerRadius: AgoraTheme.Radius.lg) {
            VStack(spacing: 10) {
                Image(systemName: "clock.arrow.circlepath")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(palette.accent)
                    .frame(width: 36, height: 36)
                    .background {
                        RoundedRectangle(cornerRadius: 11, style: .continuous)
                            .fill(palette.accent.opacity(0.15))
                            .overlay {
                                RoundedRectangle(cornerRadius: 11, style: .continuous)
                                    .strokeBorder(palette.accent.opacity(0.16), lineWidth: 1)
                            }
                    }

                Text("No focus sessions yet")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(AgoraTheme.Colors.textPrimary)

                Text("Finish a focus session to record daily totals and view your history here.")
                    .font(.system(size: 11))
                    .foregroundStyle(AgoraTheme.Colors.textTertiary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
        }
    }

    private var overviewCard: some View {
        GlassCard(padding: 14, cornerRadius: AgoraTheme.Radius.lg) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    sectionLabel("TOTAL FOCUS")

                    Spacer(minLength: 8)

                    Text("\(summaries.count) \(summaries.count == 1 ? "day" : "days")")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(AgoraTheme.Colors.textSecondary)
                        .monospacedDigit()
                }

                HStack(spacing: 0) {
                    metric(
                        icon: "clock",
                        label: "TOTAL TIME",
                        value: TimeFormatter.compactDuration(viewModel.totalFocusTime)
                    )

                    Rectangle()
                        .fill(Color.white.opacity(0.065))
                        .frame(width: 1, height: 26)
                        .padding(.horizontal, 12)

                    metric(
                        icon: "checkmark.circle",
                        label: "COMPLETED",
                        value: TimeFormatter.sessionCount(viewModel.totalCompletedFocusSessions)
                    )
                }

                Rectangle()
                    .fill(Color.white.opacity(0.06))
                    .frame(height: 1)

                HStack(spacing: 6) {
                    Circle()
                        .fill(palette.accent)
                        .frame(width: 4, height: 4)

                    Text("Today:")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(AgoraTheme.Colors.textSecondary)

                    Text("\(TimeFormatter.sessionCount(viewModel.completedFocusSessionsToday)) · \(TimeFormatter.compactDuration(viewModel.focusTimeToday))")
                        .font(.system(size: 10.5, weight: .semibold))
                        .foregroundStyle(AgoraTheme.Colors.textPrimary)
                        .monospacedDigit()

                    Spacer(minLength: 0)
                }
            }
        }
    }

    private var dailyBreakdownCard: some View {
        GlassCard(padding: 14, cornerRadius: AgoraTheme.Radius.lg) {
            VStack(alignment: .leading, spacing: 11) {
                HStack(spacing: 8) {
                    sectionLabel("DAILY SESSIONS")

                    Spacer(minLength: 8)

                    if selectedDay != nil {
                        Button("Show all") {
                            selectedDay = nil
                        }
                        .buttonStyle(.plain)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(palette.accent)
                    }
                }

                VStack(spacing: 9) {
                    ForEach(summaries) { summary in
                        dailySummaryRow(summary)
                    }
                }
            }
        }
    }

    private var sessionLogCard: some View {
        GlassCard(padding: 14, cornerRadius: AgoraTheme.Radius.lg) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    sectionLabel(sessionLogTitle)

                    Spacer(minLength: 8)

                    Text("\(visibleSessions.count)")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(AgoraTheme.Colors.textSecondary)
                        .monospacedDigit()
                }

                VStack(spacing: 8) {
                    ForEach(visibleSessions) { session in
                        sessionRow(session)
                    }
                }

                if hasTruncatedSessions {
                    Button {
                        showsAllSessions = true
                    } label: {
                        Text("Show all \(viewModel.completedSessionsHistory.count) sessions")
                            .font(.system(size: 10.5, weight: .medium))
                            .foregroundStyle(palette.accent)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.top, 2)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var sessionLogTitle: String {
        if let selectedDay {
            let dayText = TimeFormatter.dayLabel(for: selectedDay, relativeTo: viewModel.referenceDate)
            return "SESSIONS · \(dayText.uppercased())"
        }

        return "SESSION LOG"
    }

    private var footer: some View {
        HStack(spacing: 8) {
            Text("\(TimeFormatter.sessionCount(viewModel.totalCompletedFocusSessions)) stored")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(AgoraTheme.Colors.textTertiary)
                .monospacedDigit()

            Spacer()

            if !viewModel.completedSessionsHistory.isEmpty {
                if isConfirmingClear {
                    HStack(spacing: 10) {
                        Button("Cancel") {
                            isConfirmingClear = false
                        }
                        .buttonStyle(.plain)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(AgoraTheme.Colors.textSecondary)

                        Button("Confirm clear") {
                            viewModel.clearHistory()
                            selectedDay = nil
                            showsAllSessions = false
                            isConfirmingClear = false
                        }
                        .buttonStyle(.plain)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(palette.accent)
                    }
                } else {
                    Button("Clear history") {
                        isConfirmingClear = true
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(AgoraTheme.Colors.textTertiary)
                }
            }
        }
        .padding(.horizontal, 3)
    }

    private func metric(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 9) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(palette.accent)
                .frame(width: 15)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(AgoraTheme.Typography.overline)
                    .tracking(1.05)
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

    private func dailySummaryRow(_ summary: DailyFocusSummary) -> some View {
        let isSelected = selectedDay == summary.date
        let fillFraction = min(max(summary.totalDuration / maxDailyDuration, 0.06), 1)
        let dayText = TimeFormatter.dayLabel(for: summary.date, relativeTo: viewModel.referenceDate)

        return Button {
            selectedDay = isSelected ? nil : summary.date
        } label: {
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 8) {
                    Text(dayText)
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(isSelected ? palette.accent : AgoraTheme.Colors.textPrimary)

                    Spacer(minLength: 8)

                    Text(TimeFormatter.sessionCount(summary.sessionCount))
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(AgoraTheme.Colors.textSecondary)
                        .monospacedDigit()

                    Text("·")
                        .font(.system(size: 10.5))
                        .foregroundStyle(AgoraTheme.Colors.textTertiary)

                    Text(TimeFormatter.compactDuration(summary.totalDuration))
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(AgoraTheme.Colors.textPrimary)
                        .monospacedDigit()
                }

                GeometryReader { proxy in
                    ZStack(alignment: .leading) {
                        Capsule(style: .continuous)
                            .fill(Color.white.opacity(0.06))

                        Capsule(style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [palette.accent, palette.accentBright],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: max(6, proxy.size.width * fillFraction))
                    }
                }
                .frame(height: 4)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(isSelected ? palette.accent.opacity(0.11) : Color.white.opacity(0.02))
                    .overlay {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .strokeBorder(
                                isSelected ? palette.accent.opacity(0.32) : Color.clear,
                                lineWidth: 1
                            )
                    }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(dayText), \(TimeFormatter.sessionCount(summary.sessionCount)), \(TimeFormatter.compactDuration(summary.totalDuration))")
    }

    private func sessionRow(_ session: CompletedFocusSession) -> some View {
        HStack(spacing: 9) {
            Circle()
                .fill(palette.accent)
                .frame(width: 5, height: 5)

            if selectedDay == nil {
                Text(TimeFormatter.dayLabel(for: session.completedAt, relativeTo: viewModel.referenceDate))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(AgoraTheme.Colors.textPrimary)

                Text(TimeFormatter.timeOfDay(for: session.completedAt))
                    .font(.system(size: 10.5))
                    .foregroundStyle(AgoraTheme.Colors.textTertiary)
                    .monospacedDigit()
            } else {
                Text(TimeFormatter.timeOfDay(for: session.completedAt))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(AgoraTheme.Colors.textPrimary)
                    .monospacedDigit()
            }

            Spacer(minLength: 8)

            Text(TimeFormatter.compactDuration(session.duration))
                .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                .foregroundStyle(AgoraTheme.Colors.textSecondary)
                .monospacedDigit()
                .padding(.horizontal, 7)
                .padding(.vertical, 2)
                .background {
                    Capsule(style: .continuous)
                        .fill(Color.white.opacity(0.05))
                }
        }
        .accessibilityElement(children: .combine)
    }

    private func sectionLabel(_ title: String) -> some View {
        Text(title)
            .font(AgoraTheme.Typography.overline)
            .tracking(1.25)
            .foregroundStyle(AgoraTheme.Colors.textTertiary)
    }
}
