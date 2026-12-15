import SwiftUI

struct CategoryRing: View {
    let progress: GoalProgress
    var size: CGFloat = 72
    var lineWidth: CGFloat = 8
    var showsLabels: Bool = true

    private var color: Color { DWTheme.ringColor(hue: progress.goal.ringHue) }

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .stroke(color.opacity(0.18), lineWidth: lineWidth)
                Circle()
                    .trim(from: 0, to: max(progress.fraction, progress.currentTotal > 0 ? 0.03 : 0))
                    .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Image(systemName: progress.isClosed ? "checkmark" : progress.goal.symbolName)
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(progress.isClosed ? DWTheme.pine : color)
            }
            .frame(width: size, height: size)

            if showsLabels {
                Text(progress.goal.name)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(DWTheme.ink)
                    .lineLimit(1)
                Text(caption)
                    .font(.caption2)
                    .foregroundStyle(DWTheme.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        }
        .frame(minWidth: showsLabels ? size + 16 : size)
    }

    private var caption: String {
        if progress.isClosed { return "Closed" }
        if progress.currentTotal <= 0 { return "Not started" }
        return "\(Int(progress.remaining)) left"
    }
}
