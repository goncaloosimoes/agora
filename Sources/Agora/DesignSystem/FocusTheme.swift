import SwiftUI

enum FocusTheme: String, CaseIterable, Identifiable, Sendable {
    case coral
    case purple
    case green
    case blue
    case red

    var id: String { rawValue }

    var title: String {
        switch self {
        case .coral:
            return "Coral"
        case .purple:
            return "Purple"
        case .green:
            return "Green"
        case .blue:
            return "Blue"
        case .red:
            return "Red"
        }
    }

    var palette: FocusThemePalette {
        switch self {
        case .coral:
            return FocusThemePalette(
                accent: Color(hex: 0xFF7257),
                accentBright: Color(hex: 0xFF8B68),
                accentDeep: Color(hex: 0xF24E3A),
                accentInk: Color(hex: 0x1B0D09),
                shortBreak: Color(hex: 0x9A92F5),
                shortBreakBright: Color(hex: 0xBDB7FF),
                longBreak: Color(hex: 0x74A7F7),
                longBreakBright: Color(hex: 0xA8C9FF)
            )
        case .purple:
            return FocusThemePalette(
                accent: Color(hex: 0xA78BFA),
                accentBright: Color(hex: 0xC9B8FF),
                accentDeep: Color(hex: 0x7C5CF0),
                accentInk: Color(hex: 0x120A2A),
                shortBreak: Color(hex: 0xEBA3C8),
                shortBreakBright: Color(hex: 0xFFC4E1),
                longBreak: Color(hex: 0x74A7F7),
                longBreakBright: Color(hex: 0xA8C9FF)
            )
        case .green:
            return FocusThemePalette(
                accent: Color(hex: 0x62D6A0),
                accentBright: Color(hex: 0x8BE8BC),
                accentDeep: Color(hex: 0x2FA978),
                accentInk: Color(hex: 0x06150F),
                shortBreak: Color(hex: 0x5CCFC9),
                shortBreakBright: Color(hex: 0x91E9E4),
                longBreak: Color(hex: 0x74A7F7),
                longBreakBright: Color(hex: 0xA8C9FF)
            )
        case .blue:
            return FocusThemePalette(
                accent: Color(hex: 0x6EA8FE),
                accentBright: Color(hex: 0xA6C8FF),
                accentDeep: Color(hex: 0x3D7EE8),
                accentInk: Color(hex: 0x061324),
                shortBreak: Color(hex: 0x9A92F5),
                shortBreakBright: Color(hex: 0xBDB7FF),
                longBreak: Color(hex: 0x5CCFC9),
                longBreakBright: Color(hex: 0x91E9E4)
            )
        case .red:
            return FocusThemePalette(
                accent: Color(hex: 0xF0615E),
                accentBright: Color(hex: 0xFF8C86),
                accentDeep: Color(hex: 0xD33F42),
                accentInk: Color(hex: 0x1B0607),
                shortBreak: Color(hex: 0x9A92F5),
                shortBreakBright: Color(hex: 0xBDB7FF),
                longBreak: Color(hex: 0x74A7F7),
                longBreakBright: Color(hex: 0xA8C9FF)
            )
        }
    }
}

struct FocusThemePalette: Equatable {
    let accent: Color
    let accentBright: Color
    let accentDeep: Color
    let accentInk: Color
    let shortBreak: Color
    let shortBreakBright: Color
    let longBreak: Color
    let longBreakBright: Color
}

private struct FocusThemePaletteKey: EnvironmentKey {
    static let defaultValue = FocusTheme.coral.palette
}

extension EnvironmentValues {
    var focusThemePalette: FocusThemePalette {
        get { self[FocusThemePaletteKey.self] }
        set { self[FocusThemePaletteKey.self] = newValue }
    }
}
