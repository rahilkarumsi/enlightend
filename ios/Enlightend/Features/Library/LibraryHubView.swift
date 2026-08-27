import SwiftUI
import WidgetKit

// Rebuilt to match a user-provided HTML mockup exactly: LibraryPalette
// (a dedicated warm-dark palette, close cousin of but distinct from
// Theme.Colors) and Fraunces/Inter in place of Charter, scoped to
// this one screen — see Design/LibraryPalette.swift for why this
// isn't folded into the app-wide theme.
//
// Each collection card now has three real states driven by actual
// completion, not fake content: >=50% written shows kanda chips (real
// section names, not placeholders) and a solid CTA; 20–49% shows the
// 7-dot meter with an outline CTA; under 20% would dim the card
// entirely with a "Coming soon" badge and no CTA — no real collection
// is that empty today, but the state exists and will activate the
// moment one is.
//
// Note: the top-right circle shows the mockup's decorative diya mark
// rather than the user's avatar — visual fidelity to this spec took
// priority. It now pushes LibraryRoute.profile just like every other
// story/collection card pushes its own real route onto the shared nav
// stack (see LibraryRoute.swift).
struct LibraryHubView: View {
    @EnvironmentObject private var auth: AuthStore
    @EnvironmentObject private var deepLink: DeepLinkStore

    @State private var stories: [Story]?
    @State private var loadError: String?
    @State private var currentSegmentID: String?
    @State private var navPath: [LibraryRoute] = []
    @State private var showTour = false
    @State private var showSearch = false
    @State private var activeGlossaryEntry: GlossaryEntry?
    @State private var flameIntensity: Double = 0

    private static let epicDescriptions: [String: String] = [
        "Ramayana": "Ram's fourteen years in exile, the abduction of Sita, and the war fought to bring her home: the story that shaped how an entire civilization understands duty, loyalty, and love.",
        "Mahabharata": "The rivalry between the Pandavas and Kauravas, the Bhagavad Gita, and the war at Kurukshetra that decided the fate of dharma itself.",
        "Krishna": "From a mischievous, butter-stealing child in Vrindavan to the charioteer who delivers the Gita: the many lives of Vishnu's most beloved avatar.",
        "Shiva": "The ascetic on the mountain and the husband, father, and destroyer who cannot stay apart from the world for long: stories of the god who contains every contradiction.",
        "Devi": "The goddess as warrior, mother, and the fierce power beneath every other god's own strength, told across her many names and her many forms.",
        "Sages & Devotees": "The rishis, saints, and devotees who carried this whole tradition forward, through teaching, through devotion, and sometimes through defiance.",
    ]

    struct CollectionSummary: Identifiable {
        var id: String { epic }
        let epic: String
        var total = 0
        var written = 0
        var completed = 0
        var sections: [String] = []
    }

    private var collections: [CollectionSummary] {
        guard let stories else { return [] }
        var byEpic: [String: CollectionSummary] = [:]
        var order: [String] = []
        for story in stories {
            if byEpic[story.epic] == nil {
                byEpic[story.epic] = CollectionSummary(epic: story.epic)
                order.append(story.epic)
            }
            byEpic[story.epic]!.total += 1
            if story.contentStatus != .planned { byEpic[story.epic]!.written += 1 }
            let p = story.progress
            if p.totalChapters > 0 && p.completedChapters >= p.totalChapters {
                byEpic[story.epic]!.completed += 1
            }
            if !byEpic[story.epic]!.sections.contains(story.section) {
                byEpic[story.epic]!.sections.append(story.section)
            }
        }
        return order.compactMap { byEpic[$0] }
    }

    private var continueReading: Story? {
        stories?.first {
            let p = $0.progress
            let finished = p.totalChapters > 0 && p.completedChapters >= p.totalChapters
            return p.openedChapters > 0 && !finished
        }
    }

    // nil on every ordinary day, which is most days by design. Even
    // though every entry in FestivalCalendar is verified written at
    // the time it's added, this cross-checks against the real,
    // currently-loaded catalog so a future catalog change can never
    // silently point today's banner at a "Coming soon" story.
    private var todaysFestival: FestivalWindow? {
        guard let festival = FestivalCalendar.today() else { return nil }
        if case .story(let id) = festival.route {
            guard let story = stories?.first(where: { $0.id == id }), story.contentStatus != .planned else {
                return nil
            }
        }
        return festival
    }

