export interface GlossaryEntry {
  id: string;
  term: string;
  sanskrit: string;
  category: "philosophy" | "weapon" | "ritual" | "tradition";
  definition: string;
  dharmicSignificance: string;
  aliases: string[];
  iast?: string;
  phonetic?: string;
}

export const GLOSSARY_TERMS: GlossaryEntry[] = [
  {
    id: "dharma",
    term: "Dharma",
    sanskrit: "धर्म",
    iast: "Dharma",
    phonetic: "DHAR-muh",
    category: "philosophy",
    definition: "Cosmic order, sacred duty, moral law, and the righteous path that sustains creation.",
    dharmicSignificance:
      "Derived from the Sanskrit root 'dhri' (to uphold or sustain). In Hindu thought, dharma is neither rigid dogma nor mere social convention; it is the living harmony that prevents the universe from collapsing into chaos.",
    aliases: ["dharmic", "dharmas"],
  },
  {
    id: "svadharma",
    term: "Svadharma",
    sanskrit: "स्वधर्म",
    iast: "Svadharma",
    phonetic: "svuh-DHAR-muh",
    category: "philosophy",
    definition: "One's personal, inherent duty aligned with one's inborn nature (svabhava) and life station.",
    dharmicSignificance:
      "As taught by Krishna in the Bhagavad Gita: 'Better is one's own dharma, though imperfect, than the dharma of another well-performed.' Following svadharma purifies action of ego.",
    aliases: ["swadharma"],
  },
  {
    id: "karma",
    term: "Karma",
    sanskrit: "कर्म",
    iast: "Karma",
    phonetic: "KAR-muh",
    category: "philosophy",
    definition: "Intentional action and its inevitable consequence across lifetimes.",
    dharmicSignificance:
      "Every deed, word, and thought leaves an impression (samskara). Karma is not retribution or fatalism, but the natural moral physics of the universe through which the soul learns and evolves.",
    aliases: ["karmic"],
  },
  {
    id: "moksha",
    term: "Moksha",
    sanskrit: "मोक्ष",
    iast: "Mokṣa",
    phonetic: "MOHK-shuh",
    category: "philosophy",
    definition: "Ultimate spiritual liberation, the cessation of rebirth, and union with the Supreme.",
    dharmicSignificance:
      "The fourth and ultimate goal of human life (purushartha), surpassing pleasure (kama), wealth (artha), and ethical duty (dharma). In moksha, the illusion of separateness dissolves into divine unity.",
    aliases: ["mukti"],
  },
  {
    id: "samsara",
    term: "Samsara",
    sanskrit: "संसार",
    iast: "Saṃsāra",
    phonetic: "sum-SAH-ruh",
    category: "philosophy",
    definition: "The continuous cycle of birth, death, and rebirth driven by desire and ignorance.",
    dharmicSignificance:
      "Literally 'that which wanders or flows.' Samsara provides the vast arena in which jivas (individual souls) experience the fruits of karma until they awaken to their true divine identity.",
    aliases: ["transmigration"],
  },
  {
    id: "maya",
    term: "Maya",
    sanskrit: "माया",
    iast: "Māyā",
    phonetic: "MAH-yah",
    category: "philosophy",
    definition: "The divine creative power that projects the empirical universe and veils the underlying reality of Brahman.",
    dharmicSignificance:
      "Maya is not mere nothingness, but relative reality. Through maya, the one transcendent Supreme manifests as the wondrous diversity of names and forms (nama-rupa).",
    aliases: ["delusion"],
  },
  {
    id: "tapasya",
    term: "Tapasya",
    sanskrit: "तपस्या",
    iast: "Tapasyā",
    phonetic: "tuh-PUS-yah",
    category: "tradition",
    definition: "Intense spiritual discipline, focused austerity, and inner heat generated through meditation.",
    dharmicSignificance:
      "From 'tap' (to burn or glow). Tapas burns away impurities, silences worldly distraction, and generates immense spiritual energy capable of drawing boons from even the supreme Trimurti.",
    aliases: ["tapas", "austerities", "austerity"],
  },
  {
    id: "brahman",
    term: "Brahman",
    sanskrit: "ब्रह्मन्",
    iast: "Brahman",
    phonetic: "BRUH-mun",
    category: "philosophy",
    definition: "The unmanifest, infinite, eternal ground of all existence; the supreme Absolute.",
    dharmicSignificance:
      "The Upanishads describe Brahman as 'Sat-Chit-Ananda' (Truth-Consciousness-Bliss). It is the source from which the cosmos arises, in which it rests, and into which it dissolves.",
    aliases: ["the absolute"],
  },
  {
    id: "atman",
    term: "Atman",
    sanskrit: "आत्मन्",
    iast: "Ātman",
    phonetic: "AHT-mun",
    category: "philosophy",
    definition: "The eternal, immortal inner Self residing within all conscious beings.",
    dharmicSignificance:
      "Unlike the perishable physical body or changing mind, Atman is pure divine awareness. The core realization of Vedanta is the non-difference between Atman and Brahman ('Ayam Atma Brahma').",
    aliases: ["true self"],
  },
  {
    id: "samadhi",
    term: "Samadhi",
    sanskrit: "समाधि",
    iast: "Samādhi",
    phonetic: "suh-MAH-dhee",
    category: "tradition",
    definition: "The highest state of meditative absorption and direct communion with the Divine.",
    dharmicSignificance:
      "The eighth limb of Patanjali's Yoga Sutras, where the distinction between meditator, act of meditation, and object of meditation merges into unified awareness.",
    aliases: [],
  },
  {
    id: "bhakti",
    term: "Bhakti",
    sanskrit: "भक्ति",
    iast: "Bhakti",
    phonetic: "BHUK-tee",
    category: "tradition",
    definition: "Loving devotion, selfless adoration, and emotional surrender to God.",
    dharmicSignificance:
      "Derived from 'bhaj' (to share or partake in). Bhakti is celebrated across the Bhagavata and Gita as the sweet, direct path accessible to all regardless of erudition, caste, or background.",
    aliases: ["devotion"],
  },
  {
    id: "avatar",
    term: "Avatar",
    sanskrit: "अवतार",
    iast: "Avatāra",
    phonetic: "uh-vuh-TAH-ruh",
    category: "philosophy",
    definition: "A deliberate descent of the Divine into earthly embodiment to restore balance and dharma.",
    dharmicSignificance:
      "Literally 'crossing down.' As Krishna declares in Gita 4:7-8, whenever righteousness wanes and unrighteousness ascends, the Divine incarnates age after age to protect the gentle and re-establish dharma.",
    aliases: ["avatara", "incarnation"],
  },
  {
    id: "brahmastra",
    term: "Brahmastra",
    sanskrit: "ब्रह्मास्त्र",
    iast: "Brahmāstra",
    phonetic: "bruh-MAHS-truh",
    category: "weapon",
    definition: "The supreme celestial weapon of Lord Brahma; an irresistible, cataclysmic divine missile.",
    dharmicSignificance:
      "Invoked with sacred mantras, the Brahmastra never misses and causes severe cosmic imbalance and environmental desolation. Dharmic warriors were sworn never to unleash it against lesser adversaries.",
    aliases: ["brahmashira"],
  },
  {
    id: "pashupatastra",
    term: "Pashupatastra",
    sanskrit: "पाशुपतास्त्र",
    iast: "Pāśupatāstra",
    phonetic: "pah-shoo-puh-TAHS-truh",
    category: "weapon",
    definition: "Lord Shiva's ultimate celestial weapon capable of total universal dissolution.",
    dharmicSignificance:
      "Bestowed upon Arjuna atop Mount Kailasha after testing his courage in ascetic trial. It could be discharged by mind, eyes, words, or bow, but its use was strictly forbidden against ordinary mortals.",
    aliases: ["pashupata"],
  },
  {
    id: "sudarshana",
    term: "Sudarshana Chakra",
    sanskrit: "सुदर्शन चक्र",
    iast: "Sudarśana Cakra",
    phonetic: "soo-dur-SHUN-uh CHUK-ruh",
    category: "weapon",
    definition: "Lord Vishnu's spinning celestial discus of pure auspicious vision and righteousness.",
    dharmicSignificance:
      "Literally 'auspicious to behold.' Having 108 serrated edges, it represents the cosmic wheel of time and dynamic universal law, annihilating falsehood and defending true devotees.",
    aliases: ["discus"],
  },
  {
    id: "gandiva",
    term: "Gandiva",
    sanskrit: "गाण्डीव",
    iast: "Gāṇḍīva",
    phonetic: "gahn-DEE-vuh",
    category: "weapon",
    definition: "The divine celestial bow bestowed upon Arjuna by Agni and Varuna during Khandava Dahan.",
    dharmicSignificance:
      "Fashioned originally by Lord Brahma, this enormous bow had 108 divine bowstrings and emitted thunderous reverberations that shook the hearts of adversaries across Kurukshetra.",
    aliases: [],
  },
  {
    id: "chakravyuha",
    term: "Chakravyuha",
    sanskrit: "चक्रव्यूह",
    iast: "Cakravyūha",
    phonetic: "chuk-ruh-VYOO-huh",
    category: "weapon",
    definition: "The intricate, rotating multi-layered wheel military formation deployed on Kurukshetra.",
    dharmicSignificance:
      "Devised by Dronacharya, this deadly spinning labyrinth required extraordinary tactical brilliance to penetrate. The youthful hero Abhimanyu penetrated its depths with tragic, immortal valor.",
    aliases: ["padmavyuha"],
  },
  {
    id: "yajna",
    term: "Yajna",
    sanskrit: "यज्ञ",
    iast: "Yajña",
    phonetic: "YUG-nyuh",
    category: "ritual",
    definition: "Sacred Vedic fire ritual of offering, sacrifice, and cosmic alignment.",
    dharmicSignificance:
      "In the Vedic worldview, yajna is the living bridge between humanity and celestial principles (devas). Offerings poured into Agni rise as fragrant essence, sustaining the reciprocity of the universe.",
    aliases: ["yagya", "sacrifice", "havan"],
  },
  {
    id: "ashvamedha",
    term: "Ashvamedha",
    sanskrit: "अश्वमेध",
    iast: "Aśvamedha",
    phonetic: "ush-vuh-MAY-dhuh",
    category: "ritual",
    definition: "The grand royal horse sacrifice undertaken by an ancient sovereign to establish righteous empire.",
    dharmicSignificance:
      "A consecrated white stallion wandered freely for a year accompanied by warriors. It tested imperial sovereignty, united kingdoms under righteous rule, and concluded in immense public charity and rites.",
    aliases: ["horse sacrifice"],
  },
  {
    id: "rajasuya",
    term: "Rajasuya",
    sanskrit: "राजसूय",
    iast: "Rājasūya",
    phonetic: "rah-juh-SOO-yuh",
    category: "ritual",
    definition: "The great consecration sacrifice establishing an emperor's dharmic paramountcy.",
    dharmicSignificance:
      "Performed by righteous kings like Yudhishthira, the Rajasuya established moral leadership over all realms and culminated in recognizing Lord Krishna as supreme among all assembled guests.",
    aliases: [],
  },
  {
    id: "swayamvara",
    term: "Swayamvara",
    sanskrit: "स्वयंवर",
    iast: "Svayaṃvara",
    phonetic: "svuh-yum-VUR-uh",
    category: "tradition",
    definition: "The ancient practice wherein a noble maiden freely chooses her bridegroom from assembled suitors.",
    dharmicSignificance:
      "Literally 'self-choice.' Famous swayamvaras—such as Sita choosing Ram after the breaking of Shiva's bow, and Draupadi choosing Arjuna—stand at pivotal crossroads of Itihasa narrative.",
    aliases: ["swayamvar"],
  },
  {
    id: "tirtha",
    term: "Tirtha",
    sanskrit: "तीर्थ",
    iast: "Tīrtha",
    phonetic: "TEER-thuh",
    category: "tradition",
    definition: "A sacred spiritual crossing place or pilgrimage site where the divine is readily felt.",
    dharmicSignificance:
      "Literally a ford or crossing. A tirtha is a spiritual threshold on riverbanks, mountains, or temples where spiritual seekers cross over the turbulent waters of worldly delusion (samsara).",
    aliases: ["pilgrimage"],
  },
  {
    id: "prasad",
    term: "Prasad",
    sanskrit: "प्रसाद",
    iast: "Prasāda",
    phonetic: "pruh-SAH-duh",
    category: "ritual",
    definition: "Blessed food or grace offered to a deity with pure love and distributed among devotees.",
    dharmicSignificance:
      "Literally 'divine grace or tranquility.' In tasting prasad, a seeker partakes in the residual sweetness of the Lord's acceptance, cleansing the mind of worldly hunger.",
    aliases: ["prasada"],
  },
  {
    id: "itihasa",
    term: "Itihasa",
    sanskrit: "इतिहास",
    iast: "Itihāsa",
    phonetic: "ih-tih-HAH-suh",
    category: "tradition",
    definition: "Sacred historical narrative ('thus indeed it was'), comprising the Ramayana and Mahabharata.",
    dharmicSignificance:
      "Distinct from poetic fiction or dry chronicle, Itihasa records real cosmic events through which human beings understand the intricate, living subtleties of dharma under crisis.",
    aliases: ["epics"],
  },
  {
    id: "purana",
    term: "Purana",
    sanskrit: "पुराण",
    iast: "Purāṇa",
    phonetic: "poo-RAH-nuh",
    category: "tradition",
    definition: "Ancient sacred scriptures preserving cosmologies, divine genealogies, and devotional parables.",
    dharmicSignificance:
      "Composed by sage Vyasa, the eighteen Mahapuranas translate the profound, abstract wisdom of the Vedas into accessible, heart-stirring stories of divine compassion and moral triumph.",
    aliases: ["puranas"],
  },
];

