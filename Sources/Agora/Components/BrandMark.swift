import SwiftUI

struct BrandMark: View {
    var size: CGFloat = 22
    var monochrome = false

    @Environment(\.focusThemePalette) private var palette

    private var markGradient: LinearGradient {
        if monochrome {
            return LinearGradient(colors: [.primary, .primary], startPoint: .top, endPoint: .bottom)
        }

        return LinearGradient(
            colors: [palette.accentBright, palette.accentDeep],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var body: some View {
        ZStack {
            Circle()
                .trim(from: 0.055, to: 0.945)
                .stroke(
                    markGradient,
                    style: StrokeStyle(lineWidth: max(1.3, size * 0.085), lineCap: .round)
                )
                .rotationEffect(.degrees(-90))

            Capsule()
                .fill(monochrome ? Color.primary : palette.accentBright)
                .frame(width: max(1.3, size * 0.07), height: size * 0.28)
                .offset(y: -size * 0.17)

            Circle()
                .fill(monochrome ? Color.primary : palette.accent)
                .frame(width: size * 0.18, height: size * 0.18)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

struct MenuBarGlyph: View {
    var body: some View {
        Image(systemName: "timer")
            .font(.system(size: 12.5, weight: .medium))
            .symbolRenderingMode(.monochrome)
            .frame(width: 14, height: 14)
            .accessibilityHidden(true)
    }
}

struct MenuBarLabel: View {
    let viewModel: TimerViewModel

    @AppStorage(PreferenceKey.showsTimeInMenuBar) private var showsTime = true

    var body: some View {
        HStack(spacing: 5) {
            MenuBarGlyph()

            if showsTime {
                Text(viewModel.formattedRemaining)
                    .font(.system(size: 11, weight: .medium, design: .default))
                    .monospacedDigit()
            }
        }
        .accessibilityLabel("Agora")
        .accessibilityValue("\(viewModel.session.title), \(viewModel.formattedRemaining) remaining")
    }
}
