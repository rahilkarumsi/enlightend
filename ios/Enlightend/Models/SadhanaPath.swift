import Foundation

public struct SadhanaDay: Identifiable, Hashable, Codable {
    public var id: String { "\(day)-\(chapterId)" }
    public let day: Int
    public let title: String
    public let contemplationFocus: String
    public let chapterId: String
    public let storyId: String
    public let storyTitle: String
    public let epic: String
    public var isCompleted: Bool?

    public init(
        day: Int,
        title: String,
        contemplationFocus: String,
        chapterId: String,
        storyId: String,
        storyTitle: String,
        epic: String,
        isCompleted: Bool? = false
    ) {
        self.day = day
        self.title = title
        self.contemplationFocus = contemplationFocus
        self.chapterId = chapterId
        self.storyId = storyId
        self.storyTitle = storyTitle
        self.epic = epic
        self.isCompleted = isCompleted
    }
}

public struct SadhanaPath: Identifiable, Hashable, Codable {
    public let id: String
    public let title: String
    public let subtitle: String
    public let description: String
    public let theme: String
    public let mandalaSymbol: String
    public let durationDays: Int
    public var completedDays: Int
    public var isCompleted: Bool
    public var currentDay: Int
    public var days: [SadhanaDay]

    public init(
        id: String,
        title: String,
        subtitle: String,
        description: String,
        theme: String,
        mandalaSymbol: String,
        durationDays: Int,
        completedDays: Int,
        isCompleted: Bool,
        currentDay: Int,
        days: [SadhanaDay]
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.description = description
        self.theme = theme
        self.mandalaSymbol = mandalaSymbol
        self.durationDays = durationDays
        self.completedDays = completedDays
        self.isCompleted = isCompleted
        self.currentDay = currentDay
        self.days = days
    }

