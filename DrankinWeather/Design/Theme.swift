import SwiftUI

enum DWTheme {
    static let bg = Color(red: 0.04, green: 0.04, blue: 0.05)
    static let bgElevated = Color(red: 0.10, green: 0.10, blue: 0.12)
    static let glass = Color.white.opacity(0.06)
    static let glassStroke = Color.white.opacity(0.12)
    static let ink = Color.white
    static let muted = Color.white.opacity(0.55)
    static let faint = Color.white.opacity(0.28)
    static let ember = Color(red: 0.95, green: 0.42, blue: 0.28)
    static let gold = Color(red: 0.98, green: 0.78, blue: 0.35)
    static let cyan = Color(red: 0.35, green: 0.82, blue: 0.92)
    static let pine = Color(red: 0.30, green: 0.78, blue: 0.55)
    static let accent = ember

    static func ringColor(hue: Double) -> Color {
        Color(hue: hue, saturation: 0.72, brightness: 0.92)
    }

    static var boardBackground: some View {
        ZStack {
            bg.ignoresSafeArea()
            RadialGradient(
                colors: [
                    ember.opacity(0.18),
                    Color.clear
                ],
                center: .top,
                startRadius: 20,
                endRadius: 420
            )
            .ignoresSafeArea()
            RadialGradient(
                colors: [
                    cyan.opacity(0.10),
                    Color.clear
                ],
                center: .bottomTrailing,
                startRadius: 10,
                endRadius: 380
            )
            .ignoresSafeArea()
        }
    }
}

struct StatusChip: View {
    let status: ChallengeStatus

    var body: some View {
        Text(status.label.uppercased())
            .font(.caption2.weight(.bold))
            .tracking(0.8)
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(color.opacity(0.9), in: Capsule())
    }

    private var color: Color {
        switch status {
        case .draft: DWTheme.muted
        case .recruiting: DWTheme.cyan
        case .locked: DWTheme.pine
        case .live: DWTheme.ember
        case .complete: DWTheme.gold
        }
    }
}

struct GlassCard<Content: View>: View {
    var padding: CGFloat = 16
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(DWTheme.glass)
                    .background {
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(.ultraThinMaterial.opacity(0.35))
                    }
            }
            .overlay {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .strokeBorder(DWTheme.glassStroke, lineWidth: 1)
            }
    }
}

struct MetricPill: View {
    let label: String
    let value: String
    var accent: Color = DWTheme.ink

    var body: some View {
        VStack(spacing: 4) {
            Text(label.uppercased())
                .font(.caption2.weight(.semibold))
                .tracking(0.7)
                .foregroundStyle(DWTheme.muted)
            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(accent)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
    }
}
