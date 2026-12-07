import SwiftUI

struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.975 : 1)
            .opacity(configuration.isPressed ? 0.88 : 1)
            .animation(AgoraTheme.Motion.press, value: configuration.isPressed)
    }
}

struct PrimaryTimerButton: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    @Environment(\.focusThemePalette) private var palette
    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: systemImage)
                    .font(.system(size: 11, weight: .bold))
                    .frame(width: 12)

                Text(title)
                    .font(AgoraTheme.Typography.button)
                    .lineLimit(1)
            }
            .foregroundStyle(palette.accentInk)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background {
                Capsule(style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: isHovering
                                ? [palette.accentBright, palette.accent]
                                : [palette.accent, palette.accentDeep],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay(alignment: .top) {
                        Capsule(style: .continuous)
                            .strokeBorder(Color.white.opacity(0.22), lineWidth: 0.75)
                    }
            }
            .shadow(
                color: Color.black.opacity(isHovering ? 0.28 : 0.2),
                radius: isHovering ? 10 : 6,
                y: 3
            )
        }
        .buttonStyle(PressableButtonStyle())
        .onHover { hovering in
            withAnimation(AgoraTheme.Motion.hover) {
                isHovering = hovering
            }
        }
        .keyboardShortcut(.space, modifiers: [])
        .accessibilityLabel(title)
    }
}

struct SecondaryTimerButton: View {
    let systemImage: String
    let accessibilityLabel: String
    let help: String
    let action: () -> Void

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(isHovering ? AgoraTheme.Colors.textPrimary : AgoraTheme.Colors.textSecondary)
                .frame(width: 44, height: 44)
                .background {
                    Circle()
                        .fill(Color.white.opacity(isHovering ? 0.085 : 0.045))
                        .overlay {
                            Circle()
                                .strokeBorder(
                                    Color.white.opacity(isHovering ? 0.16 : 0.085),
                                    lineWidth: 1
                                )
                        }
                }
        }
        .buttonStyle(PressableButtonStyle())
        .onHover { hovering in
            withAnimation(AgoraTheme.Motion.hover) {
                isHovering = hovering
            }
        }
        .help(help)
        .accessibilityLabel(accessibilityLabel)
    }
}

struct HeaderIconButton: View {
    let systemImage: String
    let help: String
    let accessibilityLabel: String
    let action: () -> Void

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 12.5, weight: .medium))
                .foregroundStyle(isHovering ? AgoraTheme.Colors.textPrimary : AgoraTheme.Colors.textSecondary)
                .frame(width: 32, height: 32)
                .background {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color.white.opacity(isHovering ? 0.09 : 0.045))
                        .overlay {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .strokeBorder(Color.white.opacity(isHovering ? 0.16 : 0.08), lineWidth: 1)
                        }
                }
        }
        .buttonStyle(PressableButtonStyle())
        .onHover { hovering in
            withAnimation(AgoraTheme.Motion.hover) {
                isHovering = hovering
            }
        }
        .help(help)
        .accessibilityLabel(accessibilityLabel)
    }
}
