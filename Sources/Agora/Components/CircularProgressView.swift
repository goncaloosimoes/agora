import SwiftUI

struct TickRing: View {
    var progress: Double = 1
    var tickCount = 60
    var diameter: CGFloat = 220
    var accent: Color = AgoraTheme.Colors.accent

    private var clampedProgress: Double {
        min(max(progress, 0), 1)
    }

    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let outerRadius = min(size.width, size.height) / 2 - 1

            for index in 0..<tickCount {
                let fraction = Double(index) / Double(tickCount)
                let angle = fraction * 2 * .pi - .pi / 2
                let isMajor = index.isMultiple(of: 5)
                let isIndexMark = index == 0
                let isActive = fraction <= clampedProgress && clampedProgress > 0
                let length: CGFloat = isMajor ? 5.5 : 2.5
                let innerRadius = outerRadius - length

                var path = Path()
                path.move(to: CGPoint(
                    x: center.x + cos(angle) * innerRadius,
                    y: center.y + sin(angle) * innerRadius
                ))
                path.addLine(to: CGPoint(
                    x: center.x + cos(angle) * outerRadius,
                    y: center.y + sin(angle) * outerRadius
                ))

                let color: Color
                if isIndexMark && isActive {
                    color = accent.opacity(0.85)
                } else if isMajor {
                    color = Color.white.opacity(isActive ? 0.24 : 0.08)
                } else {
                    color = Color.white.opacity(isActive ? 0.095 : 0.035)
                }

                context.stroke(path, with: .color(color), lineWidth: isMajor ? 1.1 : 0.75)
            }
        }
        .frame(width: diameter, height: diameter)
        .accessibilityHidden(true)
    }
}

struct CircularProgressView: View {
    let progress: Double
    var accent: Color = AgoraTheme.Colors.accent
    var highlight: Color = AgoraTheme.Colors.accentBright
    var lineWidth: CGFloat = 6

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var clampedProgress: Double {
        min(max(progress, 0), 1)
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.055), lineWidth: lineWidth)

            Circle()
                .trim(from: 0, to: max(0.002, clampedProgress))
                .stroke(
                    AngularGradient(
                        colors: [
                            accent,
                            highlight,
                            accent,
                            accent.opacity(0.85),
                            accent
                        ],
                        center: .center,
                        startAngle: .degrees(-90),
                        endAngle: .degrees(270)
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .shadow(color: accent.opacity(0.2), radius: 6)
                .animation(reduceMotion ? nil : AgoraTheme.Motion.progress, value: clampedProgress)

            if clampedProgress > 0.015 && clampedProgress < 0.995 {
                GeometryReader { proxy in
                    let radius = min(proxy.size.width, proxy.size.height) / 2 - lineWidth / 2
                    let angle = Angle.degrees(clampedProgress * 360 - 90)

                    Circle()
                        .fill(Color.white)
                        .frame(width: lineWidth * 0.62, height: lineWidth * 0.62)
                        .shadow(color: accent.opacity(0.65), radius: 3)
                        .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
                        .offset(
                            x: cos(angle.radians) * radius,
                            y: sin(angle.radians) * radius
                        )
                        .animation(reduceMotion ? nil : AgoraTheme.Motion.progress, value: clampedProgress)
                }
                .allowsHitTesting(false)
            }
        }
        .accessibilityHidden(true)
    }
}
