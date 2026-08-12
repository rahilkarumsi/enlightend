import Foundation

// A hardcoded festival date table, not an algorithmic Hindu-calendar
// calculation. Festival dates follow the lunisolar Vikrama Samvat
// calendar and genuinely can't be computed reliably on-device without
// a real panchang engine (sunrise-based tithi boundaries, regional
// variation) — a wrong date is worse than no banner at all for
// something this quiet, so a small verified table is the safer
// choice. Covers 2026–2028; needs a manual refresh once it runs out
// (silence beyond the table's last year is the correct failure mode,
// not a guess).
//
// Krishna Janmashtami has a genuine one-day Smarta/Vaishnava split in
// most years (e.g. Sept 3 vs Sept 4, 2026) — this table uses the
// Vaishnava/ISKCON date, the more common one among diaspora Hindus,
// this app's primary audience.
//
// Navratri's end date is approximated as a fixed 9-calendar-day span
// from Ghatasthapana (start + 8 days) rather than the exact Navami
// tithi, which can occasionally fall a day earlier or later — close
// enough for a banner that just needs to know "sometime in this
// window," not for anyone's actual observance.
//
// Dates sourced from drikpanchang.com (New Delhi) in August 2026.
struct FestivalWindow {
    let title: String
    let blurb: String
    let route: LibraryRoute
    fileprivate let start: DateComponents
    fileprivate let end: DateComponents
}

enum FestivalCalendar {
    static let windows: [FestivalWindow] = [
        // 2026
        window("Maha Shivaratri", shivaratriBlurb, .story(id: "the-hunter-of-shivaratri"), 2026, 2, 15),
        window("Ram Navami", ramNavamiBlurb, .story(id: "rams-birth-and-youth"), 2026, 3, 26),
        window("Guru Purnima", guruPurnimaBlurb, .story(id: "vyasa-and-ganesha"), 2026, 7, 29),
        window("Krishna Janmashtami", janmashtamiBlurb, .story(id: "the-birth-of-krishna"), 2026, 9, 4),
        window("Ganesh Chaturthi", ganeshChaturthiBlurb, .story(id: "the-birth-of-ganesha"), 2026, 9, 14),
        window("Navratri", navratriBlurb, .story(id: "mahishasura-mardini"), 2026, 10, 11, endMonth: 10, endDay: 19),
        window("Diwali", diwaliBlurb, .story(id: "ram-and-sitas-return-and-coronation"), 2026, 11, 8),

        // 2027
        window("Maha Shivaratri", shivaratriBlurb, .story(id: "the-hunter-of-shivaratri"), 2027, 3, 6),
        window("Ram Navami", ramNavamiBlurb, .story(id: "rams-birth-and-youth"), 2027, 4, 15),
        window("Guru Purnima", guruPurnimaBlurb, .story(id: "vyasa-and-ganesha"), 2027, 7, 18),
        window("Krishna Janmashtami", janmashtamiBlurb, .story(id: "the-birth-of-krishna"), 2027, 8, 25),
        window("Ganesh Chaturthi", ganeshChaturthiBlurb, .story(id: "the-birth-of-ganesha"), 2027, 9, 4),
        window("Navratri", navratriBlurb, .story(id: "mahishasura-mardini"), 2027, 9, 30, endMonth: 10, endDay: 8),
        window("Diwali", diwaliBlurb, .story(id: "ram-and-sitas-return-and-coronation"), 2027, 10, 29),

        // 2028
        window("Maha Shivaratri", shivaratriBlurb, .story(id: "the-hunter-of-shivaratri"), 2028, 2, 23),
        window("Ram Navami", ramNavamiBlurb, .story(id: "rams-birth-and-youth"), 2028, 4, 3),
        window("Guru Purnima", guruPurnimaBlurb, .story(id: "vyasa-and-ganesha"), 2028, 7, 6),
        window("Krishna Janmashtami", janmashtamiBlurb, .story(id: "the-birth-of-krishna"), 2028, 8, 13),
        window("Ganesh Chaturthi", ganeshChaturthiBlurb, .story(id: "the-birth-of-ganesha"), 2028, 8, 23),
        window("Navratri", navratriBlurb, .story(id: "mahishasura-mardini"), 2028, 9, 19, endMonth: 9, endDay: 27),
        window("Diwali", diwaliBlurb, .story(id: "ram-and-sitas-return-and-coronation"), 2028, 10, 17),
    ]

    // Returns the festival covering today, if any — nil on every
    // ordinary day, which is most days by design.
    static func today(calendar: Calendar = .current, now: Date = Date()) -> FestivalWindow? {
        let startOfToday = calendar.startOfDay(for: now)
        for window in windows {
            guard let start = calendar.date(from: window.start),
                  let end = calendar.date(from: window.end) else { continue }
            if startOfToday >= calendar.startOfDay(for: start) && startOfToday <= calendar.startOfDay(for: end) {
                return window
            }
        }
        return nil
    }

    // MARK: - Blurbs (one line each, warm and matter-of-fact — the
    // register of someone mentioning it in passing, not a banner ad)

    private static let shivaratriBlurb =
        "Tonight is Shivaratri — the story of a hunter who kept its vigil without even meaning to."
    private static let ramNavamiBlurb =
        "Today marks Ram's birth — a quiet day to revisit where his story begins."
    private static let guruPurnimaBlurb =
        "Guru Purnima honors the teacher in every tradition — a fitting day for the story of Vyasa and Ganesha."
    private static let janmashtamiBlurb =
        "Krishna's birthday — the story of the night he was born."
    private static let ganeshChaturthiBlurb =
        "Ganesh Chaturthi — a fitting day for the story of how he came to be."
    private static let navratriBlurb =
        "Nine nights for the Devi in her many forms — Mahishasura Mardini tells the story they remember."
    private static let diwaliBlurb =
        "Diwali — the night Ayodhya lit lamps for Ram's return."

    private static func window(
        _ title: String, _ blurb: String, _ route: LibraryRoute,
        _ year: Int, _ month: Int, _ day: Int,
        endMonth: Int? = nil, endDay: Int? = nil
    ) -> FestivalWindow {
        FestivalWindow(
            title: title,
            blurb: blurb,
            route: route,
            start: DateComponents(year: year, month: month, day: day),
            end: DateComponents(year: year, month: endMonth ?? month, day: endDay ?? day)
        )
    }
}
