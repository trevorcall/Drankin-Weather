import SwiftUI

enum DWTheme {
    static let sand = Color(red: 0.97, green: 0.94, blue: 0.88)
    static let sun = Color(red: 0.98, green: 0.72, blue: 0.28)
    static let sky = Color(red: 0.25, green: 0.55, blue: 0.72)
    static let pine = Color(red: 0.18, green: 0.45, blue: 0.38)
    static let ember = Color(red: 0.86, green: 0.35, blue: 0.28)
    static let foam = Color(red: 0.93, green: 0.96, blue: 0.95)
    static let ink = Color(red: 0.12, green: 0.14, blue: 0.16)
    static let muted = Color(red: 0.42, green: 0.44, blue: 0.46)
    static let accent = ember
    static let card = Color.white.opacity(0.72)

    static func ringColor(hue: Double) -> Color {
        Color(hue: hue, saturation: 0.62, brightness: 0.78)
    }

    static var boardBackground: some View {
        LinearGradient(
            colors: [
                Color(red: 0.99, green: 0.96, blue: 0.90),
                Color(red: 0.90, green: 0.94, blue: 0.96),
                Color(red: 0.95, green: 0.91, blue: 0.86)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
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
            .background(color, in: Capsule())
    }

    private var color: Color {
        switch status {
        case .draft: DWTheme.muted
        case .recruiting: DWTheme.sky
        case .locked: DWTheme.pine
        case .live: DWTheme.ember
        case .complete: DWTheme.sun
        }
    }
}
