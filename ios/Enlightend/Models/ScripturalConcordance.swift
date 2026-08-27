import Foundation

public struct ConcordanceStage: Identifiable, Hashable {
    public var id: String { "\(stage)-\(storyId)" }
    public let stage: String // "Origin", "Interlude", "Fulfillment"
    public let storyId: String
    public let storyTitle: String
    public let epic: String
    public let summary: String

    public init(stage: String, storyId: String, storyTitle: String, epic: String, summary: String) {
        self.stage = stage
        self.storyId = storyId
        self.storyTitle = storyTitle
        self.epic = epic
        self.summary = summary
    }
}

public struct ConcordanceThread: Identifiable, Hashable {
    public let id: String
    public let title: String
    public let sanskrit: String
    public let category: String
    public let description: String
    public let characterIds: [String]
    public let stages: [ConcordanceStage]

    public static let all: [ConcordanceThread] = [
        ConcordanceThread(
            id: "lineage-suryavamsha",
            title: "The Solar Dynasty (Sūryavaṁśa)",
            sanskrit: "सूर्यवंश",
            category: "Lineage",
            description: "The lineage of the Sun, famed for truth (satya) and adhering to dharma at any personal cost, from Raghu down to Sri Rama and his sons.",
            characterIds: ["rama", "dasharatha", "lakshmana", "bharata", "shatrughna", "vasishtha"],
            stages: [
                ConcordanceStage(stage: "Origin", storyId: "180-the-line-of-raghu", storyTitle: "The Line of Raghu", epic: "Ramayana", summary: "The heroic vows of Dilipa, Raghu, and Aja establishing unshakeable royal virtue."),
                ConcordanceStage(stage: "Interlude", storyId: "02-rams-birth-and-youth", storyTitle: "Ram's Birth and Youth", epic: "Ramayana", summary: "The birth of the four brothers in Ayodhya to fulfill cosmic dharma."),
                ConcordanceStage(stage: "Fulfillment", storyId: "122-lava-and-kusha", storyTitle: "Lava and Kusha", epic: "Ramayana", summary: "The twins sing the Ramayana in Ayodhya, continuing the unbroken solar line.")
            ]
        ),
        ConcordanceThread(
            id: "lineage-chandravamsha",
            title: "The Lunar Dynasty (Candravaṁśa)",
            sanskrit: "चन्द्रवंश",
            category: "Lineage",
            description: "The passionate, intricate lunar line carrying both great spiritual sacrifices and tragic dynastic rivalry among the Kuru elders.",
            characterIds: ["bhishma", "yudhishthira", "arjuna", "karna", "duryodhana", "shantanu"],
            stages: [
                ConcordanceStage(stage: "Origin", storyId: "63-yayatis-curse", storyTitle: "Yayati's Curse", epic: "Mahabharata", summary: "Puru trades his youth for his father's curse, founding the ancestral Paurava line."),
                ConcordanceStage(stage: "Interlude", storyId: "14-bhishmas-terrible-vow", storyTitle: "Bhishma's Terrible Vow", epic: "Mahabharata", summary: "Devavrata renounces crown and progeny, becoming the guardian pillar of Hastinapura."),
                ConcordanceStage(stage: "Fulfillment", storyId: "93-yudhishthiras-coronation-and-grief", storyTitle: "Yudhishthira's Coronation and Grief", epic: "Mahabharata", summary: "The throne is restored after Kurukshetra at devastating human cost.")
            ]
        ),
        ConcordanceThread(
            id: "curse-vasus-ganga",
            title: "The Eight Vasus & Ganga's Descent",
            sanskrit: "वसुशाप",
            category: "Boon & Curse",
            description: "Cursed by sage Vashistha for coveting Nandini, Ganga births and drowns the first seven Vasus, but Shantanu stays her hand on the eighth—Bhishma.",
            characterIds: ["bhishma", "ganga", "shantanu", "vasishtha"],
            stages: [
                ConcordanceStage(stage: "Origin", storyId: "102-vasishtha-and-nandini", storyTitle: "Vasishtha and Nandini", epic: "Mahabharata", summary: "The Vasus steal Nandini and are cursed by Vashistha to be born into the mortal realm."),
                ConcordanceStage(stage: "Interlude", storyId: "13-shantanu-and-ganga", storyTitle: "Shantanu and Ganga", epic: "Mahabharata", summary: "Ganga drowns seven infant Vasus; Shantanu breaks his vow on the eighth, saving Bhishma."),
                ConcordanceStage(stage: "Fulfillment", storyId: "76-the-fall-of-bhishma", storyTitle: "The Fall of Bhishma", epic: "Mahabharata", summary: "Bhishma lies upon the bed of arrows until the sun turns north, finally returning to the celestial Vasus.")
            ]
        ),
        ConcordanceThread(
            id: "vow-amba-shikhandi",
            title: "Amba's Unforgiving Vow",
            sanskrit: "अम्बाप्रतिज्ञा",
            category: "Boon & Curse",
            description: "Abducted by Bhishma for his brothers, rejected by all, Amba performs fierce tapasya to destroy the grandsire, reborn as Shikhandi.",
            characterIds: ["amba", "bhishma", "shiva", "drupada"],
            stages: [
                ConcordanceStage(stage: "Origin", storyId: "33-ambas-vow-of-vengeance", storyTitle: "The Story of Amba and Bhishma's Vow of Vengeance", epic: "Mahabharata", summary: "Amba enters the fire with the vow to slay Bhishma in her next life."),
                ConcordanceStage(stage: "Interlude", storyId: "28-draupadis-swayamvara", storyTitle: "Draupadi's Swayamvara", epic: "Mahabharata", summary: "Shikhandi is raised in Drupada's household as warrior and chariot-driver."),
                ConcordanceStage(stage: "Fulfillment", storyId: "76-the-fall-of-bhishma", storyTitle: "The Fall of Bhishma", epic: "Mahabharata", summary: "Arjuna stands behind Shikhandi on day 10; Bhishma lowers his weapons and falls.")
            ]
        ),
        ConcordanceThread(
            id: "astra-pashupatastra",
            title: "The Pashupatastra of Lord Shiva",
            sanskrit: "पाशुपतास्त्र",
            category: "Celestial Astra",
            description: "Lord Shiva's ultimate weapon, won by Arjuna after wrestling Mahadeva disguised as a mountain hunter.",
            characterIds: ["arjuna", "shiva"],
            stages: [
                ConcordanceStage(stage: "Origin", storyId: "289-shiva-as-the-hunter", storyTitle: "Shiva as the Hunter: The Test of Arjuna", epic: "Shiva", summary: "Shiva tests the pride of the Pandava archer in a duel over a wild boar."),
                ConcordanceStage(stage: "Interlude", storyId: "54-arjunas-tapasya-and-pashupatastra", storyTitle: "Arjuna's Tapasya and the Pashupatastra", epic: "Mahabharata", summary: "Shiva reveals his supreme form and initiates Arjuna into the secret mantra of the astra."),
                ConcordanceStage(stage: "Fulfillment", storyId: "83-the-vow-against-jayadratha", storyTitle: "The Vow Against Jayadratha", epic: "Mahabharata", summary: "Krishna and Arjuna fly to Kailasha in a vision to invoke the ultimate weapon.")
            ]
        ),
        ConcordanceThread(
            id: "curse-parashurama-karna",
            title: "The Stinging Beetle & Parashurama's Curse",
            sanskrit: "परशुरामशाप",
            category: "Boon & Curse",
            description: "Karna endures a biting insect in silence; Parashurama curses him that the Brahmastra mantra will desert him at his final hour of combat.",
            characterIds: ["karna", "parashurama", "arjuna"],
            stages: [
                ConcordanceStage(stage: "Origin", storyId: "128-karna-and-parashurama", storyTitle: "Karna and Parashurama", epic: "Mahabharata", summary: "Parashurama curses Karna that the mantra will escape his memory when facing death."),
                ConcordanceStage(stage: "Interlude", storyId: "73-krishna-reveals-himself-to-karna", storyTitle: "Krishna Reveals Himself to Karna", epic: "Mahabharata", summary: "Karna acknowledges the curses weighing upon his chariot, yet chooses honor."),
                ConcordanceStage(stage: "Fulfillment", storyId: "85-karna-and-arjuna-meet-at-last", storyTitle: "Karna and Arjuna Meet at Last", epic: "Mahabharata", summary: "As his chariot wheel sinks, the mantra is forgotten, fulfilling the curse.")
            ]
        )
    ]

    public static func forStory(id: String) -> [ConcordanceThread] {
        all.filter { thread in thread.stages.contains { $0.storyId == id } }
    }

    public static func forCharacter(id: String) -> [ConcordanceThread] {
        let norm = id.lowercased()
        return all.filter { thread in thread.characterIds.contains { $0.lowercased() == norm } }
    }
}
