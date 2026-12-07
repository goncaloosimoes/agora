import SwiftUI

struct TimerPopoverView: View {
    private enum ActivePanel {
        case timer
        case history
        case settings
    }

    let viewModel: TimerViewModel
    let presentationModel: PopoverPresentationModel

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(PreferenceKey.focusTheme) private var themeRawValue = FocusTheme.coral.rawValue
    @State private var activePanel: ActivePanel = .timer

    init(
        viewModel: TimerViewModel,
        presentationModel: PopoverPresentationModel = PopoverPresentationModel()
    ) {
        self.viewModel = viewModel
        self.presentationModel = presentationModel
    }

    private var selectedTheme: FocusTheme {
        FocusTheme(rawValue: themeRawValue) ?? .coral
    }

    private var palette: FocusThemePalette {
        selectedTheme.palette
    }

    private var panelTransition: AnyTransition {
        reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: 0.985))
    }

    var body: some View {
        ZStack {
            switch activePanel {
            case .timer:
                timerPanel
                    .transition(panelTransition)
            case .history:
                HistoryPanelView(
                    viewModel: viewModel,
                    onClose: { showPanel(.timer) }
                )
                .transition(panelTransition)
            case .settings:
                SettingsPanelView(
                    onClose: { showPanel(.timer) },
                    onConfigurationChange: viewModel.applyConfiguration
                )
                .transition(panelTransition)
            }
        }
        .frame(width: 360, height: 478)
        .background(AgoraBackdrop())
        .clipShape(RoundedRectangle(cornerRadius: AgoraTheme.Radius.xl, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: AgoraTheme.Radius.xl, style: .continuous)
                .strokeBorder(Color.white.opacity(0.11), lineWidth: 0.75)
        }
        .environment(\.focusThemePalette, palette)
        .preferredColorScheme(.dark)
        .scaleEffect(reduceMotion || presentationModel.isPresented ? 1 : 0.96, anchor: .top)
        .opacity(presentationModel.isPresented ? 1 : 0)
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
            viewModel.refreshCurrentDate()
        }
        .onChange(of: presentationModel.resetPanelToken) { _, _ in
            activePanel = .timer
        }
    }

    private var timerPanel: some View {
        VStack(spacing: 0) {
            header

            TimerDisplay(
                session: viewModel.session,
                remaining: viewModel.formattedRemaining,
                phaseLabel: viewModel.phase.label,
                projectedEndTime: viewModel.projectedEndTime,
                isRunning: viewModel.isRunning,
                progress: viewModel.progress
            )
            .padding(.top, 8)

            TimerControls(viewModel: viewModel)
                .padding(.top, 12)

            CycleProgressView(
                completedCount: viewModel.completedFocusSessionsInCycle,
                totalCount: viewModel.configuration.longBreakInterval,
                cycleNumber: viewModel.cycleNumber
            )
            .padding(.top, 12)

            TimerFooterView(
                completedSessions: viewModel.completedFocusSessionsToday,
                focusTime: viewModel.focusTimeToday,
                onOpenHistory: { showPanel(.history) }
            )
            .padding(.top, 8)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }

    private var header: some View {
        HStack(spacing: 10) {
            BrandMark(size: 24)

            Text("AGORA")
                .font(AgoraTheme.Typography.brand)
                .tracking(0.8)
                .foregroundStyle(AgoraTheme.Colors.textPrimary)

            Spacer(minLength: 8)

            HStack(spacing: 8) {
                HeaderIconButton(
                    systemImage: "clock.arrow.circlepath",
                    help: "Session history",
                    accessibilityLabel: "Session history",
                    action: { showPanel(.history) }
                )

                HeaderIconButton(
                    systemImage: "slider.horizontal.3",
                    help: "Open settings",
                    accessibilityLabel: "Settings",
                    action: { showPanel(.settings) }
                )
            }
        }
        .frame(height: 32)
    }

    private func showPanel(_ panel: ActivePanel) {
        guard !reduceMotion else {
            activePanel = panel
            return
        }

        withAnimation(AgoraTheme.Motion.mode) {
            activePanel = panel
        }
    }
}
