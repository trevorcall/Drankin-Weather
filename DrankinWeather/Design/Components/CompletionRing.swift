import SwiftUI

/// Legacy compact ring — Board now uses HeroCrewRing; kept for any remaining call sites.
struct CompletionRing: View {
    let progress: GoalProgress
    var lineWidth: CGFloat = 14
    var size: CGFloat = 118

    private var color: Color { DWTheme.ringColor(hue: progress.goal.ringHue) }

    var body: some View {
        CategoryRing(progress: progress, size: size * 0.7, lineWidth: lineWidth * 0.65)
    }
}
