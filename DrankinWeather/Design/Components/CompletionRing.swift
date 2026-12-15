import SwiftUI

struct CompletionRing: View {
    let progress: GoalProgress
    var lineWidth: CGFloat = 14
    var size: CGFloat = 118

    private var color: Color { DWTheme.ringColor(hue: progress.goal.ringHue) }

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .stroke(color.opacity(0.18), lineWidth: lineWidth)

                Circle()
                    .trim(from: 0, to: max(progress.fraction, 0.03))
                    .stroke(
                        AngularGradient(
                            colors: [color.opacity(0.7), color, color.opacity(0.85)],
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.spring(response: 0.55, dampingFraction: 0.82), value: progress.fraction)

                VStack(spacing: 2) {
                    Image(systemName: progress.goal.symbolName)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(color)
                    Text(shortTotal)
                        .font(.headline.monospacedDigit())
                        .foregroundStyle(DWTheme.ink)
                }
            }
            .frame(width: size, height: size)

            VStack(spacing: 2) {
                Text(progress.goal.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(DWTheme.ink)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(DWTheme.muted)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: 140)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(progress.goal.name), \(Int(progress.fraction * 100)) percent")
    }

    private var shortTotal: String {
        if progress.isClosed { return "Done" }
        return format(progress.currentTotal)
    }

    private var subtitle: String {
        if progress.isClosed {
            return "Ring closed"
        }
        return "\(format(progress.remaining)) \(progress.goal.unit) left"
    }

    private func format(_ value: Double) -> String {
        value.rounded() == value ? String(Int(value)) : String(format: "%.0f", value)
    }
}