    public static let fallbackPaths: [SadhanaPath] = [
        SadhanaPath(
            id: "dharma-in-dilemma",
            title: "Dharma in Moral Dilemma",
            subtitle: "7 days of navigating impossible choices, vows, and conscience",
            description: "Dharma is rarely simple. Step through seven pivotal moments across the Mahabharata where virtuous souls confronted irreconcilable duties—vows of celibacy, humiliation in court, the riddle of death, hidden lineage, and war against one's own elders.",
            theme: "Moral Duty & Conscience",
            mandalaSymbol: "☸️",
            durationDays: 7,
            completedDays: 0,
            isCompleted: false,
            currentDay: 1,
            days: [
                SadhanaDay(day: 1, title: "The Renounced Crown & The Unyielding Vow", contemplationFocus: "When does a sacred vow liberate you, and when does it become a cage that blinds you to compassion?", chapterId: "bhishmas-terrible-vow--1", storyId: "bhishmas-terrible-vow", storyTitle: "Bhishma's Terrible Vow", epic: "Mahabharata"),
                SadhanaDay(day: 2, title: "A Question No Elder Would Answer", contemplationFocus: "Where in your world do powerful institutions hide behind technical legality while ethics are violated?", chapterId: "draupadis-question--1", storyId: "draupadis-question", storyTitle: "Draupadi's Question and the Attempted Disrobing", epic: "Mahabharata"),
                SadhanaDay(day: 3, title: "The Lake of Death and the Riddles of Living", contemplationFocus: "What wonder of life do you live inside right now without noticing its impermanence?", chapterId: "the-yakshas-questions--2", storyId: "the-yakshas-questions", storyTitle: "The Yaksha's Questions", epic: "Mahabharata"),
                SadhanaDay(day: 4, title: "The Secret Lineage & Unbroken Loyalty", contemplationFocus: "When gratitude binds you to a flawed patron, how do you balance loyalty against universal righteousness?", chapterId: "krishna-reveals-himself-to-karna--1", storyId: "krishna-reveals-himself-to-karna", storyTitle: "Krishna Reveals Himself to Karna", epic: "Mahabharata"),
                SadhanaDay(day: 5, title: "The Bow Sinks: Compassion or Collapse", contemplationFocus: "Are you holding back from necessary action out of true non-violence or out of personal fear and sorrow?", chapterId: "arjunas-despair-and-the-gita--1", storyId: "arjunas-despair-and-the-gita", storyTitle: "Arjuna's Despair and the Song of the Lord", epic: "Mahabharata"),
                SadhanaDay(day: 6, title: "Action Without Attachment to Fruits", contemplationFocus: "What work must you do today purely for its own sake, releasing the need to control its outcome?", chapterId: "arjunas-despair-and-the-gita--2", storyId: "arjunas-despair-and-the-gita", storyTitle: "Arjuna's Despair and the Song of the Lord", epic: "Mahabharata"),
                SadhanaDay(day: 7, title: "The Law of Unintended Harm", contemplationFocus: "How does awareness of cause and effect change the way you judge past mistakes—your own and others'?", chapterId: "mandavya-the-impaled-sage--1", storyId: "mandavya-the-impaled-sage", storyTitle: "Mandavya and the Justice of Dharma", epic: "Mahabharata")
            ]
        ),
        SadhanaPath(
            id: "path-of-pure-devotion",
            title: "The Path of Pure Devotion (Bhakti Marga)",
            subtitle: "7 days walking with supreme bhaktas across forest, sea, and cosmic fire",
            description: "Bhakti asks for no scholarship or high birth—only complete sincerity. Journey with Shabari tasting each fruit, Hanuman crossing the ocean with Rama's name, and child Prahlada standing unmoved before tyranny.",
            theme: "Surrender & Love",
            mandalaSymbol: "🪷",
            durationDays: 7,
            completedDays: 0,
            isCompleted: false,
            currentDay: 1,
            days: [
                SadhanaDay(day: 1, title: "The Hermit's Sweet Berries", contemplationFocus: "What humble offering can you bring to your spiritual path today with pure love instead of formal ritual?", chapterId: "kabandha-and-shabari--2", storyId: "kabandha-and-shabari", storyTitle: "Kabandha and Shabari", epic: "Ramayana"),
                SadhanaDay(day: 2, title: "Remembering Inner Strength for the Divine", contemplationFocus: "What latent spiritual strength have you forgotten in yourself that is waiting to be awakened in service?", chapterId: "hanumans-leap-to-lanka--2", storyId: "hanumans-leap-to-lanka", storyTitle: "Hanuman's Leap to Lanka", epic: "Ramayana"),
                SadhanaDay(day: 3, title: "Finding the Mother in the Grove of Sorrow", contemplationFocus: "How do you remain an emissary of hope and solace to someone enduring a deep trial?", chapterId: "hanumans-search-and-meeting-with-sita--1", storyId: "hanumans-search-and-meeting-with-sita", storyTitle: "Hanuman's Search and Meeting with Sita", epic: "Ramayana"),
                SadhanaDay(day: 4, title: "The Faith That Sees God Everywhere", contemplationFocus: "If the Divine is present in every pillar and atom of life, what does it mean to face fear without trembling?", chapterId: "prahlada-and-narasimha--1", storyId: "prahlada-and-narasimha", storyTitle: "Prahlada and Narasimha", epic: "Krishna"),
                SadhanaDay(day: 5, title: "Neither Man Nor Beast: The Timeless Shield", contemplationFocus: "When outer boundaries dissolve, what remains unshakeable at your core?", chapterId: "prahlada-and-narasimha--2", storyId: "prahlada-and-narasimha", storyTitle: "Prahlada and Narasimha", epic: "Krishna"),
                SadhanaDay(day: 6, title: "The Midnight River and Transmuted Chains", contemplationFocus: "How does surrender transform obstacles into doorways when you trust the flow of higher will?", chapterId: "the-birth-of-krishna--1", storyId: "the-birth-of-krishna", storyTitle: "The Birth of Krishna", epic: "Krishna"),
                SadhanaDay(day: 7, title: "The Only Boon: To Sing the Name", contemplationFocus: "If granted any wish by eternity, what would your soul truly ask for?", chapterId: "hanumans-boon-of-immortality--1", storyId: "hanumans-boon-of-immortality", storyTitle: "Hanuman's Boon of Eternal Devotion", epic: "Ramayana")
            ]
        ),
        SadhanaPath(
            id: "shakti-divine-feminine",
            title: "Shakti: The Divine Feminine",
            subtitle: "7 days exploring primordial power, fiercest grace, and enduring resilience",
            description: "Shakti is the dynamic energy without which the universe remains unmanifest. Explore the cosmic radiance of Durga, the unshakeable tapasya of Parvati, the sacrificial dignity of Sita, and the blazing dignity of Draupadi.",
            theme: "Sacred Power & Motherhood",
            mandalaSymbol: "🔱",
            durationDays: 7,
            completedDays: 0,
            isCompleted: false,
            currentDay: 1,
            days: [
                SadhanaDay(day: 1, title: "A Procession Like No Other", contemplationFocus: "What false social pretenses must you peel away to embrace authentic union and devotion?", chapterId: "the-marriage-of-shiva-and-parvati--1", storyId: "the-marriage-of-shiva-and-parvati", storyTitle: "The Marriage of Shiva and Parvati", epic: "Shiva"),
                SadhanaDay(day: 2, title: "The Merged Light of All the Gods", contemplationFocus: "When fragmented virtues unite in single-minded focus, what insurmountable challenge becomes conquerable?", chapterId: "mahishasura-mardini--1", storyId: "mahishasura-mardini", storyTitle: "Mahishasura Mardini: The Rise of Durga", epic: "Devi"),
                SadhanaDay(day: 3, title: "The Piercing Trident of Truth", contemplationFocus: "What deceptive illusion or ego-shape are you being asked to confront and conquer within?", chapterId: "mahishasura-mardini--2", storyId: "mahishasura-mardini", storyTitle: "Mahishasura Mardini: The Rise of Durga", epic: "Devi"),
                SadhanaDay(day: 4, title: "Born of the Sacred Altar", contemplationFocus: "How can adversity and fire be transmuted into regal sovereignty and unwavering courage?", chapterId: "draupadis-swayamvara--1", storyId: "draupadis-swayamvara", storyTitle: "Draupadi's Swayamvara", epic: "Mahabharata"),
                SadhanaDay(day: 5, title: "The Golden Deer and the Forest Boundary", contemplationFocus: "Where in your life do glittering illusions draw you away from your true sanctuary?", chapterId: "the-abduction-of-sita--1", storyId: "the-abduction-of-sita", storyTitle: "The Abduction of Sita", epic: "Ramayana"),
                SadhanaDay(day: 6, title: "The Lap of the Earth", contemplationFocus: "When the world fails to recognize your truth, how do you find peace in the quiet witness of nature?", chapterId: "sita-returns-to-the-earth--1", storyId: "sita-returns-to-the-earth", storyTitle: "Sita Returns to the Earth", epic: "Ramayana"),
                SadhanaDay(day: 7, title: "The Inexhaustible Vessel", contemplationFocus: "In moments of scarcity, what spiritual nourishment sustains you and those in your care?", chapterId: "the-akshaya-patra--1", storyId: "the-akshaya-patra", storyTitle: "Draupadi's Akshaya Patra", epic: "Krishna")
            ]
        ),
        SadhanaPath(
            id: "mastering-mind-and-ego",
            title: "Mastering Mind, Ego & Illusion",
            subtitle: "7 days meditating on humility, conquering desire, and transcending mortality",
            description: "The greatest battlefield lies within the human consciousness. Sit with Shiva drinking the poison of existence, burning away Kama's arrows of impulse, and testing the archer's pride in the high mountains.",
            theme: "Meditation & Transcendence",
            mandalaSymbol: "🏹",
            durationDays: 7,
            completedDays: 0,
            isCompleted: false,
            currentDay: 1,
            days: [
                SadhanaDay(day: 1, title: "The Burning of Compulsive Desire", contemplationFocus: "How do you quiet restless desires to enter still, centered awareness?", chapterId: "shiva-and-kama--1", storyId: "shiva-and-kama", storyTitle: "Shiva and Kama: The Burning of Desire", epic: "Shiva"),
                SadhanaDay(day: 2, title: "The Boar and the Broken Pride of the Archer", contemplationFocus: "What skill or achievement in your life requires you to bow your pride before the ultimate source?", chapterId: "shiva-as-the-hunter--1", storyId: "shiva-as-the-hunter", storyTitle: "Shiva as the Hunter: The Test of Arjuna", epic: "Shiva"),
                SadhanaDay(day: 3, title: "Solitary Penance in the Heights", contemplationFocus: "What discipline are you ready to commit to in silence without seeking applause?", chapterId: "arjunas-tapasya-and-pashupatastra--1", storyId: "arjunas-tapasya-and-pashupatastra", storyTitle: "Arjuna's Tapasya and the Pashupatastra", epic: "Mahabharata"),
                SadhanaDay(day: 4, title: "Holding the Cosmic Poison", contemplationFocus: "Can you hold space for negativity or grief in your throat without swallowing it into bitterness or spitting it out onto others?", chapterId: "neelakantha-shiva-drinks-the-poison--1", storyId: "neelakantha-shiva-drinks-the-poison", storyTitle: "Neelakantha: Shiva Drinks the Poison", epic: "Shiva"),
                SadhanaDay(day: 5, title: "Severing the Arrogant Fifth Face", contemplationFocus: "Which face of your self-importance needs to be gently dissolved by ruthless humility?", chapterId: "bhairava-and-brahmas-head--1", storyId: "bhairava-and-brahmas-head", storyTitle: "Bhairava: Shiva's Fierce Form and the Beheading of Brahma", epic: "Shiva"),
                SadhanaDay(day: 6, title: "The Curse of Deception", contemplationFocus: "Why is inner truthfulness essential to sustaining any power or knowledge you acquire?", chapterId: "karna-and-parashurama--1", storyId: "karna-and-parashurama", storyTitle: "Karna and Parashurama", epic: "Mahabharata"),
                SadhanaDay(day: 7, title: "Unconscious Grace in the Bilva Tree", contemplationFocus: "How can even your stumbling, imperfect efforts be met by unexpected grace?", chapterId: "the-hunter-of-shivaratri--1", storyId: "the-hunter-of-shivaratri", storyTitle: "The Hunter of Shivaratri", epic: "Shiva")
            ]
        )
    ]
}
