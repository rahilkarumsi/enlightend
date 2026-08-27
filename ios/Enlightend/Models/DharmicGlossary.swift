import Foundation

public struct GlossaryEntry: Identifiable, Hashable, Sendable {
    public let id: String
    public let term: String
    public let sanskrit: String
    public let iast: String
    public let phonetic: String
    public let category: String
    public let definition: String
    public let dharmicSignificance: String
    public let aliases: [String]

    public init(
        id: String,
        term: String,
        sanskrit: String,
        iast: String = "",
        phonetic: String = "",
        category: String,
        definition: String,
        dharmicSignificance: String,
        aliases: [String] = []
    ) {
        self.id = id
        self.term = term
        self.sanskrit = sanskrit
        self.iast = iast
        self.phonetic = phonetic
        self.category = category
        self.definition = definition
        self.dharmicSignificance = dharmicSignificance
        self.aliases = aliases
    }
}

public enum DharmicGlossary {
    public static let allTerms: [GlossaryEntry] = [
        GlossaryEntry(
            id: "dharma",
            term: "Dharma",
            sanskrit: "धर्म",
            category: "Philosophy",
            definition: "Cosmic order, sacred duty, moral law, and the righteous path that sustains creation.",
            dharmicSignificance: "Derived from 'dhri' (to uphold). In Hindu thought, dharma is the living harmony that prevents the universe from collapsing into chaos.",
            aliases: ["dharmic", "dharmas"]
        ),
        GlossaryEntry(
            id: "svadharma",
            term: "Svadharma",
            sanskrit: "स्वधर्म",
            category: "Philosophy",
            definition: "One's personal, inherent duty aligned with one's inborn nature and life station.",
            dharmicSignificance: "As taught by Krishna in the Gita: 'Better is one's own dharma, though imperfect, than the dharma of another well-performed.'",
            aliases: ["swadharma"]
        ),
        GlossaryEntry(
            id: "karma",
            term: "Karma",
            sanskrit: "कर्म",
            category: "Philosophy",
            definition: "Intentional action and its inevitable consequence across lifetimes.",
            dharmicSignificance: "The natural moral physics of the universe through which the soul learns, purifies, and evolves.",
            aliases: ["karmic"]
        ),
        GlossaryEntry(
            id: "moksha",
            term: "Moksha",
            sanskrit: "मोक्ष",
            category: "Philosophy",
            definition: "Ultimate spiritual liberation, the cessation of rebirth, and union with the Supreme.",
            dharmicSignificance: "The supreme goal of human life (purushartha), where the illusion of separateness dissolves into divine unity.",
            aliases: ["mukti"]
        ),
        GlossaryEntry(
            id: "samsara",
            term: "Samsara",
            sanskrit: "संसार",
            category: "Philosophy",
            definition: "The continuous cycle of birth, death, and rebirth driven by desire and ignorance.",
            dharmicSignificance: "The arena in which individual souls experience the fruits of karma until they awaken to their true divine identity.",
            aliases: ["transmigration"]
        ),
        GlossaryEntry(
            id: "maya",
            term: "Maya",
            sanskrit: "माया",
            category: "Philosophy",
            definition: "The divine creative power that projects the empirical universe and veils the underlying reality of Brahman.",
            dharmicSignificance: "Through maya, the one transcendent Supreme manifests as the wondrous diversity of names and forms.",
            aliases: ["delusion"]
        ),
        GlossaryEntry(
            id: "tapasya",
            term: "Tapasya",
            sanskrit: "तपस्या",
            category: "Tradition",
            definition: "Intense spiritual discipline, focused austerity, and inner heat generated through meditation.",
            dharmicSignificance: "From 'tap' (to burn or glow). Tapas burns away impurities and generates immense spiritual energy.",
            aliases: ["tapas", "austerities", "austerity"]
        ),
        GlossaryEntry(
            id: "brahman",
            term: "Brahman",
            sanskrit: "ब्रह्मन्",
            category: "Philosophy",
            definition: "The unmanifest, infinite, eternal ground of all existence; the supreme Absolute.",
            dharmicSignificance: "Described in the Upanishads as Truth, Consciousness, and Bliss (Sat-Chit-Ananda).",
            aliases: ["the absolute"]
        ),
        GlossaryEntry(
            id: "atman",
            term: "Atman",
            sanskrit: "आत्मन्",
            category: "Philosophy",
            definition: "The eternal, immortal inner Self residing within all conscious beings.",
            dharmicSignificance: "Unlike the perishable body or changing mind, Atman is pure divine awareness.",
            aliases: ["true self"]
        ),
        GlossaryEntry(
            id: "samadhi",
            term: "Samadhi",
            sanskrit: "समाधि",
            category: "Tradition",
            definition: "The highest state of meditative absorption and direct communion with the Divine.",
            dharmicSignificance: "The culmination of meditation where the observer, the process of observing, and the observed unite.",
            aliases: []
        ),
        GlossaryEntry(
            id: "bhakti",
            term: "Bhakti",
            sanskrit: "भक्ति",
            category: "Tradition",
            definition: "Loving devotion, selfless adoration, and emotional surrender to God.",
            dharmicSignificance: "Celebrated across the Bhagavata and Gita as the sweet, direct path accessible to all seekers.",
            aliases: ["devotion"]
        ),
        GlossaryEntry(
            id: "avatar",
            term: "Avatar",
            sanskrit: "अवतार",
            category: "Philosophy",
            definition: "A deliberate descent of the Divine into earthly embodiment to restore balance and dharma.",
            dharmicSignificance: "As Krishna declares in Gita 4:7-8, the Divine manifests age after age to protect virtue and uphold righteousness.",
            aliases: ["avatara", "incarnation"]
        ),
        GlossaryEntry(
            id: "brahmastra",
            term: "Brahmastra",
            sanskrit: "ब्रह्मास्त्र",
            category: "Weapon",
            definition: "The supreme celestial weapon of Lord Brahma; an irresistible, cataclysmic divine missile.",
            dharmicSignificance: "Invoked with sacred mantras, it causes cosmic imbalance and was sworn never to be unleashed against lesser foes.",
            aliases: ["brahmashira"]
        ),
        GlossaryEntry(
            id: "pashupatastra",
            term: "Pashupatastra",
            sanskrit: "पाशुपतास्त्र",
            category: "Weapon",
            definition: "Lord Shiva's ultimate celestial weapon capable of total universal dissolution.",
            dharmicSignificance: "Bestowed upon Arjuna atop Mount Kailasha, its use was strictly forbidden against ordinary mortals.",
            aliases: ["pashupata"]
        ),
        GlossaryEntry(
            id: "sudarshana",
            term: "Sudarshana Chakra",
            sanskrit: "सुदर्शन चक्र",
            category: "Weapon",
            definition: "Lord Vishnu's spinning celestial discus of pure auspicious vision and righteousness.",
            dharmicSignificance: "Representing cosmic time and dynamic universal law, it annihilates falsehood and protects devotees.",
            aliases: ["discus"]
        ),
        GlossaryEntry(
            id: "gandiva",
            term: "Gandiva",
            sanskrit: "गाण्डीव",
            category: "Weapon",
            definition: "The divine celestial bow bestowed upon Arjuna by Agni and Varuna.",
            dharmicSignificance: "Fashioned by Lord Brahma with 108 divine strings, emitting thunderous reverberations across Kurukshetra.",
            aliases: []
        ),
        GlossaryEntry(
            id: "chakravyuha",
            term: "Chakravyuha",
            sanskrit: "चक्रव्यूह",
            category: "Weapon",
            definition: "The intricate, rotating multi-layered wheel military formation deployed on Kurukshetra.",
            dharmicSignificance: "A deadly spinning military labyrinth breached by the youthful hero Abhimanyu with tragic, immortal valor.",
            aliases: ["padmavyuha"]
        ),
        GlossaryEntry(
            id: "yajna",
            term: "Yajna",
            sanskrit: "यज्ञ",
            category: "Ritual",
            definition: "Sacred Vedic fire ritual of offering, sacrifice, and cosmic alignment.",
            dharmicSignificance: "The living bridge between humanity and celestial principles, sustaining cosmic reciprocity.",
            aliases: ["yagya", "sacrifice", "havan"]
        ),
        GlossaryEntry(
            id: "ashvamedha",
            term: "Ashvamedha",
            sanskrit: "अश्वमेध",
            category: "Ritual",
            definition: "The grand royal horse sacrifice undertaken by an ancient sovereign to establish righteous empire.",
            dharmicSignificance: "A consecrated white stallion wandered freely for a year, testing sovereignty and concluding in widespread charity.",
            aliases: ["horse sacrifice"]
        ),
        GlossaryEntry(
            id: "rajasuya",
            term: "Rajasuya",
            sanskrit: "राजसूय",
            category: "Ritual",
            definition: "The great consecration sacrifice establishing an emperor's dharmic paramountcy.",
            dharmicSignificance: "Performed by righteous kings like Yudhishthira, recognizing Krishna as supreme among all assembled.",
            aliases: []
        ),
        GlossaryEntry(
            id: "swayamvara",
            term: "Swayamvara",
            sanskrit: "स्वयंवर",
            category: "Tradition",
            definition: "The ancient practice wherein a noble maiden freely chooses her bridegroom from assembled suitors.",
            dharmicSignificance: "Literally 'self-choice.' Famous swayamvaras—such as Sita's and Draupadi's—mark pivotal turning points in Itihasa.",
            aliases: ["swayamvar"]
        ),
        GlossaryEntry(
            id: "tirtha",
            term: "Tirtha",
            sanskrit: "तीर्थ",
            category: "Tradition",
            definition: "A sacred spiritual crossing place or pilgrimage site where the divine is readily felt.",
            dharmicSignificance: "A spiritual threshold on riverbanks or mountains where seekers cross over the waters of delusion.",
            aliases: ["pilgrimage"]
        ),
        GlossaryEntry(
            id: "prasad",
            term: "Prasad",
            sanskrit: "प्रसाद",
            category: "Ritual",
            definition: "Blessed food or grace offered to a deity with pure love and distributed among devotees.",
            dharmicSignificance: "Literally 'divine grace.' Tasting prasad cleanses the mind of worldly hunger with divine sweetness.",
            aliases: ["prasada"]
        ),
        GlossaryEntry(
            id: "itihasa",
            term: "Itihasa",
            sanskrit: "इतिहास",
            category: "Tradition",
            definition: "Sacred historical narrative ('thus indeed it was'), comprising the Ramayana and Mahabharata.",
            dharmicSignificance: "Records real cosmic events through which seekers understand the subtleties of dharma under crisis.",
            aliases: ["epics"]
        ),
        GlossaryEntry(
            id: "purana",
            term: "Purana",
            sanskrit: "पुराण",
            category: "Tradition",
            definition: "Ancient sacred scriptures preserving cosmologies, divine genealogies, and devotional parables.",
            dharmicSignificance: "Translates abstract Vedic wisdom into accessible stories of divine compassion and triumph.",
            aliases: ["puranas"]
        ),
    ]

    private static let lookup: [String: GlossaryEntry] = {
        var map: [String: GlossaryEntry] = [:]
        for entry in allTerms {
            map[entry.id.lowercased()] = entry
            map[entry.term.lowercased()] = entry
            for alias in entry.aliases {
                map[alias.lowercased()] = entry
            }
        }
        return map
    }()

    public static func entry(for query: String) -> GlossaryEntry? {
        lookup[query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()]
    }
}
