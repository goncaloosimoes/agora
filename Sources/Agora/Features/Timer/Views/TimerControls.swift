import SwiftUI

struct TimerControls: View {
    let viewModel: TimerViewModel

    var body: some View {
        HStack(spacing: 12) {
            SecondaryTimerButton(
                systemImage: "arrow.counterclockwise",
                accessibilityLabel: "Reset timer",
                help: "Reset session",
                action: viewModel.reset
            )

            PrimaryTimerButton(
                title: viewModel.primaryActionTitle,
                systemImage: viewModel.primaryActionIcon,
                action: viewModel.toggleTimer
            )

            SecondaryTimerButton(
                systemImage: "forward.end.fill",
                accessibilityLabel: "Skip session",
                help: "Skip to \(viewModel.nextSession.title.lowercased())",
                action: viewModel.skip
            )
        }
    }
}
