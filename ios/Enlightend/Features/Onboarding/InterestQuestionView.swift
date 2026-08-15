import SwiftUI

// First of two post-signup personalization questions (reference calls
// this "What matters most to you?"). Options are adapted for
// enlightend's actual audience per PRODUCT.md — reconnecting diaspora
// readers and spiritually curious newcomers — rather than copying
// Opal's focus/wellness-app options. Tapping an option advances
// immediately; there's no separate Continue button, matching the
// reference's single-tap-to-advance pattern on this screen.
struct InterestQuestionView: View {
    let onSelect: (Interest) -> Void

    @State private var appeared = false

    enum Interest: String, CaseIterable {
        case reconnect = "Reconnect with old stories"
        case discover = "Discover something new"
        case meaning = "Understand the deeper meaning"
        case family = "Read with family"
        case other = "Other"

        var icon: String {
            switch self {
            case .reconnect: return "book.closed.fill"
            case .discover: return "sparkles"
            case .meaning: return "flame.fill"
            case .family: return "person.2.fill"
            case .other: return "ellipsis"
            }
        }
    }

    var body: some View {
        ZStack {
            Theme.Colors.kajal.ignoresSafeArea()

            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Spacer().frame(height: Theme.Spacing.xl * 2)

                Text("What matters most to you?")
                    .font(Theme.Font.title())
                    .foregroundStyle(Theme.Colors.paper)

                VStack(spacing: Theme.Spacing.sm) {
                    ForEach(Interest.allCases, id: \.self) { interest in
                        Button {
                            onSelect(interest)
                        } label: {
                            HStack {
                                Image(systemName: interest.icon)
                                    .foregroundStyle(Theme.Colors.saffron)
                                    .frame(width: 24)
                                Text(interest.rawValue)
                                    .font(Theme.Font.body())
                                    .foregroundStyle(Theme.Colors.paper)
                                    .lineLimit(1)
                                Spacer(minLength: 0)
                            }
                            .padding(.horizontal, Theme.Spacing.sm)
                            .frame(height: 50)
                            .background(Theme.Colors.paper.opacity(0.08))
                            .overlay(
                                Capsule().stroke(Theme.Colors.paper.opacity(0.16), lineWidth: 1)
                            )
                            .clipShape(Capsule())
                        }
                    }
                }
                .padding(.top, Theme.Spacing.sm)

                Spacer()
            }
            .padding(.horizontal, Theme.Spacing.lg)
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 8)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.4)) {
                appeared = true
            }
        }
    }
}
