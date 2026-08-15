// RAMAYANA catalog. The 8 entries marked GENERATED already have full content
// in ../stories/01..08 and are UNCHANGED — do not edit their ids. The rest
// are new: 4 GENERATED this session (the Kishkindha Kanda gap), the rest
// PLANNED (left for a future batch — Uttara Kanda is intentionally
// deprioritized since the user flagged it as needing fact-check first).
const SRC = "Based on Valmiki's Ramayana";

export const ramayana = [
  // --- Bala Kanda ---
  {
    id: "rams-birth-and-youth",
    title: "Ram's Birth and Youth",
    epic: "Ramayana",
    section: "Bala Kanda",
    sectionSequence: 1,
    sequence: 1,
    description:
      "Covers: the birth of Ram and his brothers, Vishwamitra comes for Ram, the slaying of Tataka, guarding the sage's yajna, the redemption of Ahalya, Sita's swayamvara and the breaking of Shiva's bow, and the challenge of Parashurama.",
    sourceAttribution: SRC,
    reviewFlag: null,
    characterIds: ["ram", "dasharatha", "lakshman", "bharata", "vishvamitra", "sita", "kaikeyi", "parashurama"],
  },
  // --- Ayodhya Kanda ---
  {
    id: "the-exile-begins",
    title: "The Exile Begins",
    epic: "Ramayana",
    section: "Ayodhya Kanda",
    sectionSequence: 2,
    sequence: 1,
    description:
      "Covers: Kaikeyi's two boons, Dasharatha's grief and the exile begins, Guha the boatman and crossing the Ganga, and Bharata's plea and the sandals on the throne.",
    sourceAttribution: SRC,
    reviewFlag: null,
    characterIds: ["ram", "sita", "lakshman", "dasharatha", "kaikeyi", "bharata"],
  },
  // --- Aranya Kanda ---
  {
    id: "the-abduction-of-sita",
    title: "The Abduction of Sita",
    epic: "Ramayana",
    section: "Aranya Kanda",
    sectionSequence: 3,
    sequence: 1,
    description:
      "Covers: life at Panchavati, Shurpanakha's humiliation, the battle with Khara and Dushana, the golden deer, the abduction of Sita, and Jatayu's sacrifice.",
    sourceAttribution: SRC,
    reviewFlag: null,
    characterIds: ["ram", "sita", "lakshman", "ravana", "jatayu"],
  },
  {
    id: "kabandha-and-shabari",
    title: "Kabandha and Shabari",
    epic: "Ramayana",
    section: "Aranya Kanda",
    sectionSequence: 3,
    sequence: 2,
    description:
      "Grieving and lost after Jatayu's death, Ram and Lakshman free a monstrous trapped soul and are guided onward by an aged ascetic whose devotion outlasts a lifetime of waiting.",
    sourceAttribution: SRC,
    reviewFlag: null,
    characterIds: ["ram", "lakshman"],
  },
  // --- Kishkindha Kanda ---
  {
    id: "hanuman-and-sugriva-alliance",
    title: "The Meeting with Hanuman and the Alliance with Sugriva",
    epic: "Ramayana",
    section: "Kishkindha Kanda",
    sectionSequence: 4,
    sequence: 1,
    description:
      "A vanara minister approaches the grieving princes in disguise, and a fire-sworn friendship is struck between an exiled king and an exiled prince, each with something the other needs.",
    sourceAttribution: SRC,
    reviewFlag: null,
    characterIds: ["hanuman", "sugriva", "ram", "lakshman"],
  },
  {
    id: "the-fall-of-vali",
    title: "The Fall of Vali",
    epic: "Ramayana",
    section: "Kishkindha Kanda",
    sectionSequence: 4,
    sequence: 2,
    description:
      "Ram fulfills his pact with Sugriva by killing Vali from concealment — one of the epic's most morally debated acts — and the tradition preserves both Vali's dying rebuke and Ram's full defense.",
    sourceAttribution: SRC,
    reviewFlag:
      "Vali's killing is among the most debated ethical episodes in the entire epic; commentators across centuries disagree sharply on whether Ram's justification is fully persuasive. Present both sides fairly.",
    characterIds: ["ram", "sugriva", "lakshman"],
  },
  {
    id: "sampatis-guidance",
    title: "The Search Parties and Sampati's Guidance",
    epic: "Ramayana",
    section: "Kishkindha Kanda",
    sectionSequence: 4,
    sequence: 3,
    description:
      "Sugriva's armies scatter to the four directions; the southern search party's mission nearly ends in despair inside a hidden cave, until an old, wingless eagle changes everything.",
    sourceAttribution: SRC,
    reviewFlag: null,
    characterIds: ["hanuman", "sugriva", "jambavan"],
  },
  {
    id: "hanumans-childhood",
    title: "Hanuman's Childhood: The Boy Who Reached for the Sun",
    epic: "Ramayana",
    section: "Kishkindha Kanda",
    sectionSequence: 4,
    sequence: 4,
    description:
      "Long before the leap to Lanka, an infant vanara mistook the rising sun for fruit — the origin story behind the powers Jambavan later has to remind Hanuman he carries.",
    sourceAttribution: SRC,
    reviewFlag:
      "Details of Hanuman's childhood are drawn mainly from the Uttara Kanda, whose authorship and canonicity are contested — see the Uttara Kanda note below.",
    characterIds: ["hanuman", "jambavan"],
  },
  // --- Sundara Kanda ---
  {
    id: "hanumans-leap-to-lanka",
    title: "Hanuman's Leap to Lanka",
    epic: "Ramayana",
    section: "Sundara Kanda",
    sectionSequence: 5,
    sequence: 1,
    description:
      "Covers: the shore of despair, Jambavan's reminder of Hanuman's forgotten powers, and the trials of Surasa and Simhika over the open ocean.",
    sourceAttribution: SRC,
    reviewFlag: null,
    characterIds: ["hanuman", "jambavan", "ram", "sita", "sugriva", "lakshman", "ravana"],
  },
  {
    id: "hanumans-search-and-meeting-with-sita",
    title: "Hanuman's Search and Meeting with Sita",
    epic: "Ramayana",
    section: "Sundara Kanda",
    sectionSequence: 5,
    sequence: 2,
    description:
      "Covers: the search through night-time Lanka, finding Sita in the Ashoka grove, the ring and the message, the burning of Lanka, and Hanuman's return.",
    sourceAttribution: SRC,
    reviewFlag: null,
    characterIds: ["hanuman", "sita", "ravana", "ram", "indrajit", "jambavan", "sugriva", "lakshman"],
  },
  // --- Yuddha Kanda ---
  {
    id: "building-the-bridge-to-lanka",
    title: "Building the Bridge to Lanka",
    epic: "Ramayana",
    section: "Yuddha Kanda",
    sectionSequence: 6,
    sequence: 1,
    description:
      "Covers: Vibhishana crosses over to Ram's side, and the building of the bridge across the sea to Lanka.",
    sourceAttribution: SRC,
    reviewFlag: null,
    characterIds: ["ram", "lakshman", "sugriva", "hanuman", "vibhishana", "ravana", "jambavan", "sita"],
  },
  {
    id: "the-war-with-ravana",
    title: "The War with Ravana",
    epic: "Ramayana",
    section: "Yuddha Kanda",
    sectionSequence: 6,
    sequence: 2,
    description:
      "Covers: Angada's embassy to Ravana, the war begins, Indrajit's serpent arrows, the waking of Kumbhakarna, Hanuman and the Sanjeevani mountain, the death of Indrajit, and the fall of Ravana.",
    sourceAttribution: SRC,
    reviewFlag: null,
    characterIds: ["ram", "lakshman", "hanuman", "ravana", "indrajit", "kumbhakarna", "vibhishana", "sugriva", "jambavan", "sita"],
  },
  {
    id: "ram-and-sitas-return-and-coronation",
    title: "Ram and Sita's Return and Coronation",
    epic: "Ramayana",
    section: "Yuddha Kanda",
    sectionSequence: 6,
    sequence: 3,
    description:
      "Covers: Sita's trial by fire and the return to Ayodhya and coronation.",
    sourceAttribution: SRC,
    reviewFlag:
      "Sita's trial by fire (agni pariksha) is one of the most debated episodes in the tradition — tellings and emphases diverge significantly. See CONTENT_NOTES.md.",
    characterIds: ["ram", "sita", "lakshman", "hanuman", "bharata", "vibhishana", "sugriva", "jambavan", "kaikeyi"],
  },
  {
    id: "curse-of-nalakubera",
    title: "The Curse of Nalakubera",
    epic: "Ramayana",
    section: "Yuddha Kanda",
    sectionSequence: 6,
    sequence: 4,
    description:
      "A backstory explaining why Ravana, for all his power and desire, never forced himself upon Sita during her long captivity — an old curse from a wrong done to another woman.",
    sourceAttribution: SRC,
    reviewFlag:
      "Sourced to the Uttara Kanda, whose authorship and canonicity are contested. Fact-check before publishing alongside the rest of the Uttara Kanda material.",
    characterIds: ["ravana", "sita"],
  },
  // --- Uttara Kanda (entire section flagged; left planned) ---
  {
    id: "the-rise-of-ravana",
    title: "Ravana's Ten Heads: The Rise of Ravana",
    epic: "Ramayana",
    section: "Uttara Kanda",
    sectionSequence: 7,
    sequence: 1,
    description:
      "Before he was Sita's captor, Ravana was a brilliant scholar and ascetic who won terrifying boons from Brahma and conquered gods, yakshas, and his own half-brother Kubera.",
    sourceAttribution: SRC,
    reviewFlag:
      "Uttara Kanda: authorship and canonical status are contested across traditions. Fact-check before publishing.",
    characterIds: ["ravana"],
  },
  {
    id: "sitas-exile-to-the-forest",
    title: "Sita's Exile to the Forest",
    epic: "Ramayana",
    section: "Uttara Kanda",
    sectionSequence: 7,
    sequence: 2,
    description:
      "Even after the trial by fire, whispers among Ayodhya's citizens lead Ram to a second, harder decision — and Sita, pregnant, is sent from the palace to the forest.",
    sourceAttribution: SRC,
    reviewFlag:
      "Uttara Kanda: one of the most difficult and contested episodes in the whole tradition, with sharply differing tellings and emphases. Fact-check and handle with particular care before publishing. See CONTENT_NOTES.md.",
    characterIds: ["ram", "sita", "lakshman", "valmiki"],
  },
  {
    id: "lava-and-kusha",
    title: "Lava and Kusha",
    epic: "Ramayana",
    section: "Uttara Kanda",
    sectionSequence: 7,
    sequence: 3,
    description:
      "Raised in Valmiki's hermitage, Ram and Sita's twin sons learn archery, statecraft, and — without knowing it — their own father's epic, which they are taught to sing.",
    sourceAttribution: SRC,
    reviewFlag: "Uttara Kanda: fact-check before publishing.",
    characterIds: ["valmiki", "ram", "sita"],
  },
  {
    id: "sita-returns-to-the-earth",
    title: "Sita Returns to the Earth",
    epic: "Ramayana",
    section: "Uttara Kanda",
    sectionSequence: 7,
    sequence: 4,
    description:
      "Called to prove her truth once more before the assembled court of Ayodhya, Sita instead asks the Earth, her mother, to receive her — and the epic's most sorrowful ending is told.",
    sourceAttribution: SRC,
    reviewFlag:
      "Uttara Kanda: this ending is treated very differently across regional and sectarian tellings, and some traditions omit it entirely. Fact-check and handle with particular care before publishing. See CONTENT_NOTES.md.",
    characterIds: ["sita", "ram", "valmiki"],
  },
  {
    id: "hanumans-boon-of-immortality",
    title: "Hanuman's Boon of Eternal Devotion",
    epic: "Ramayana",
    section: "Uttara Kanda",
    sectionSequence: 7,
    sequence: 5,
    description:
      "At the story's end, Ram offers Hanuman any reward — and Hanuman asks only to remain alive for as long as Ram's own story continues to be told.",
    sourceAttribution: SRC,
    reviewFlag: "Uttara Kanda: fact-check before publishing.",
    characterIds: ["hanuman", "ram"],
  },
];