    var body: some View {
        NavigationStack(path: $navPath) {
            ZStack {
                LibraryPalette.bgScreen.ignoresSafeArea()

                if let loadError {
                    Text(loadError)
                        .font(LibraryPalette.Font.interRegular(14))
                        .foregroundStyle(LibraryPalette.textPrimary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if stories == nil {
                    ProgressView().tint(LibraryPalette.accent)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 0) {
                            header
                            if let continueReading {
                                continueCard(continueReading)
                                    .padding(.bottom, 20)
                            }
                            sadhanaCard
                                .padding(.bottom, 24)
                            if let todaysFestival {
                                TodaysStoryBanner(festival: todaysFestival)
                                    .padding(.bottom, 26)
                            }
                            sectionLabel("Epics")
                            ForEach(collections) { summary in
                                EpicCard(
                                    summary: summary,
                                    description: Self.epicDescriptions[summary.epic] ?? ""
                                )
                                .padding(.bottom, 16)
                            }

                            sectionLabel("Quizzes").padding(.top, 10)
                            quizzesCard
                        }
                        .padding(.top, 8)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 40)
                    }
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: LibraryRoute.self) { route in
                switch route {
                case .collection(let epic):
                    CollectionDetailView(epic: epic, allStories: stories ?? [])
                case .story(let id):
                    StoryDetailView(storyId: id)
                case .chapter(let id):
                    ChapterReaderView(chapterId: id, navPath: $navPath)
                case .character(let id):
                    CharacterDetailView(characterId: id)
                case .profile:
                    ProfileView(stories: stories ?? [], flameIntensity: flameIntensity)
                case .quizzes:
                    QuizzesListView()
                case .quiz(let storyId):
                    QuizView(storyId: storyId)
                case .accountDetails:
                    AccountDetailsView()
                case .notifications:
                    NotificationsView()
                case .about:
                    AboutView(stories: stories ?? [])
                case .journal:
                    JournalView()
                case .sadhanaPaths:
                    SadhanaListView()
                case .sadhana(let id):
                    SadhanaDetailView(pathId: id)
                case .tour:
                    Color.clear.onAppear {
                        UserDefaults.hasCompletedTour = false
                        showTour = true
                        navPath.removeLast()
                    }
                }
            }
            // Attached to the NavigationStack itself (outside its trailing
            // closure), not the Hub's own inner ZStack — a pushed destination
            // replaces the ZStack's content entirely, so an overlay attached
            // there would have vanished the moment a reader left the Hub.
            // Anchored here it stays visible across every pushed screen, the
            // same way ChatWidget.tsx stays mounted alongside <Outlet> in
            // App.tsx for the whole signed-in web app.
            .overlay(alignment: .bottomTrailing) {
                ChatToggleButton()
            }
            .overlay(alignment: .center) {
                if showTour {
                    AppTour(
                        isPresented: $showTour,
                        navPath: $navPath
                    )
                    .environmentObject(auth)
                    .environmentObject(deepLink)
                }
            }
            .sheet(isPresented: $showSearch) {
                DharmicSearchView(
                    stories: stories ?? [],
                    onSelectRoute: { route in
                        navPath.append(route)
                    },
                    onSelectGlossary: { entry in
                        activeGlossaryEntry = entry
                    }
                )
            }
            .sheet(item: $activeGlossaryEntry) { entry in
                DharmicGlossSheet(entry: entry)
                    .presentationDetents([.fraction(0.55), .medium])
                    .presentationDragIndicator(.visible)
            }
            .task { await load() }
            .onAppear {
                consumePendingDeepLink()
                if !UserDefaults.hasCompletedTour {
                    // Small delay so the launch animation can finish first
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                        showTour = true
                    }
                }
            }
            .onChange(of: deepLink.pendingRoute) { consumePendingDeepLink() }
        }
    }

    // Handles both a cold launch via the widget (the route is already
    // set by the time this view first appears) and an already-running
    // app (the widget is tapped while LibraryHubView is live, firing
    // onChange instead). Either path lands here.
    private func consumePendingDeepLink() {
        guard let route = deepLink.pendingRoute else { return }
        navPath = [route]
        deepLink.pendingRoute = nil
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text("enlightend")
                    .font(LibraryPalette.Font.frauncesMedium(22))
                    .foregroundStyle(LibraryPalette.textPrimary)
                Text("Hindu sacred stories, told in full")
                    .font(LibraryPalette.Font.frauncesMediumItalic(12.5))
                    .foregroundStyle(LibraryPalette.textMuted)
            }
            Spacer()
            HStack(spacing: 8) {
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    showSearch = true
                } label: {
                    Circle()
                        .fill(LibraryPalette.bgCardRaised)
                        .overlay(Circle().stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
                        .frame(width: 34, height: 34)
                        .overlay(
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(LibraryPalette.textSecondary)
                        )
                }
                .buttonStyle(.plain)

                NavigationLink(value: LibraryRoute.journal) {
                    Circle()
                        .fill(LibraryPalette.bgCardRaised)
                        .overlay(Circle().stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
                        .frame(width: 34, height: 34)
                        .overlay(
                            Image(systemName: "book.pages")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(LibraryPalette.textSecondary)
                        )
                }
                .buttonStyle(.plain)

                NavigationLink(value: LibraryRoute.profile) {
                    Circle()
                        .fill(LibraryPalette.bgCardRaised)
                        .overlay(Circle().stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
                        .frame(width: 34, height: 34)
                        .overlay(EngagementFlame(size: 18, intensity: flameIntensity))
                }
            }
        }
        .padding(.vertical, 18)
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text.uppercased())
            .font(LibraryPalette.Font.interSemiBold(11))
            .tracking(1.2)
            .foregroundStyle(LibraryPalette.textMuted)
            .padding(.bottom, 10)
    }

    private func continueCard(_ story: Story) -> some View {
        let destination: LibraryRoute = story.progress.lastReadChapterId.map { .chapter(id: $0) }
            ?? .story(id: story.id)

        return NavigationLink(value: destination) {
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 10)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: 0x4A3323), Color(hex: 0x2E2013)],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    .frame(width: 40, height: 40)
                    .overlay(DiyaFlame().fill(LibraryPalette.accent).frame(width: 18, height: 18))

                VStack(alignment: .leading, spacing: 2) {
                    Text("CONTINUE READING")
                        .font(LibraryPalette.Font.interSemiBold(10.5))
                        .tracking(0.8)
                        .foregroundStyle(LibraryPalette.accent)
                    Text(story.title)
                        .font(LibraryPalette.Font.frauncesMedium(15.5))
                        .foregroundStyle(LibraryPalette.textPrimary)
                        .lineLimit(1)
                        .truncationMode(.tail)
                    Text("\(story.epic) · \(story.section)")
                        .font(LibraryPalette.Font.interRegular(12))
                        .foregroundStyle(LibraryPalette.textSecondary)
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(LibraryPalette.textSecondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(LibraryPalette.bgCardRaised)
            .overlay(
                RoundedRectangle(cornerRadius: 16).stroke(LibraryPalette.hairlineStrong, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }

    private var sadhanaCard: some View {
        NavigationLink(value: LibraryRoute.sadhanaPaths) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(LibraryPalette.accent.opacity(0.12))
                        .frame(width: 40, height: 40)
                    DiyaFlame()
                        .fill(LibraryPalette.accent)
                        .frame(width: 16, height: 16)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("THEMATIC SADHANA")
                        .font(LibraryPalette.Font.interSemiBold(10))
                        .tracking(1.0)
                        .foregroundStyle(LibraryPalette.accent)

                    Text("7-Day Guided Reading Paths")
                        .font(LibraryPalette.Font.frauncesMedium(15.5))
                        .foregroundStyle(LibraryPalette.textPrimary)

                    Text("Curated journeys uniting sacred stories across epics.")
                        .font(LibraryPalette.Font.interRegular(12))
                        .foregroundStyle(LibraryPalette.textMuted)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(LibraryPalette.textMuted)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(LibraryPalette.bgCardRaised)
            .overlay(
                RoundedRectangle(cornerRadius: 16).stroke(LibraryPalette.hairlineStrong, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }

    private var quizzesCard: some View {
        NavigationLink(value: LibraryRoute.quizzes) {
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 10)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: 0x4A3323), Color(hex: 0x2E2013)],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    .frame(width: 40, height: 40)
                    .overlay(
                        Image(systemName: "checkmark.seal")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(LibraryPalette.accent)
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text("Test what stayed with you")
                        .font(LibraryPalette.Font.frauncesMedium(15.5))
                        .foregroundStyle(LibraryPalette.textPrimary)
                    Text("One quiz for every story written in full")
                        .font(LibraryPalette.Font.interRegular(12))
                        .foregroundStyle(LibraryPalette.textSecondary)
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(LibraryPalette.textSecondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(LibraryPalette.bgCardRaised)
            .overlay(
                RoundedRectangle(cornerRadius: 16).stroke(LibraryPalette.hairlineStrong, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }

    private func load() async {
        do {
            stories = try await APIClient.shared.stories()
            updateContinueReadingWidget()
        } catch {
            loadError = error.localizedDescription
        }
        if let intensity = try? await APIClient.shared.flame().intensity {
            flameIntensity = intensity
            SharedStore.saveFlame(FlameSnapshot(intensity: intensity))
            WidgetCenter.shared.reloadTimelines(ofKind: "EngagementFlameWidget")
        }
    }

    // Snapshots the same `continueReading` state this screen already
    // shows in its own continueCard into the App Group's shared
    // UserDefaults, then nudges WidgetKit to pick it up immediately —
    // the widget process has no other way to learn this changed (see
    // Shared/ContinueReadingSnapshot.swift for why).
    private func updateContinueReadingWidget() {
        defer { WidgetCenter.shared.reloadTimelines(ofKind: "ContinueReadingWidget") }

        guard let story = continueReading else {
            SharedStore.saveContinueReading(nil)
            return
        }
        let kind: String
        let id: String
        if let chapterId = story.progress.lastReadChapterId {
            kind = "chapter"
            id = chapterId
        } else {
            kind = "story"
            id = story.id
        }
        SharedStore.saveContinueReading(
            ContinueReadingSnapshot(
                storyTitle: story.title,
                epic: story.epic,
                section: story.section,
                completedChapters: story.progress.completedChapters,
                totalChapters: story.progress.totalChapters,
                deepLinkKind: kind,
                deepLinkId: id
            )
        )
    }
}

// MARK: - Today's story banner

// Deliberately quieter than continueCard or quizzesCard — muted icon,
// no accent color, no chevron shouting "tap me." Meant to read like
// something mentioned in passing, not a promotional banner: present
// only on the handful of days a year it's true, gone the rest of the
// time, and easy to scroll past if you're not interested.
private struct TodaysStoryBanner: View {
    let festival: FestivalWindow

    var body: some View {
        NavigationLink(value: festival.route) {
            HStack(alignment: .top, spacing: 12) {
                DiyaFlame()
                    .fill(LibraryPalette.textMuted)
                    .frame(width: 12, height: 12)
                    .padding(.top, 4)

                VStack(alignment: .leading, spacing: 4) {
                    Text(festival.title.uppercased())
                        .font(LibraryPalette.Font.interSemiBold(10.5))
                        .tracking(0.8)
                        .foregroundStyle(LibraryPalette.textMuted)
                    Text(festival.blurb)
                        .font(LibraryPalette.Font.frauncesMediumItalic(13.5))
                        .foregroundStyle(LibraryPalette.textSecondary)
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 8)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(LibraryPalette.bgCard)
            .overlay(
                RoundedRectangle(cornerRadius: 14).stroke(LibraryPalette.hairline, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Epic card

private enum EpicTier {
    case primary, secondary, comingSoon

    static func forFraction(_ f: Double) -> EpicTier {
        if f >= 0.5 { return .primary }
        if f >= 0.2 { return .secondary }
        return .comingSoon
    }
}

private struct EpicCard: View {
    let summary: LibraryHubView.CollectionSummary
    let description: String

    private var fraction: Double {
        summary.total > 0 ? Double(summary.written) / Double(summary.total) : 0
    }

    private var tier: EpicTier { .forFraction(fraction) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if tier == .comingSoon {
                Text("COMING SOON")
                    .font(LibraryPalette.Font.interSemiBold(10.5))
                    .tracking(0.6)
                    .foregroundStyle(LibraryPalette.textMuted)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 3)
                    .background(LibraryPalette.hairline)
                    .clipShape(Capsule())
                    .padding(.bottom, 10)
            }

            Text(summary.epic)
                .font(LibraryPalette.Font.frauncesMedium(24))
                .foregroundStyle(LibraryPalette.textPrimary)
                .padding(.bottom, 8)

            Text(description)
                .font(LibraryPalette.Font.interRegular(13.5))
                .lineSpacing(6)
                .foregroundStyle(LibraryPalette.textSecondary)
                .padding(.bottom, tier == .comingSoon ? 0 : 14)

            if tier == .primary {
                kandaRow.padding(.bottom, 16)
            }

            if tier != .comingSoon {
                lampRow.padding(.bottom, 14)

                NavigationLink(value: LibraryRoute.collection(epic: summary.epic)) {
                    Text(tier == .primary ? "See the rest of the stories" : "Continue exploring")
                        .font(LibraryPalette.Font.interSemiBold(14.5))
                        .frame(maxWidth: .infinity)
                }
                .padding(.vertical, 13)
                .background(tier == .primary ? LibraryPalette.accent : Color.clear)
                .foregroundStyle(tier == .primary ? LibraryPalette.accentTextOn : LibraryPalette.textSecondary)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(tier == .primary ? Color.clear : LibraryPalette.hairlineStrong, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 18)
        .background(LibraryPalette.bgCard)
        .overlay(
            RoundedRectangle(cornerRadius: 18).stroke(LibraryPalette.hairline, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .opacity(tier == .comingSoon ? 0.55 : 1)
    }

    private var kandaRow: some View {
        let shown = Array(summary.sections.prefix(3))
        let extra = summary.sections.count - shown.count
        return FlowLayout {
            ForEach(shown, id: \.self) { section in
                chip(section)
            }
            if extra > 0 {
                chip("+\(extra) more")
            }
        }
    }

    private func chip(_ text: String) -> some View {
        Text(text)
            .font(LibraryPalette.Font.interRegular(11))
            .foregroundStyle(LibraryPalette.textSecondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(LibraryPalette.hairline)
            .overlay(Capsule().stroke(LibraryPalette.hairline, lineWidth: 1))
            .clipShape(Capsule())
    }

    private var lampRow: some View {
        let litCount = min(7, Int((fraction * 7).rounded()))
        return HStack(spacing: 5) {
            ForEach(0..<7, id: \.self) { i in
                Circle()
                    .fill(i < litCount ? LibraryPalette.lampLit : LibraryPalette.lampUnlit)
                    .frame(width: 7, height: 7)
            }
            Text("\(summary.written) of \(summary.total) written")
                .font(LibraryPalette.Font.interRegular(11.5))
                .foregroundStyle(LibraryPalette.textMuted)
                .padding(.leading, 6)
        }
    }
}

// MARK: - Diya icon (replicates the mockup's inline SVG paths)

struct DiyaFlame: Shape {
    func path(in rect: CGRect) -> Path {
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: x / 24 * rect.width, y: y / 24 * rect.height)
        }
        var path = Path()
        path.move(to: pt(12, 3))
        path.addCurve(to: pt(10, 9), control1: pt(12, 6), control2: pt(10, 6.5))
        path.addCurve(to: pt(12, 11), control1: pt(10, 10.5), control2: pt(10.9, 11))
        path.addCurve(to: pt(14, 9), control1: pt(13.1, 11), control2: pt(14, 10.5))
        path.addCurve(to: pt(12, 3), control1: pt(14, 6.5), control2: pt(12, 6))
        path.closeSubpath()
        return path
    }
}

struct DiyaBowl: Shape {
    func path(in rect: CGRect) -> Path {
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: x / 24 * rect.width, y: y / 24 * rect.height)
        }
        var path = Path()
        path.move(to: pt(4, 15))
        path.addCurve(to: pt(12, 12.5), control1: pt(4, 13), control2: pt(7, 12.5))
        path.addCurve(to: pt(20, 15), control1: pt(17, 12.5), control2: pt(20, 13))
        path.addCurve(to: pt(12, 19.5), control1: pt(20, 17.5), control2: pt(16.5, 19.5))
        path.addCurve(to: pt(4, 15), control1: pt(7.5, 19.5), control2: pt(4, 17.5))
        path.closeSubpath()
        return path
    }
}

struct DiyaIcon: View {
    var body: some View {
        ZStack {
            DiyaBowl().stroke(LibraryPalette.accent, lineWidth: 1.3)
            DiyaFlame().fill(LibraryPalette.accent)
        }
    }
}
