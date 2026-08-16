import SwiftUI

// MARK: - AppTour
// A premium, animated feature tour for the iOS app.
// Mirrors the web version's structure but uses native SwiftUI patterns.
// Shown once per device via UserDefaults; user can reopen from Profile.

struct AppTour: View {
    @Binding var isPresented: Bool
    @EnvironmentObject private var auth: AuthStore
    @EnvironmentObject private var deepLink: DeepLinkStore
    @Binding var navPath: [LibraryRoute]

    // Dark mode preview state — reflects the actual app theme
    @State private var previewDark = LibraryPalette.isDark

    @State private var step = 1
    @State private var direction: Direction = .forward
    @State private var touchStart: CGPoint?
    @State private var panelID = 0 // Force panel replacement on direction change

    private let steps: [TourStep] = [
        TourStep(
            id: 1,
            title: "Welcome to enlightend",
            body: "A mobile-first reading app for Hindu sacred stories — Ramayana, Mahabharata, Krishna, Shiva, Devi, and the Sages. 503 stories across 6 collections, with new prose added regularly. Stories without full text yet are shown honestly as \"Coming soon.\"",
            significance: "Every chapter pairs its narrative with a dedicated significance section — the dharmic meaning, never folded into the story. Other retellings give you what happened; enlightend also tells you why it matters.",
            cta: "Let's go",
            usesLibraryPalette: false
        ),
        TourStep(
            id: 2,
            title: "The Library",
            body: "Stories are grouped by epic in traditional reading order. Each card shows the section, title, description, and your reading progress. Tap any story to open its chapters.",
            significance: "Progress always reads against the whole tradition, not just what's written. This is a physical library metaphor — you see the full shelf, the gaps, and your place on it.",
            cta: "Continue",
            usesLibraryPalette: true
        ),
        TourStep(
            id: 3,
            title: "The Reading Experience",
            body: "Chapters open in a distraction-free reader with generous line-height and a drop cap. Character names are tappable links. Later chapters show a one-line recap so you never lose the thread.",
            significance: "The Significance callout (saffron wash, left border) is the app's signature component — reserved exclusively for dharmic meaning, with the same visual weight as the narrative itself.",
            cta: "Continue",
            usesLibraryPalette: false,
            showExcerpt: true
        ),
        TourStep(
            id: 4,
            title: "My Journey",
            body: "Journey tracks your path through the tradition — story by story. Each shows a state marker: unread, in-progress, completed, or planned. Summary stats show stories completed, chapters read, and days returned this month.",
            significance: "No streaks, badges, or confetti. My Journey tracks progress the way a bookmark does — with the warmth and reverence of a well-worn shelf.",
            cta: "Continue",
            usesLibraryPalette: false
        ),
        TourStep(
            id: 5,
            title: "Your Space",
            body: "Profile is your personal corner: choose an avatar, adjust text size, and change your password. The chat assistant — the diya button at the bottom-right — answers questions about stories, characters, or where to start. It won't remember your reading history, only what you type.",
            significance: "Every preference is per-account and intentional — no system-detected dark mode, no auto-scaling. You choose how you read; the app adapts to you.",
            cta: "Start Reading",
            usesLibraryPalette: false,
            showDarkToggle: true
        )
    ]

    private var current: TourStep { steps[step - 1] }
    private var isLast: Bool { step == steps.count }
    private var progress: Double { Double(step) / Double(steps.count) }

