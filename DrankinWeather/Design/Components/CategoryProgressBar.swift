import SwiftUI

struct CategoryProgressBar: View {
    let progress: GoalProgress

    private var color: Color { DWTheme.ringColor(hue: progress.goal.ringHue) }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Circle()
                    .fill(color.opacity(0.22))
                    .frame(width: 36, height: 36)
                    .overlay {
                        Image(systemName: progress.isClosed ? "checkmark" : progress.goal.symbolName)
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(progress.isClosed ? DWTheme.pine : color)
                    }

                VStack(alignment: .leading, spacing: 2) {
                    Text(progress.goal.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(DWTheme.ink)
                    Text(detail)
                        .font(.caption)
                        .foregroundStyle(DWTheme.muted)
                }

                Spacer(minLength: 8)

                Text(trailingLabel)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(progress.isClosed ? DWTheme.pine : color)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(color.opacity(0.14))
                    Capsule()
                        .fill(color)
                        .frame(width: max(geo.size.width * fillFraction, progress.currentTotal > 0 ? 8 : 0))
                }
            }
            .frame(height: 8)
        }
        .padding(14)
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(DWTheme.glass)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(DWTheme.glassStroke, lineWidth: 1)
        }
    }

    private var fillFraction: CGFloat {
        CGFloat(min(max(progress.fraction, 0), 1))
    }

    private var detail: String {
        let current = Int(progress.currentTotal)
        let target = Int(progress.target)
        let unit = progress.goal.unit
        if progress.isClosed {
            return "Closed · \(current)/\(target) \(unit)"
        }
        if progress.currentTotal <= 0 {
            return "Not started · target \(target) \(unit)"
        }
        return "\(current)/\(target) \(unit)"
    }

    private var trailingLabel: String {
        if progress.isClosed { return "Done" }
        if progress.currentTotal <= 0 { return "Open" }
        return "\(Int(progress.remaining)) left"
    }
}
