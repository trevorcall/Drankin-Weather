import SwiftUI

struct HeroCrewRing: View {
    let progressList: [GoalProgress]
    var lineWidth: CGFloat = 18
    var size: CGFloat = 200

    private var fraction: Double {
        guard !progressList.isEmpty else { return 0 }
        let avg = progressList.map(\.fraction).reduce(0, +) / Double(progressList.count)
        return min(max(avg, 0), 1)
    }

    private var closedCount: Int {
        progressList.filter(\.isClosed).count
    }

    private var hasAnyProgress: Bool {
        progressList.contains { $0.currentTotal > 0 }
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(DWTheme.ink.opacity(0.12), lineWidth: lineWidth)

            Circle()
                .trim(from: 0, to: max(fraction, hasAnyProgress ? 0.02 : 0))
                .stroke(
                    AngularGradient(
                        colors: [DWTheme.ember, DWTheme.gold, DWTheme.cyan, DWTheme.ember],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .shadow(color: DWTheme.ember.opacity(0.45), radius: 16)
                .animation(.spring(response: 0.55, dampingFraction: 0.84), value: fraction)

            VStack(spacing: 6) {
                Text(centerTitle)
                    .font(.caption.weight(.semibold))
                    .tracking(1.0)
                    .foregroundStyle(DWTheme.muted)
                Text(centerValue)
                    .font(.system(size: 52, weight: .bold, design: .rounded))
                    .foregroundStyle(DWTheme.ink)
                Text(centerSubtitle)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(DWTheme.faint)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 24)
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Crew progress \(Int(fraction * 100)) percent")
    }

    private var centerTitle: String {
        if progressList.allSatisfy(\.isClosed) { return "CREW CLEAR" }
        if !hasAnyProgress { return "BOARD SET" }
        return "CREW"
    }

    private var centerValue: String {
        if progressList.allSatisfy(\.isClosed) { return "Done" }
        if !hasAnyProgress { return "Ready" }
        return "\(Int((fraction * 100).rounded()))%"
    }

    private var centerSubtitle: String {
        if progressList.allSatisfy(\.isClosed) {
            return "All rings cooked"
        }
        if !hasAnyProgress {
            return "Locked in — 0 logged"
        }
        return "\(closedCount) of \(progressList.count) rings cooking"
    }
}
