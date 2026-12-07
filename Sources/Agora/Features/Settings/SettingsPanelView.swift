import SwiftUI

struct SettingsPanelView: View {
    let onClose: () -> Void
    let onConfigurationChange: (TimerConfiguration) -> Void

    @AppStorage(PreferenceKey.showsTimeInMenuBar) private var showsTimeInMenuBar = true
    @AppStorage(PreferenceKey.launchAtLogin) private var launchAtLogin = true
    @AppStorage(PreferenceKey.focusTheme) private var themeRawValue = FocusTheme.coral.rawValue
    @AppStorage(PreferenceKey.autoStartsNextSession) private var autoStartsNextSession = false
    @AppStorage(PreferenceKey.focusMinutes) private var focusMinutes = 25
    @AppStorage(PreferenceKey.shortBreakMinutes) private var shortBreakMinutes = 5
    @AppStorage(PreferenceKey.longBreakMinutes) private var longBreakMinutes = 15
    @AppStorage(PreferenceKey.sessionsPerCycle) private var sessionsPerCycle = 4

    private var selectedTheme: FocusTheme {
        FocusTheme(rawValue: themeRawValue) ?? .coral
    }

    private var palette: FocusThemePalette {
        selectedTheme.palette
    }

    private var draftConfiguration: TimerConfiguration {
        TimerConfiguration(
            focusDuration: TimeInterval(focusMinutes * 60),
            shortBreakDuration: TimeInterval(shortBreakMinutes * 60),
            longBreakDuration: TimeInterval(longBreakMinutes * 60),
            longBreakInterval: sessionsPerCycle
        )
    }

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.1.0"
    }

    var body: some View {
        VStack(spacing: 14) {
            header

            ScrollView(.vertical) {
                VStack(alignment: .leading, spacing: 14) {
                    timerCard
                    autoStartCard
                    startupCard
                    menuBarCard
                    appearanceCard
                    privacyRow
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
        .onChange(of: draftConfiguration) { _, newValue in
            onConfigurationChange(newValue)
        }
        .onChange(of: launchAtLogin) { _, isEnabled in
            LaunchAtLoginService.setEnabled(isEnabled)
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
                Text("Preferences")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(AgoraTheme.Colors.textPrimary)

                Text("A quieter way to focus.")
                    .font(.system(size: 10.5))
                    .foregroundStyle(AgoraTheme.Colors.textTertiary)
            }

            Spacer(minLength: 8)

            BrandMark(size: 23)
        }
        .frame(height: 34)
    }

    private var timerCard: some View {
        GlassCard(padding: 14, cornerRadius: AgoraTheme.Radius.lg) {
            VStack(alignment: .leading, spacing: 12) {
                sectionLabel("TIMER")

                durationRow(
                    icon: "scope",
                    title: "Focus",
                    value: $focusMinutes,
                    range: TimerConfiguration.focusMinutesRange,
                    unit: "min"
                )

                durationRow(
                    icon: "cup.and.saucer.fill",
                    title: "Short break",
                    value: $shortBreakMinutes,
                    range: TimerConfiguration.shortBreakMinutesRange,
                    unit: "min"
                )

                durationRow(
                    icon: "moon.stars.fill",
                    title: "Long break",
                    value: $longBreakMinutes,
                    range: TimerConfiguration.longBreakMinutesRange,
                    unit: "min"
                )

                durationRow(
                    icon: "repeat",
                    title: "Sessions per cycle",
                    value: $sessionsPerCycle,
                    range: TimerConfiguration.sessionsPerCycleRange,
                    unit: nil
                )
            }
        }
    }

    private var autoStartCard: some View {
        settingCard(
            section: "SESSIONS",
            icon: "arrow.triangle.2.circlepath",
            title: "Auto-start next session",
            description: "Automatically alternate between focus and break when a session ends.",
            isOn: $autoStartsNextSession,
            accessibilityLabel: "Automatically start the next session"
        )
    }

    private var startupCard: some View {
        settingCard(
            section: "GENERAL",
            icon: "power",
            title: "Launch at login",
            description: "Open Agora automatically when you log in.",
            isOn: $launchAtLogin,
            accessibilityLabel: "Launch Agora at login"
        )
    }

    private var menuBarCard: some View {
        settingCard(
            section: "MENU BAR",
            icon: "menubar.rectangle",
            title: "Show countdown",
            description: "Display the remaining time beside the menu bar icon.",
            isOn: $showsTimeInMenuBar,
            accessibilityLabel: "Show countdown in menu bar"
        )
    }

    private var appearanceCard: some View {
        GlassCard(padding: 14, cornerRadius: AgoraTheme.Radius.lg) {
            VStack(alignment: .leading, spacing: 13) {
                HStack(spacing: 8) {
                    sectionLabel("APPEARANCE")

                    Spacer(minLength: 8)

                    Text(selectedTheme.title)
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(palette.accent)
                }

                HStack(spacing: 10) {
                    ForEach(FocusTheme.allCases) { theme in
                        ThemeSwatch(
                            theme: theme,
                            isSelected: selectedTheme == theme
                        ) {
                            themeRawValue = theme.rawValue
                        }
                    }

                    Spacer(minLength: 10)

                    Text("Accent theme")
                        .font(.system(size: 10.5))
                        .foregroundStyle(AgoraTheme.Colors.textTertiary)
                }
            }
        }
    }

    private var privacyRow: some View {
        HStack(spacing: 9) {
            Image(systemName: "lock.shield")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(AgoraTheme.Colors.textTertiary)

            Text("Local only. No account, analytics or network access.")
                .font(.system(size: 10.5))
                .foregroundStyle(AgoraTheme.Colors.textTertiary)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 3)
    }

    private var footer: some View {
        HStack {
            Text("AGORA \(version)")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(AgoraTheme.Colors.textTertiary)
        }
        .padding(.horizontal, 3)
    }

    private func durationRow(
        icon: String,
        title: String,
        value: Binding<Int>,
        range: ClosedRange<Int>,
        unit: String?
    ) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(palette.accent)
                .frame(width: 20)

            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(AgoraTheme.Colors.textPrimary)

            Spacer(minLength: 10)

            DurationStepper(
                value: value,
                range: range,
                unit: unit,
                tint: palette.accent,
                title: title
            )
        }
    }

    private func settingCard(
        section: String,
        icon: String,
        title: String,
        description: String,
        isOn: Binding<Bool>,
        accessibilityLabel: String
    ) -> some View {
        GlassCard(padding: 14, cornerRadius: AgoraTheme.Radius.lg) {
            VStack(alignment: .leading, spacing: 13) {
                sectionLabel(section)

                HStack(spacing: 12) {
                    settingIcon(icon)

                    VStack(alignment: .leading, spacing: 3) {
                        Text(title)
                            .font(.system(size: 12.5, weight: .medium))
                            .foregroundStyle(AgoraTheme.Colors.textPrimary)

                        Text(description)
                            .font(.system(size: 10.5))
                            .foregroundStyle(AgoraTheme.Colors.textTertiary)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer(minLength: 12)

                    Toggle("", isOn: isOn)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .tint(palette.accent)
                        .controlSize(.small)
                        .accessibilityLabel(accessibilityLabel)
                }
            }
        }
    }

    private func sectionLabel(_ title: String) -> some View {
        Text(title)
            .font(AgoraTheme.Typography.overline)
            .tracking(1.25)
            .foregroundStyle(AgoraTheme.Colors.textTertiary)
    }

    private func settingIcon(_ name: String) -> some View {
        Image(systemName: name)
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(palette.accent)
            .frame(width: 30, height: 30)
            .background {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(palette.accent.opacity(0.15))
                    .overlay {
                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .strokeBorder(palette.accent.opacity(0.16), lineWidth: 1)
                    }
            }
    }
}

