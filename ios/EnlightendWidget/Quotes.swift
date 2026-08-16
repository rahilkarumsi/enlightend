import Foundation

// A hand-picked set of short lines pulled verbatim from the app's own
// written chapters (server/content/stories/*.js) — mostly from each
// chapter's "significance" section, since that's where the writing is
// already dense, aphoristic, and short by design. Nothing here is
// invented or paraphrased; every string is an exact substring of real
// app content, chosen for reading well completely out of context —
// the actual editorial bar for a pull-quote, not just "short enough."
//
// Bundled directly in the widget extension rather than fetched live:
// the extension has no session cookie to call the API with (same
// constraint as ContinueReadingSnapshot), and a quote widget gains
// nothing from being dynamic — these lines don't go stale.
enum Quotes {
    static let all: [String] = [
        "We are made to be reminded; self-knowledge, in this telling, is a gift passed between beings.",
        "Nothing outside her changed — only the story she accepted about what the facts meant.",
        "Lakshman's love says: for you I will burn the rules.",
        "Kausalya's love learns to bless what it cannot bear.",
        "Power, the image says, is safest in the hands of the one who demonstrably does not want it.",
        "Adharma at its most intelligent does not oppose our duties; it arranges them against each other.",
        "Despair, the epic keeps insisting, is almost always based on false information.",
        "Tyranny's suppressed truths do not disappear; they change armies.",
        "The sandals come off the throne, and no transfer of authority in world literature costs less blood.",
        "The tyrant builds the cell in which God chooses to be born.",
        "God is born in a prison: no circumstance is closed to him.",
        "Born at midnight, at the turning of the dark: the worst hour is the hinge of rescue.",
        "Devaki and Vasudeva cannot nurse a cosmic form; they can nurse a baby.",
        "To love God as a son who must be fed is presented as no lesser path than to know him as God.",
        "Silence in the presence of cruelty, the story says, is not neutrality.",
        "In this tradition, love outlasts the body that first carried it.",
        "What the tyrant will not count is what counts him out.",
        "By the laws of hospitality it is Yama who incurs the debt, Death who must apologize, Death who owes.",
        "Faith proven completely still costs something real, even when it is finally, decisively vindicated.",
        "The bridge is the epic's great image of collective dharma.",
        "The breaking of the bow is the epic's great image of the meeting between worthiness and destiny.",
    ]

    /// Deterministic, not random: the same quote holds for a given
    /// calendar day (device-local) regardless of how many times the
    /// timeline reloads, so it reads as "today's quote" rather than
    /// flickering between entries. Rotates to the next one at midnight.
    static func forDate(_ date: Date) -> String {
        let dayNumber = Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 0
        let index = ((dayNumber % all.count) + all.count) % all.count
        return all[index]
    }
}
