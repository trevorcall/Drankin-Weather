import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct CelebrationOverlay: View {
    let event: CelebrationEvent
    var onDismiss: () -> Void

    @State private var scale: CGFloat = 0.7
    @State private var opacity: Double = 0

    var body: some View {
        ZStack {
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .onTapGesture(perform: onDismiss)

            VStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 54, weight: .bold))
                    .foregroundStyle(DWTheme.gold)
                    .scaleEffect(opacity == 0 ? 0.8 : 1.0)

                Text(event.title)
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)

                Text(event.subtitle)
                    .font(.body)
                    .foregroundStyle(.white.opacity(0.85))
                    .multilineTextAlignment(.center)

                Button("Back to the board", action: onDismiss)
                    .buttonStyle(.borderedProminent)
                    .tint(DWTheme.ember)
                    .padding(.top, 8)
            }
            .padding(28)
            .frame(maxWidth: 320)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .scaleEffect(scale)
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.42, dampingFraction: 0.72)) {
                scale = 1
                opacity = 1
            }
            #if canImport(UIKit)
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
            #endif
        }
    }

    private var icon: String {
        switch event.kind {
        case .ring: "checkmark.seal.fill"
        case .allClear: "trophy.fill"
        }
    }
}