    // Every non-libraryPalette step now follows LibraryPalette.isDark
    // (the app's real theme flag, see LibraryPalette.swift) instead of
    // being permanently dark-styled via a hardcoded Theme.Colors.kajal —
    // otherwise the dark-mode toggle on step 5 would persist the theme
    // but never actually show it changing anywhere in the tour itself.
    private var bgColor: Color {
        current.usesLibraryPalette
            ? LibraryPalette.bgScreen
            : (LibraryPalette.isDark ? Theme.Colors.kajal : Theme.Colors.paper)
    }
    private var textPrimary: Color {
        current.usesLibraryPalette
            ? LibraryPalette.textPrimary
            : (LibraryPalette.isDark ? Theme.Colors.paper : Theme.Colors.ink)
    }
    private var textSecondary: Color {
        current.usesLibraryPalette
            ? LibraryPalette.textSecondary
            : (LibraryPalette.isDark ? Theme.Colors.paper.opacity(0.65) : Theme.Colors.inkSoft)
    }
    private var textMuted: Color {
        current.usesLibraryPalette
            ? LibraryPalette.textMuted
            : (LibraryPalette.isDark ? Theme.Colors.paper.opacity(0.4) : Theme.Colors.inkFaint)
    }
    private var accent: Color {
        current.usesLibraryPalette
            ? LibraryPalette.accent
            : (LibraryPalette.isDark ? Theme.Colors.saffron : Theme.Colors.maroon)
    }
    // The tour panel's own solid background — distinct from `cardBg`
    // below, which is meant for the smaller chips/buttons sitting on
    // top of this. The previous version used `cardBg` (an 8%-opacity
    // tint meant for those small chips) for the whole panel too, which
    // left it reading as nearly transparent over the dimmed backdrop.
    private var panelBg: Color {
        current.usesLibraryPalette
            ? LibraryPalette.bgCard
            : (LibraryPalette.isDark ? Theme.Colors.ink : Theme.Colors.paperRaised)
    }
    private var cardBg: Color {
        current.usesLibraryPalette
            ? LibraryPalette.bgCardRaised
            : (LibraryPalette.isDark ? Theme.Colors.paper.opacity(0.08) : Theme.Colors.ink.opacity(0.05))
    }
    private var cardBorder: Color {
        current.usesLibraryPalette
            ? LibraryPalette.hairlineStrong
            : (LibraryPalette.isDark ? Theme.Colors.paper.opacity(0.16) : Theme.Colors.ink.opacity(0.12))
    }
    private var sigBg: Color {
        current.usesLibraryPalette
            ? LibraryPalette.bgCard
            : (LibraryPalette.isDark ? Theme.Colors.saffron.opacity(0.15) : Theme.Colors.saffronWash)
    }
    private var sigBorder: Color {
        current.usesLibraryPalette ? LibraryPalette.hairline : Theme.Colors.saffron.opacity(0.3)
    }
    private var sigText: Color {
        current.usesLibraryPalette
            ? LibraryPalette.textPrimary
            : (LibraryPalette.isDark ? Theme.Colors.paper : Theme.Colors.ink)
    }
    private var sigHeading: Color {
        current.usesLibraryPalette
            ? LibraryPalette.accent
            : (LibraryPalette.isDark ? Theme.Colors.saffron : Theme.Colors.saffronText)
    }

    enum Direction { case forward, backward }

