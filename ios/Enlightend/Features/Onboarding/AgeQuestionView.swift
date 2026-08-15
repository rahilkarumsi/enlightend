import SwiftUI

// Second post-signup personalization question: age, entered as two
// digits via a custom dark keypad (matching the reference) rather
// than the system numeric keyboard, so it stays visually consistent
// with the rest of this onboarding flow.
struct AgeQuestionView: View {
    let onContinue: (Int) -> Void

    @State private var appeared = false
    @State private var digits = ""

    private let keypadRows: [[String]] = [
        ["1", "2", "3"],
        ["4", "5", "6"],
        ["7", "8", "9"],
        ["", "0", "⌫"],
    ]

    var body: some View {
        ZStack {
            Theme.Colors.kajal.ignoresSafeArea()

            VStack(spacing: Theme.Spacing.lg) {
                Spacer().frame(height: Theme.Spacing.xl * 2)

                Text("How old are you?")
                    .font(Theme.Font.title())
                    .foregroundStyle(Theme.Colors.paper)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Theme.Spacing.lg)

                HStack(spacing: Theme.Spacing.sm) {
                    digitSlot(0)
                    digitSlot(1)
                }

                Button {
                    if let age = Int(digits) {
                        onContinue(age)
                    }
                } label: {
                    Text("Continue")
                        .font(Theme.Font.body())
                        .frame(maxWidth: .infinity)
                }
                .frame(height: 50)
                .background(Theme.Colors.maroon)
                .foregroundStyle(.white)
                .clipShape(Capsule())
                .disabled(digits.count != 2)
                .opacity(digits.count != 2 ? 0.5 : 1)
                .padding(.horizontal, Theme.Spacing.lg)

                Spacer()

                keypad
            }
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 8)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.4)) {
                appeared = true
            }
        }
    }

    private func digitSlot(_ index: Int) -> some View {
        let hasDigit = digits.count > index
        return Circle()
            .fill(Theme.Colors.paper.opacity(0.08))
            .overlay(Circle().stroke(Theme.Colors.paper.opacity(0.16), lineWidth: 1))
            .frame(width: 64, height: 64)
            .overlay(
                Text(hasDigit ? String(Array(digits)[index]) : "")
                    .font(Theme.Font.headline())
                    .foregroundStyle(Theme.Colors.paper)
            )
    }

    private var keypad: some View {
        VStack(spacing: 1) {
            ForEach(keypadRows, id: \.self) { row in
                HStack(spacing: 1) {
                    ForEach(row, id: \.self) { key in
                        keypadKey(key)
                    }
                }
            }
        }
    }

    private func keypadKey(_ key: String) -> some View {
        Button {
            handleKeyTap(key)
        } label: {
            VStack {
                Text(key)
                    .font(.system(size: 26))
                    .foregroundStyle(key.isEmpty ? .clear : Theme.Colors.paper)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 76)
            .background(Theme.Colors.paper.opacity(key.isEmpty ? 0 : 0.06))
        }
        .disabled(key.isEmpty)
    }

    private func handleKeyTap(_ key: String) {
        if key == "⌫" {
            if !digits.isEmpty { digits.removeLast() }
        } else if digits.count < 2 {
            digits.append(key)
        }
    }
}
