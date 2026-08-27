export interface ConcordanceStage {
  stage: "Origin" | "Interlude" | "Fulfillment";
  storyId: string;
  storyTitle: string;
  epic: string;
  summary: string;
}

export interface ConcordanceThread {
  id: string;
  title: string;
  sanskrit: string;
  category: "Lineage" | "Celestial Astra" | "Boon & Curse" | "Prophecy";
  description: string;
  characterIds: string[];
  stages: ConcordanceStage[];
}

export const CONCORDANCE_THREADS: ConcordanceThread[] = [
  {
    id: "lineage-suryavamsha",
    title: "The Solar Dynasty (Sūryavaṁśa)",
    sanskrit: "सूर्यवंश",
    category: "Lineage",
    description:
      "The lineage of the Sun, famed for truth (*satya*) and adherence to dharma at any personal cost. Descending from Ikshvaku, Kakutstha, and Raghu down to King Dasharatha and Sri Rama.",
    characterIds: ["rama", "dasharatha", "lakshmana", "bharata", "shatrughna", "vasishtha"],
    stages: [
      {
        stage: "Origin",
        storyId: "180-the-line-of-raghu",
        storyTitle: "The Line of Raghu",
        epic: "Ramayana",
        summary: "The heroic vows of Dilipa, Raghu, and Aja establishing unshakeable royal virtue.",
      },
      {
        stage: "Interlude",
        storyId: "02-rams-birth-and-youth",
        storyTitle: "Ram's Birth and Youth",
        epic: "Ramayana",
        summary: "The birth of the four brothers in Ayodhya to fulfill cosmic dharma.",
      },
      {
        stage: "Fulfillment",
        storyId: "122-lava-and-kusha",
        storyTitle: "Lava and Kusha",
        epic: "Ramayana",
        summary: "The twins sing the Ramayana in Ayodhya, continuing the unbroken solar line.",
      },
    ],
  },
  {
    id: "lineage-chandravamsha",
    title: "The Lunar Dynasty (Candravaṁśa)",
    sanskrit: "चन्द्रवंश",
    category: "Lineage",
    description:
      "The passionate, intricate lunar line through Pururavas, Yayati, and Bharata down to the Kuru elders, carrying both great spiritual sacrifices and tragic dynastic rivalry.",
    characterIds: ["bhishma", "yudhishthira", "arjuna", "karna", "duryodhana", "shantanu"],
    stages: [
      {
        stage: "Origin",
        storyId: "63-yayatis-curse",
        storyTitle: "Yayati's Curse",
        epic: "Mahabharata",
        summary: "Puru trades his youth for his father's curse, founding the ancestral Paurava line.",
      },
      {
        stage: "Interlude",
        storyId: "14-bhishmas-terrible-vow",
        storyTitle: "Bhishma's Terrible Vow",
        epic: "Mahabharata",
        summary: "Devavrata renounces crown and progeny, becoming the guardian pillar of Hastinapura.",
      },
      {
        stage: "Fulfillment",
        storyId: "93-yudhishthiras-coronation-and-grief",
        storyTitle: "Yudhishthira's Coronation and Grief",
        epic: "Mahabharata",
        summary: "The throne is restored after Kurukshetra at devastating human cost.",
      },
    ],
  },
  {
    id: "curse-vasus-ganga",
    title: "The Eight Vasus & Ganga's Descent",
    sanskrit: "वसुशाप",
    category: "Boon & Curse",
    description:
      "Cursed by sage Vashistha for coveting the sacred cow Nandini, the eight Vasus plead for quick release. Ganga agrees to birth and drown the first seven, but Shantanu stays her hand on the eighth—who becomes Bhishma.",
    characterIds: ["bhishma", "ganga", "shantanu", "vasishtha"],
    stages: [
      {
        stage: "Origin",
        storyId: "102-vasishtha-and-nandini",
        storyTitle: "Vasishtha and Nandini",
        epic: "Mahabharata",
        summary: "The Vasus steal Nandini and are cursed by Vashistha to be born into the mortal realm.",
      },
      {
        stage: "Interlude",
        storyId: "13-shantanu-and-ganga",
        storyTitle: "Shantanu and Ganga",
        epic: "Mahabharata",
        summary: "Ganga drowns seven infant Vasus; Shantanu breaks his vow on the eighth, saving Bhishma.",
      },
      {
        stage: "Fulfillment",
        storyId: "76-the-fall-of-bhishma",
        storyTitle: "The Fall of Bhishma",
        epic: "Mahabharata",
        summary: "Bhishma lies upon the bed of arrows until the sun turns north, finally returning to the celestial Vasus.",
      },
    ],
  },
  {
    id: "vow-amba-shikhandi",
    title: "Amba's Unforgiving Vow",
    sanskrit: "अम्बाप्रतिज्ञा",
    category: "Boon & Curse",
    description:
      "Abducted by Bhishma for his half-brothers, rejected by Salwa and Bhishma alike, princess Amba performs relentless austerities to destroy the grandsire, reborn as Shikhandi.",
    characterIds: ["amba", "bhishma", "shiva", "drupada"],
    stages: [
      {
        stage: "Origin",
        storyId: "33-ambas-vow-of-vengeance",
        storyTitle: "The Story of Amba and Bhishma's Vow of Vengeance",
        epic: "Mahabharata",
        summary: "Amba enters the fire with the vow to slay Bhishma in her next life.",
      },
      {
        stage: "Interlude",
        storyId: "28-draupadis-swayamvara",
        storyTitle: "Draupadi's Swayamvara",
        epic: "Mahabharata",
        summary: "Shikhandi is raised in Drupada's household as warrior and chariot-driver.",
      },
      {
        stage: "Fulfillment",
        storyId: "76-the-fall-of-bhishma",
        storyTitle: "The Fall of Bhishma",
        epic: "Mahabharata",
        summary: "Arjuna stands behind Shikhandi on day 10; Bhishma lowers his weapons and falls.",
      },
    ],
  },
  {
    id: "astra-pashupatastra",
    title: "The Pashupatastra of Lord Shiva",
    sanskrit: "पाशुपतास्त्र",
    category: "Celestial Astra",
    description:
      "The personal weapon of Lord Shiva, capable of dissolving creation. Won by Arjuna after wrestling Mahadeva disguised as a Kirata mountain hunter.",
    characterIds: ["arjuna", "shiva"],
    stages: [
      {
        stage: "Origin",
        storyId: "289-shiva-as-the-hunter",
        storyTitle: "Shiva as the Hunter: The Test of Arjuna",
        epic: "Shiva",
        summary: "Shiva tests the pride of the Pandava archer in a duel over a wild boar.",
      },
      {
        stage: "Interlude",
        storyId: "54-arjunas-tapasya-and-pashupatastra",
        storyTitle: "Arjuna's Tapasya and the Pashupatastra",
        epic: "Mahabharata",
        summary: "Shiva reveals his supreme form and initiates Arjuna into the secret mantra of the astra.",
      },
      {
        stage: "Fulfillment",
        storyId: "83-the-vow-against-jayadratha",
        storyTitle: "The Vow Against Jayadratha",
        epic: "Mahabharata",
        summary: "In a vision on the fourteenth eve of battle, Krishna and Arjuna fly to Kailasha to invoke Pashupatastra.",
      },
    ],
  },
  {
    id: "curse-parashurama-karna",
    title: "The Beetle & Parashurama's Curse",
    sanskrit: "परशुरामशाप",
    category: "Boon & Curse",
    description:
      "Karna disguises himself as a Brahmin to learn ultimate archery from Parashurama. When a stinging insect pierces his leg, he endures the agony in silence—revealing his warrior endurance.",
    characterIds: ["karna", "parashurama", "arjuna"],
    stages: [
      {
        stage: "Origin",
        storyId: "128-karna-and-parashurama",
        storyTitle: "Karna and Parashurama",
        epic: "Mahabharata",
        summary: "Parashurama curses Karna that the supreme mantra of the Brahmastra will desert him when facing his mortal enemy.",
      },
      {
        stage: "Interlude",
        storyId: "73-krishna-reveals-himself-to-karna",
        storyTitle: "Krishna Reveals Himself to Karna",
        epic: "Mahabharata",
        summary: "Karna acknowledges the curses weighing upon his chariot, yet chooses honor over survival.",
      },
      {
        stage: "Fulfillment",
        storyId: "85-karna-and-arjuna-meet-at-last",
        storyTitle: "Karna and Arjuna Meet at Last",
        epic: "Mahabharata",
        summary: "As his wheel sinks in the mud, the mantra escapes Karna's memory, fulfilling the ancient curse.",
      },
    ],
  },
];

export function getConcordanceForStory(storyId: string): ConcordanceThread[] {
  return CONCORDANCE_THREADS.filter((thread) =>
    thread.stages.some((s) => s.storyId === storyId),
  );
}

export function getConcordanceForCharacter(characterId: string): ConcordanceThread[] {
  const norm = characterId.toLowerCase();
  return CONCORDANCE_THREADS.filter((thread) =>
    thread.characterIds.some((cid) => cid.toLowerCase() === norm),
  );
}
