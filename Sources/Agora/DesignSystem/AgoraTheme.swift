import SwiftUI

enum AgoraTheme {
    enum Colors {
        static let canvas = Color(hex: 0x08090B)
        static let canvasLift = Color(hex: 0x101115)
        static let surface = Color.white.opacity(0.045)
        static let surfaceRaised = Color.white.opacity(0.07)

        static let hairline = Color.white.opacity(0.075)
        static let hairlineStrong = Color.white.opacity(0.13)

        static let textPrimary = Color(hex: 0xF4F4F5)
        static let textSecondary = Color(hex: 0x9B9CA4)
        static let textTertiary = Color(hex: 0x65666E)

        static let accent = Color(hex: 0xFF7257)
        static let accentBright = Color(hex: 0xFF8B68)
        static let accentDeep = Color(hex: 0xF24E3A)
        static let accentMuted = Color(hex: 0xFF7257).opacity(0.15)
        static let accentInk = Color(hex: 0x1B0D09)

        static let violet = Color(hex: 0x9A92F5)
        static let blue = Color(hex: 0x74A7F7)
        static let positive = Color(hex: 0x86D6A2)
    }

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 28
    }

    enum Radius {
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 20
        static let capsule: CGFloat = 999
    }

    enum Typography {
        static let brand = Font.system(size: 15, weight: .semibold, design: .default)
        static let title = Font.system(size: 22, weight: .semibold, design: .default)
        static let timer = Font.system(size: 56, weight: .light, design: .rounded)
        static let body = Font.system(size: 12, weight: .regular, design: .default)
        static let bodyMedium = Font.system(size: 12, weight: .medium, design: .default)
        static let caption = Font.system(size: 10.5, weight: .medium, design: .default)
        static let overline = Font.system(size: 10, weight: .medium, design: .default)
        static let statValue = Font.system(size: 13, weight: .semibold, design: .default)
        static let button = Font.system(size: 13, weight: .semibold, design: .default)
    }

    enum Motion {
        static let hover = Animation.easeOut(duration: 0.16)
        static let press = Animation.easeOut(duration: 0.1)
        static let digits = Animation.easeOut(duration: 0.16)
        static let progress = Animation.easeOut(duration: 0.35)
        static let mode = Animation.easeInOut(duration: 0.24)
        static let entrance = Animation.spring(response: 0.28, dampingFraction: 0.86)
        static let exit = Animation.easeIn(duration: 0.16)
        static let entranceDuration: TimeInterval = 0.24
        static let exitDuration: TimeInterval = 0.16
    }
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}

extension TimerSession {
    func accentColor(in palette: FocusThemePalette) -> Color {
        switch self {
        case .focus:
            return palette.accent
        case .shortBreak:
            return palette.shortBreak
        case .longBreak:
            return palette.longBreak
        }
    }

    func accentHighlight(in palette: FocusThemePalette) -> Color {
        switch self {
        case .focus:
            return palette.accentBright
        case .shortBreak:
            return palette.shortBreakBright
        case .longBreak:
            return palette.longBreakBright
        }
    }

    var iconName: String {
        switch self {
        case .focus:
            return "scope"
        case .shortBreak:
            return "cup.and.saucer.fill"
        case .longBreak:
            return "moon.stars.fill"
        }
    }
}