private struct DurationStepper: View {
    @Binding var value: Int
    let range: ClosedRange<Int>
    let unit: String?
    let tint: Color
    let title: String

    private var displayValue: String {
        if let unit {
            return "\(value) \(unit)"
        }

        return "\(value)"
    }

    var body: some View {
        HStack(spacing: 2) {
            StepButton(
                systemImage: "minus",
                isEnabled: value > range.lowerBound,
                tint: tint,
                accessibilityLabel: "Decrease \(title.lowercased())"
            ) {
                value -= 1
            }

            Text(displayValue)
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(AgoraTheme.Colors.textPrimary)
                .frame(minWidth: unit == nil ? 24 : 52)
                .accessibilityLabel(title)
                .accessibilityValue(displayValue)

            StepButton(
                systemImage: "plus",
                isEnabled: value < range.upperBound,
                tint: tint,
                accessibilityLabel: "Increase \(title.lowercased())"
            ) {
                value += 1
            }
        }
        .padding(.horizontal, 3)
        .frame(height: 28)
        .background {
            Capsule(style: .continuous)
                .fill(Color.white.opacity(0.035))
                .overlay {
                    Capsule(style: .continuous)
                        .strokeBorder(Color.white.opacity(0.07), lineWidth: 1)
                }
        }
    }
}

private struct StepButton: View {
    let systemImage: String
    let isEnabled: Bool
    let tint: Color
    let accessibilityLabel: String
    let action: () -> Void

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(foregroundColor)
                .frame(width: 22, height: 22)
                .background {
                    Circle()
                        .fill(Color.white.opacity(isEnabled && isHovering ? 0.07 : 0))
                }
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .onHover { hovering in
            isHovering = hovering
        }
        .help(accessibilityLabel)
        .accessibilityLabel(accessibilityLabel)
    }

    private var foregroundColor: Color {
        guard isEnabled else {
            return AgoraTheme.Colors.textTertiary.opacity(0.3)
        }

        return isHovering ? tint : AgoraTheme.Colors.textSecondary
    }
}

private struct ThemeSwatch: View {
    let theme: FocusTheme
    let isSelected: Bool
    let action: () -> Void

    @State private var isHovering = false

    private var palette: FocusThemePalette {
        theme.palette
    }

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [palette.accentBright, palette.accentDeep],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(palette.accentInk)
                }
            }
            .frame(width: 28, height: 28)
            .overlay {
                Circle()
                    .strokeBorder(
                        Color.white.opacity(isSelected ? 0.52 : 0.08),
                        lineWidth: isSelected ? 1.5 : 1
                    )
            }
            .shadow(
                color: palette.accent.opacity(isSelected ? 0.38 : 0),
                radius: 7
            )
            .scaleEffect(isHovering ? 1.08 : 1)
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(AgoraTheme.Motion.hover) {
                isHovering = hovering
            }
        }
        .help("\(theme.title) theme")
        .accessibilityLabel("\(theme.title) accent theme")
        .accessibilityValue(isSelected ? "Selected" : "Not selected")
    }
}