const GLOSSARY_MAP = new Map<string, GlossaryEntry>();

for (const entry of GLOSSARY_TERMS) {
  GLOSSARY_MAP.set(entry.id.toLowerCase(), entry);
  GLOSSARY_MAP.set(entry.term.toLowerCase(), entry);
  for (const alias of entry.aliases) {
    GLOSSARY_MAP.set(alias.toLowerCase(), entry);
  }
}

export function getGlossaryEntry(idOrTerm: string): GlossaryEntry | undefined {
  return GLOSSARY_MAP.get(idOrTerm.toLowerCase());
}

export function getAllGlossaryTerms(): GlossaryEntry[] {
  return GLOSSARY_TERMS;
}

export function speakSanskrit(text: string, devanagari?: string) {
  if (typeof window === "undefined" || !("speechSynthesis" in window)) return;
  try {
    window.speechSynthesis.cancel();
    const toSpeak = devanagari || text;
    const utterance = new SpeechSynthesisUtterance(toSpeak);
    const voices = window.speechSynthesis.getVoices();
    const targetVoice =
      voices.find((v) => v.lang.startsWith("hi") || v.lang.startsWith("sa")) ||
      voices.find((v) => v.lang === "en-IN") ||
      voices[0];
    if (targetVoice) utterance.voice = targetVoice;
    utterance.rate = 0.85;
    utterance.pitch = 1.0;
    window.speechSynthesis.speak(utterance);
  } catch {
    // Ignore speech failure
  }
}
