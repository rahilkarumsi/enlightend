import SwiftUI
import UIKit

// An interactive, illuminated constellation map of a character's sacred bonds.
// Renders the figure at the center with orbital nodes for family, divine forms,
// companions, and rivals, connected by delicate hairline vectors.
// Strictly adheres to DESIGN.md: flat manuscript aesthetic, tone steps,
// 1px hairlines, Fraunces + Inter typography, and fluid spring physics.
struct LineageConstellationView: View {
    let character: CharacterDetail

    @State private var selectedKind: String? = nil
    @State private var focusedRelation: RelatedCharacter?

    private static let filterKinds: [(key: String?, title: String)] = [
        (nil, "All"),
        ("family", "Family"),
        ("devotion", "Devotion"),
        ("bond", "Allies"),
        ("rivalry", "Rivals"),
        ("divine", "Divine"),
    ]

    private var filteredRelations: [RelatedCharacter] {
        if let kind = selectedKind {
            return character.relatedCharacters.filter { $0.kind == kind }
        }
        return character.relatedCharacters
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            filterBar
            constellationCanvas
            if let focused = focusedRelation ?? filteredRelations.first {
                focusedCard(focused)
            }
        }
        .padding(16)
        .background(LibraryPalette.bgCard)
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .onAppear {
            if focusedRelation == nil {
                focusedRelation = filteredRelations.first
            }
        }
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Self.filterKinds, id: \.title) { item in
                    let isSelected = selectedKind == item.key
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                            selectedKind = item.key
                            focusedRelation = filteredRelations.first
                        }
                    } label: {
                        Text(item.title)
                            .font(LibraryPalette.Font.interRegular(11.5))
                            .foregroundStyle(isSelected ? LibraryPalette.accent : LibraryPalette.textSecondary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(isSelected ? LibraryPalette.accent.opacity(0.14) : LibraryPalette.bgCardRaised)
                            .overlay(
                                RoundedRectangle(cornerRadius: 999)
                                    .stroke(isSelected ? LibraryPalette.accent : LibraryPalette.hairline, lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 999))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 2)
        }
    }

    private var constellationCanvas: some View {
        GeometryReader { geo in
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            let radius = min(geo.size.width, geo.size.height) * 0.38
            let items = Array(filteredRelations.prefix(12))

            ZStack {
                // Background orbital guide rings
                Circle()
                    .stroke(LibraryPalette.hairline.opacity(0.6), lineWidth: 1)
                    .frame(width: radius * 2, height: radius * 2)

                // Connecting vectors
                Path { path in
                    for (i, _) in items.enumerated() {
                        let angle = (2.0 * Double.pi / Double(max(1, items.count))) * Double(i) - (Double.pi / 2.0)
                        let pt = CGPoint(
                            x: center.x + CGFloat(cos(angle)) * radius,
                            y: center.y + CGFloat(sin(angle)) * radius
                        )
                        path.move(to: center)
                        path.addLine(to: pt)
                    }
                }
                .stroke(LibraryPalette.hairlineStrong, style: StrokeStyle(lineWidth: 1, dash: [3, 4]))

                // Central character node
                centerNode(center)

                // Orbital relation nodes
                ForEach(Array(items.enumerated()), id: \.element.id) { i, rel in
                    let angle = (2.0 * Double.pi / Double(max(1, items.count))) * Double(i) - (Double.pi / 2.0)
                    let pt = CGPoint(
                        x: center.x + CGFloat(cos(angle)) * radius,
                        y: center.y + CGFloat(sin(angle)) * radius
                    )
                    orbitalNode(rel, at: pt)
                }
            }
        }
        .frame(height: 260)
    }

    private func centerNode(_ pt: CGPoint) -> some View {
        VStack(spacing: 4) {
            ZStack {
                Circle()
                    .fill(LibraryPalette.bgCardRaised)
                    .frame(width: 52, height: 52)
                    .overlay(Circle().stroke(LibraryPalette.accent, lineWidth: 1.5))

                DiyaFlame()
                    .fill(LibraryPalette.accent)
                    .frame(width: 16, height: 16)
            }

            Text(character.name)
                .font(LibraryPalette.Font.frauncesMedium(12))
                .foregroundStyle(LibraryPalette.textPrimary)
                .lineLimit(1)
        }
        .position(pt)
    }

    private func orbitalNode(_ rel: RelatedCharacter, at pt: CGPoint) -> some View {
        let isFocused = focusedRelation?.id == rel.id

        return Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                focusedRelation = rel
            }
        } label: {
            ZStack {
                Circle()
                    .fill(isFocused ? LibraryPalette.accent : LibraryPalette.bgCardRaised)
                    .frame(width: 38, height: 38)
                    .overlay(
                        Circle().stroke(
                            isFocused ? LibraryPalette.accent : LibraryPalette.hairlineStrong,
                            lineWidth: isFocused ? 2 : 1
                        )
                    )

                Text(initials(for: rel.name))
                    .font(LibraryPalette.Font.interSemiBold(11))
                    .foregroundStyle(isFocused ? LibraryPalette.accentTextOn : LibraryPalette.textPrimary)
            }
        }
        .buttonStyle(.plain)
        .position(pt)
    }

    private func focusedCard(_ rel: RelatedCharacter) -> some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(rel.name)
                        .font(LibraryPalette.Font.frauncesMedium(16))
                        .foregroundStyle(LibraryPalette.textPrimary)

                    Text(rel.kind.uppercased())
                        .font(LibraryPalette.Font.interSemiBold(9.5))
                        .tracking(0.6)
                        .foregroundStyle(LibraryPalette.accent)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(LibraryPalette.accent.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                }

                Text(rel.as)
                    .font(LibraryPalette.Font.frauncesMediumItalic(13))
                    .foregroundStyle(LibraryPalette.textSecondary)
                    .lineLimit(2)
            }

            Spacer(minLength: 8)

            NavigationLink(value: LibraryRoute.character(id: rel.id)) {
                HStack(spacing: 4) {
                    Text("Explore")
                        .font(LibraryPalette.Font.interSemiBold(12))
                    Image(systemName: "arrow.right")
                        .font(.system(size: 11, weight: .semibold))
                }
                .foregroundStyle(LibraryPalette.accentTextOn)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(LibraryPalette.accent)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(.plain)
            .simultaneousGesture(TapGesture().onEnded {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            })
        }
        .padding(14)
        .background(LibraryPalette.bgCardRaised)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(LibraryPalette.hairline, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func initials(for name: String) -> String {
        let parts = name.split(separator: " ")
        if parts.count >= 2 {
            return "\(parts[0].prefix(1))\(parts[1].prefix(1))"
        }
        return String(name.prefix(2))
    }
}