    var body: some View {
        ZStack {
            // Dimmed overlay
            bgColor.opacity(0.72)
                .ignoresSafeArea()
                .onTapGesture { /* swallow */ }

            // Tour panel
            VStack(spacing: 0) {
                panelContent
                    .id(panelID)
                    .transition(
                        .asymmetric(
                            insertion: direction == .forward ? .move(edge: .trailing).combined(with: .opacity) : .move(edge: .leading).combined(with: .opacity),
                            removal: direction == .forward ? .move(edge: .leading).combined(with: .opacity) : .move(edge: .trailing).combined(with: .opacity)
                        )
                    )

                // Progress indicator (fixed at top of panel)
                progressBar
            }
            .frame(maxWidth: 520) // iPad-friendly
            .padding(.horizontal, 20)
        }
        .gesture(
            DragGesture(minimumDistance: 50, coordinateSpace: .local)
                .onChanged { value in
                    if touchStart == nil { touchStart = value.startLocation }
                }
                .onEnded { value in
                    guard let start = touchStart else { return }
                    let dx = value.location.x - start.x
                    let dy = value.location.y - start.y
                    touchStart = nil
                    if abs(dx) > abs(dy) * 1.5 && abs(dx) > 50 {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                            if dx < 0 { goNext() } else { goPrev() }
                        }
                    }
                }
        )
        .onAppear { panelID += 1 } // Ensure fresh panel on appear
    }

    private var progressBar: some View {
        VStack(spacing: 10) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(cardBorder)
                        .frame(height: 4)
                    Capsule()
                        .fill(accent)
                        .frame(width: geo.size.width * progress, height: 4)
                        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: progress)
                }
            }
            .frame(height: 4)

            HStack(spacing: 8) {
                ForEach(steps.indices, id: \.self) { i in
                    Circle()
                        .fill(i < step ? accent : cardBorder)
                        .frame(width: 8, height: 8)
                        .overlay(
                            i + 1 == step ?
                            Circle().stroke(accent, lineWidth: 2).frame(width: 12, height: 12) : nil
                        )
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: step)
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 20)
        .padding(.bottom, 8)
    }

    private var panelContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Close button (top-right)
                HStack {
                    Spacer()
                    Button { skip() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(textMuted)
                            .frame(width: 36, height: 36)
                            .background(cardBg)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(cardBorder, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Skip tour")
                }
                .padding(.top, 8)

                // Step header
                VStack(alignment: .leading, spacing: 8) {
                    Text("Step \(step) of \(steps.count)")
                        .font(current.usesLibraryPalette ? LibraryPalette.Font.interSemiBold(11) : Theme.Font.label())
                        .tracking(1.2)
                        .foregroundStyle(textMuted)

                    Text(current.title)
                        .font(current.usesLibraryPalette ? LibraryPalette.Font.frauncesMedium(24) : Theme.Font.title())
                        .foregroundStyle(textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                // Body
                VStack(alignment: .leading, spacing: 16) {
                    Text(current.body)
                        .font(current.usesLibraryPalette ? LibraryPalette.Font.interRegular(15) : Theme.Font.body())
                        .foregroundStyle(textSecondary)
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)

                    // Step 3: Inline reader excerpt
                    if current.showExcerpt {
                        excerptCard
                    }

                    // Step 5: Working dark mode toggle
                    if current.showDarkToggle {
                        darkModeToggleCard
                    }
                }

                // Significance callout
                Text(current.significance)
                    .font(current.usesLibraryPalette ? LibraryPalette.Font.interRegular(14) : Theme.Font.body())
                    .foregroundStyle(sigText)
                    .lineSpacing(4)
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(sigBg)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(sigBorder, lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                // Navigation
                HStack(spacing: 12) {
                    if !isLast {
                        Button("Skip tour") { skip() }
                            .font(current.usesLibraryPalette ? LibraryPalette.Font.interMedium(14) : Theme.Font.body())
                            .foregroundStyle(textMuted)

                        if step > 1 {
                            Button { goPrev() } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "chevron.left")
                                    Text("Back")
                                }
                                .font(current.usesLibraryPalette ? LibraryPalette.Font.interSemiBold(15) : Theme.Font.body())
                                .frame(maxWidth: .infinity)
                            }
                            .padding(.vertical, 16)
                            .background(cardBg)
                            .foregroundStyle(textPrimary)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(cardBorder, lineWidth: 1))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }

                    Button { goNext() } label: {
                        Text(current.cta)
                            .font(current.usesLibraryPalette ? LibraryPalette.Font.interSemiBold(15) : Theme.Font.body())
                            .frame(maxWidth: .infinity)
                    }
                    .padding(.vertical, 16)
                    .background(accent)
                    .foregroundStyle(current.usesLibraryPalette ? LibraryPalette.accentTextOn : .white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
            .padding(24)
        }
        .frame(maxHeight: UIScreen.main.bounds.height * 0.85)
        .background(panelBg)
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(cardBorder, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.3), radius: 40, x: 0, y: 20)
    }

    private var excerptCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("He flew like an arrow loosed from the bow of the wind itself, his shadow racing across the waves beneath him. The ocean trembled at his approach, and the fishes scattered from his path like stars from a comet.")
                .font(current.usesLibraryPalette ? LibraryPalette.Font.frauncesMedium(16) : Theme.Font.body())
                .foregroundStyle(textPrimary)
                .lineSpacing(6)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 4)

            Text("Significance")
                .font(current.usesLibraryPalette ? LibraryPalette.Font.interSemiBold(10.5) : Theme.Font.label())
                .tracking(1.2)
                .foregroundStyle(sigHeading)

            Text("The leap across the ocean is traditionally read as the power that awakens when one remembers one's own forgotten divinity.")
                .font(current.usesLibraryPalette ? LibraryPalette.Font.frauncesMediumItalic(14) : Theme.Font.body())
                .foregroundStyle(sigText)
                .lineSpacing(4)
        }
        .padding(18)
        .background(cardBg)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(cardBorder, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var darkModeToggleCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Dark mode")
                        .font(current.usesLibraryPalette ? LibraryPalette.Font.interSemiBold(15) : Theme.Font.body())
                        .foregroundStyle(textPrimary)
                    Text("Read by lamp-light instead of paper. Try it — the whole app changes right now.")
                        .font(current.usesLibraryPalette ? LibraryPalette.Font.interRegular(12.5) : Theme.Font.label())
                        .foregroundStyle(textMuted)
                }
                Spacer()
                Toggle("", isOn: $previewDark)
                    .labelsHidden()
                    .toggleStyle(.switch)
                    .tint(accent)
                    .onChange(of: previewDark) { newValue in
                        // Apply immediately, everywhere — this is the
                        // same flag every LibraryPalette color reads, so
                        // flipping it re-colors the whole app (including
                        // the rest of this tour) the moment the toggle
                        // moves, without waiting on the network request
                        // below to complete.
                        LibraryPalette.isDark = newValue
                        (UIApplication.shared.connectedScenes.first as? UIWindowScene)?.windows.first?.overrideUserInterfaceStyle = newValue ? .dark : .light
                        // Persist to server if signed in
                        if case .signedIn = auth.status {
                            Task { try? await auth.updateProfile(theme: newValue ? AppTheme.dark : AppTheme.light) }
                        }
                    }
            }
        }
        .padding(18)
        .background(cardBg)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(cardBorder, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func goNext() {
        if step < steps.count {
            direction = .forward
            panelID += 1
            step += 1
        } else {
            finishTour()
        }
    }

    private func goPrev() {
        guard step > 1 else { return }
        direction = .backward
        panelID += 1
        step -= 1
    }

    private func skip() {
        UserDefaults.standard.set(true, forKey: "enlightend-tour-completed")
        isPresented = false
    }

    private func finishTour() {
        UserDefaults.standard.set(true, forKey: "enlightend-tour-completed")
        isPresented = false

        // Deep-link to first chapter of first story with content
        Task {
            do {
                let stories = try await APIClient.shared.stories()
                guard let first = stories.first(where: { $0.contentStatus != .planned }) else { return }
                if let chapter = first.progress.lastReadChapterId {
                    navPath = [.chapter(id: chapter)]
                    deepLink.pendingRoute = nil
                } else {
                    let detail = try await APIClient.shared.story(id: first.id)
                    if let chapter = detail.chapters.first?.id {
                        navPath = [.chapter(id: chapter)]
                        deepLink.pendingRoute = nil
                    }
                }
            } catch {
                // Stay on LibraryHub — fine
            }
        }
    }
}

// MARK: - TourStep model

private struct TourStep {
    let id: Int
    let title: String
    let body: String
    let significance: String
    let cta: String
    let usesLibraryPalette: Bool
    var showExcerpt: Bool = false
    var showDarkToggle: Bool = false
}

// MARK: - Tour Trigger (add to ProfileView or wherever you want "Restart Tour" button)

struct TourTrigger: View {
    @Binding var showTour: Bool
    @Binding var navPath: [LibraryRoute]
    @EnvironmentObject var auth: AuthStore
    @EnvironmentObject var deepLink: DeepLinkStore

    var body: some View {
        if showTour {
            AppTour(
                isPresented: $showTour,
                navPath: $navPath
            )
            .environmentObject(auth)
            .environmentObject(deepLink)
        }
    }
}

// MARK: - UserDefaults key

extension UserDefaults {
    static var hasCompletedTour: Bool {
        get { standard.bool(forKey: "enlightend-tour-completed") }
        set { standard.set(newValue, forKey: "enlightend-tour-completed") }
    }
}