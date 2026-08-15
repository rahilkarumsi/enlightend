import SwiftUI

// The app's cold-launch moment: a ring traces itself in (the "temple
// threshold" doorway this whole design system is built around), holds
// while the wordmark resolves beside it, then dissolves to reveal the
// real app underneath. Lives on Kajal — the same fully-dark brand
// register DESIGN.md reserves for Landing — rather than the reading
// app's Paper ground, since this is a brand beat, not a product one.
//
// Runs once per cold launch, independent of whatever RootView's own
// auth check is doing underneath — the two proceed in parallel so
// there's no extra wait once the dissolve finishes.
struct LaunchAnimationView: View {
    let onFinished: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var ringTrim: CGFloat = 0
    @State private var ringScale: CGFloat = 0.7
    @State private var wordmarkVisible = false
    @State private var dissolving = false

    var body: some View {
        ZStack {
            Theme.Colors.kajal.ignoresSafeArea()

            VStack(spacing: Theme.Spacing.sm) {
                Circle()
                    .trim(from: 0, to: ringTrim)
                    .stroke(Theme.Colors.paper, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                    .frame(width: 56, height: 56)
                    .rotationEffect(.degrees(-90))
                    .scaleEffect(ringScale)

                Text("enlightend")
                    .font(Theme.Font.headline())
                    .foregroundStyle(Theme.Colors.paper)
                    .opacity(wordmarkVisible ? 1 : 0)
                    .offset(y: wordmarkVisible ? 0 : 8)
            }
            .opacity(dissolving ? 0 : 1)
            .scaleEffect(dissolving ? 1.06 : 1)
            .blur(radius: dissolving ? 10 : 0)
        }
        .onAppear(perform: reduceMotion ? runStatic : runSequence)
    }

    // Full choreography: draw the ring in, let the wordmark resolve
    // beside it, hold for a beat, then dissolve away.
    private func runSequence() {
        withAnimation(.easeOut(duration: 0.65)) {
            ringTrim = 1
        }
        withAnimation(.easeOut(duration: 0.45).delay(0.5)) {
            ringScale = 1
        }
        withAnimation(.easeOut(duration: 0.5).delay(0.75)) {
            wordmarkVisible = true
        }
        withAnimation(.easeOut(duration: 0.55).delay(1.65)) {
            dissolving = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2, execute: onFinished)
    }

    // Reduced motion: no drawing, no dissolve — content simply appears,
    // holds briefly so the brand moment still registers, then clears.
    private func runStatic() {
        ringTrim = 1
        ringScale = 1
        wordmarkVisible = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6, execute: onFinished)
    }
}
