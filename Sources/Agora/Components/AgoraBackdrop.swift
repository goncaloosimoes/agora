import SwiftUI

private struct AllowsBackdropVibrancyKey: EnvironmentKey {
    static let defaultValue = true
}

extension EnvironmentValues {
    var allowsBackdropVibrancy: Bool {
        get { self[AllowsBackdropVibrancyKey.self] }
        set { self[AllowsBackdropVibrancyKey.self] = newValue }
    }
}

struct AgoraBackdrop: View {
    @Environment(\.focusThemePalette) private var palette
    @Environment(\.allowsBackdropVibrancy) private var allowsVibrancy

    var body: some View {
        ZStack {
            if allowsVibrancy {
                VisualEffectView(material: .hudWindow, blendingMode: .behindWindow)
            } else {
                AgoraTheme.Colors.canvas
            }
            AgoraTheme.Colors.canvas.opacity(0.94)

            RadialGradient(
                colors: [
                    palette.accent.opacity(0.095),
                    palette.accent.opacity(0.02),
                    .clear
                ],
                center: UnitPoint(x: 0.5, y: 0.16),
                startRadius: 0,
                endRadius: 240
            )

            LinearGradient(
                colors: [
                    Color.white.opacity(0.025),
                    .clear
                ],
                startPoint: .top,
                endPoint: .center
            )
        }
        .overlay(alignment: .top) {
            LinearGradient(
                colors: [
                    .clear,
                    Color.white.opacity(0.18),
                    .clear
                ],
                startPoint: .leading,
                endPoint: .trailing
            )
            .frame(height: 0.75)
            .padding(.horizontal, 30)
        }
    }
}
