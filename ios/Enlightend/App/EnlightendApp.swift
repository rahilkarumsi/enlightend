import SwiftUI

@main
struct EnlightendApp: App {
    @StateObject private var auth = AuthStore()
    @StateObject private var deepLink = DeepLinkStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(auth)
                .environmentObject(deepLink)
                .onOpenURL { url in
                    deepLink.handle(url)
                }
        }
    }
}

// Mirrors main.tsx's RequireAuth/RedirectIfAuthed split at the router
// root: check the session once on launch, then show Login or the
// signed-in app depending on the result.
struct RootView: View {
    @EnvironmentObject private var auth: AuthStore
    @State private var showLaunchAnimation = true

    // Onboarding is being rebuilt screen by screen:
    //   1. Greeting — typed intro + name capture (done)
    //   2. ReturningUserCheck — new vs. returning branch (done)
    //   3. SignupMethodChooser — Apple/Phone shown as "SOON"; Email
    //      expands inline into a real, working signup form that calls
    //      AuthStore.signup directly (done)
    //   3.5. Post-signup personalization (Interest, then Age) — shown
    //      only right after a fresh signup, not after signing in to
    //      an existing account, matching the reference. Answers are
    //      saved to UserDefaults, not the backend — the user table has
    //      no columns for them yet; syncing to the account is its own
    //      future step.
    //   4. The dark, capsule-styled sign-IN form is still to come —
    //      "Yes, sign in" currently falls through to the old
    //      light-mode LoginView as a placeholder.
    @State private var onboardingStage: OnboardingStage = .greeting
    @State private var capturedName = ""
    @State private var postSignupStage: PostSignupStage?

    enum OnboardingStage {
        case greeting
        case returningCheck
        case signupChooser
        case login
    }

    enum PostSignupStage {
        case interest
        case age
    }

    var body: some View {
        ZStack {
            Group {
                switch auth.status {
                case .checking:
                    ZStack {
                        Theme.Colors.paper.ignoresSafeArea()
                        ProgressView().tint(Theme.Colors.maroon)
                    }
                case .signedOut:
                    switch onboardingStage {
                    case .greeting:
                        GreetingView(launchAnimationDone: !showLaunchAnimation) { name in
                            capturedName = name
                            onboardingStage = .returningCheck
                        }
                    case .returningCheck:
                        ReturningUserCheckView(
                            name: capturedName,
                            onNew: { onboardingStage = .signupChooser },
                            onReturning: { onboardingStage = .login }
                        )
                    case .signupChooser:
                        SignupMethodChooserView(
                            displayName: capturedName,
                            onBack: { onboardingStage = .returningCheck },
                            onAlreadyHaveAccount: { onboardingStage = .login },
                            onSignupSucceeded: { postSignupStage = .interest }
                        )
                    case .login:
                        LoginView()
                    }
                case .signedIn:
                    switch postSignupStage {
                    case .interest:
                        InterestQuestionView { interest in
                            UserDefaults.standard.set(interest.rawValue, forKey: "onboarding.interest")
                            postSignupStage = .age
                        }
                    case .age:
                        AgeQuestionView { age in
                            UserDefaults.standard.set(age, forKey: "onboarding.age")
                            postSignupStage = nil
                        }
                    case nil:
                        if case .signedIn(let user) = auth.status {
                            LibraryHubView()
                                .id(user.theme)
                                .preferredColorScheme(user.theme == .dark ? .dark : .light)
                        } else {
                            LibraryHubView()
                        }
                    }
                }
            }
            .task { await auth.checkSession() }

            // Runs in parallel with the auth check above rather than
            // blocking on it, so the dissolve reveals whatever state
            // has already resolved underneath by the time it finishes.
            if showLaunchAnimation {
                LaunchAnimationView { showLaunchAnimation = false }
                    .transition(.identity)
            }
        }
    }
}
