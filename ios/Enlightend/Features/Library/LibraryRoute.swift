import Foundation

// Every screen reachable from the Library hub pushes onto one shared
// NavigationStack path using this single Hashable route type, rather
// than mixing untyped String/UUID values per screen. Chapter-to-
// chapter navigation (prev/next/finish) REPLACES the top `.chapter`
// entry rather than pushing a new one, so reading through an entire
// story's chapters doesn't grow the back-stack unboundedly — back
// from any chapter always lands on that chapter's StoryDetail.
enum LibraryRoute: Hashable {
    case collection(epic: String)
    case story(id: String)
    case chapter(id: String)
    case character(id: String)
    case profile
    case quizzes
    case quiz(storyId: String)
    case accountDetails
    case notifications
    case about
    case journal
    case sadhanaPaths
    case sadhana(id: String)
    case tour
}
