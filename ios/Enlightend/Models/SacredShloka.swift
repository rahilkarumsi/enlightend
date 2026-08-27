import Foundation

public struct ShlokaPada: Identifiable, Hashable {
    public var id: String { word }
    public let word: String
    public let sanskrit: String
    public let meaning: String

    public init(word: String, sanskrit: String, meaning: String) {
        self.word = word
        self.sanskrit = sanskrit
        self.meaning = meaning
    }
}

public struct SacredShloka: Identifiable, Hashable {
    public let id: String
    public let chapterId: String
    public let title: String
    public let source: String
    public let devanagari: String
    public let iast: String
    public let translation: String
    public let padaChedha: [ShlokaPada]
    public let chantText: String

    public static let all: [SacredShloka] = [
        SacredShloka(
            id: "gita-2-47",
            chapterId: "arjunas-despair-and-the-gita--2",
            title: "The Sovereign Law of Action (Nishkama Karma)",
            source: "Bhagavad Gita 2.47",
            devanagari: "कर्मण्येवाधिकारस्ते मा फलेषु कदाचन।\nमा कर्मफलहेतुर्भूर्मा ते सङ्गोऽस्त्वकर्मणि॥",
            iast: "karmaṇy evādhikāras te mā phaleṣu kadācana |\nmā karma-phala-hetur bhūr mā te saṅgo 'stv akarmaṇi ||",
            translation: "You have a right only to performing your duty, never to the fruits of action. Let not the fruit of action be your motive, nor let your attachment be to inaction.",
            padaChedha: [
                ShlokaPada(word: "karmaṇi", sanskrit: "कर्मणि", meaning: "in duty / action"),
                ShlokaPada(word: "eva", sanskrit: "एव", meaning: "only / alone"),
                ShlokaPada(word: "adhikāraḥ", sanskrit: "अधिकारः", meaning: "right / entitlement"),
                ShlokaPada(word: "te", sanskrit: "ते", meaning: "your"),
                ShlokaPada(word: "mā", sanskrit: "मा", meaning: "never / let not"),
                ShlokaPada(word: "phaleṣu", sanskrit: "फलेषु", meaning: "in results"),
                ShlokaPada(word: "kadācana", sanskrit: "कदाचन", meaning: "at any time"),
                ShlokaPada(word: "karma-phala-hetuḥ", sanskrit: "कर्मफलहेतुः", meaning: "motivated by fruits"),
                ShlokaPada(word: "bhūḥ", sanskrit: "भूः", meaning: "become"),
                ShlokaPada(word: "saṅgaḥ", sanskrit: "सङ्गः", meaning: "attachment"),
                ShlokaPada(word: "astu", sanskrit: "अस्तु", meaning: "let there be"),
                ShlokaPada(word: "akarmaṇi", sanskrit: "अकर्मणि", meaning: "to inaction / lethargy")
            ],
            chantText: "Karmanye vaadhikaaraste maa phaleshu kadaachana. Maa karma phala heturbhoor maa te sango stvakarmany."
        ),
        SacredShloka(
            id: "gita-4-7-8",
            chapterId: "arjunas-despair-and-the-gita--1",
            title: "The Descent for Dharma (Avatāra Vow)",
            source: "Bhagavad Gita 4.7–8",
            devanagari: "यदा यदा हि धर्मस्य ग्लानिर्भवति भारत।\nअभ्युत्थानमधर्मस्य तदात्मानं सृजाम्यहम्॥\nपरित्राणाय साधूनां विनाशाय च दुष्कृताम्।\nधर्मसंस्थापनार्थाय सम्भवामि युगे युगे॥",
            iast: "yadā yadā hi dharmasya glānir bhavati bhārata |\nabhyutthānam adharmasya tadātmānaṁ sṛjāmy aham ||\nparitrāṇāya sādhūnāṁ vināśāya ca duṣkṛtām |\ndharma-saṁsthāpanārthāya sambhavāmi yuge yuge ||",
            translation: "Whenever there is a decline in righteousness, O Bharata, and an uprising of unrighteousness, then I manifest Myself. For the protection of the good, the destruction of evil, and for establishing dharma, I come into being in every age.",
            padaChedha: [
                ShlokaPada(word: "yadā yadā", sanskrit: "यदा यदा", meaning: "whenever"),
                ShlokaPada(word: "dharmasya", sanskrit: "धर्मस्य", meaning: "of righteousness"),
                ShlokaPada(word: "glāniḥ", sanskrit: "ग्लानिः", meaning: "decline / decay"),
                ShlokaPada(word: "bhavati", sanskrit: "भवति", meaning: "occurs"),
                ShlokaPada(word: "abhyutthānam", sanskrit: "अभ्युत्थानम्", meaning: "ascendancy"),
                ShlokaPada(word: "adharmasya", sanskrit: "अधर्मस्य", meaning: "of unrighteousness"),
                ShlokaPada(word: "tadā", sanskrit: "तदा", meaning: "then"),
                ShlokaPada(word: "sṛjāmi aham", sanskrit: "सृजामि अहम्", meaning: "I manifest Myself"),
                ShlokaPada(word: "paritrāṇāya", sanskrit: "परित्राणाय", meaning: "for deliverance"),
                ShlokaPada(word: "sādhūnām", sanskrit: "साधूनाम्", meaning: "of the virtuous"),
                ShlokaPada(word: "vināśāya", sanskrit: "विनाशाय", meaning: "for destruction"),
                ShlokaPada(word: "duṣkṛtām", sanskrit: "दुष्कृताम्", meaning: "of evil-doers"),
                ShlokaPada(word: "dharma-saṁsthāpanāya", sanskrit: "धर्मसंस्थापनार्थाय", meaning: "to establish dharma"),
                ShlokaPada(word: "sambhavāmi", sanskrit: "सम्भवामि", meaning: "I manifest"),
                ShlokaPada(word: "yuge yuge", sanskrit: "युगे युगे", meaning: "in age after age")
            ],
            chantText: "Yadaa yadaa hi dharmasya glaanir bhavati bhaarata. Abhyutthaanam adharmasya tadaatmaanam srijaamyaham. Paritraanaaya saadhoonaam vinaashaaya cha dushkritaam. Dharma samsthaapanaarthaaya sambhavaami yuge yuge."
        ),
        SacredShloka(
            id: "yaksha-wonder",
            chapterId: "the-yakshas-questions--2",
            title: "The Ultimate Wonder (Kim Āścaryam)",
            source: "Mahabharata, Vana Parva 313.116",
            devanagari: "अहन्यहनि भूतानि गच्छन्तीह यमालयम्।\nशेषाः स्थावरमिच्छन्ति किमाश्चर्यमतः परम्॥",
            iast: "ahany ahani bhūtāni gacchantīha yamālayam |\nśeṣāḥ sthāvaram icchanti kim āścaryam ataḥ param ||",
            translation: "Day after day, countless living beings depart for the realm of Death; yet those who remain believe they will live forever. What greater wonder could there be than this?",
            padaChedha: [
                ShlokaPada(word: "ahani ahani", sanskrit: "अहन्यहनि", meaning: "day after day"),
                ShlokaPada(word: "bhūtāni", sanskrit: "भूतानि", meaning: "living beings"),
                ShlokaPada(word: "gacchanti", sanskrit: "गच्छन्ति", meaning: "depart"),
                ShlokaPada(word: "iha", sanskrit: "इह", meaning: "in this world"),
                ShlokaPada(word: "yama-ālayam", sanskrit: "यमालयम्", meaning: "to the realm of Death"),
                ShlokaPada(word: "śeṣāḥ", sanskrit: "शेषाः", meaning: "the remaining ones"),
                ShlokaPada(word: "sthāvaram", sanskrit: "स्थावरम्", meaning: "permanence"),
                ShlokaPada(word: "icchanti", sanskrit: "इच्छन्ति", meaning: "presume / desire"),
                ShlokaPada(word: "kim", sanskrit: "किम्", meaning: "what"),
                ShlokaPada(word: "āścaryam", sanskrit: "आश्चर्यम्", meaning: "wonder / marvel"),
                ShlokaPada(word: "ataḥ param", sanskrit: "अतः परम्", meaning: "greater than this")
            ],
            chantText: "Ahany ahani bhootaani gacchanteaha yamaalayam. Sheshaah sthaavaram icchanti kim aashcharyam atah param."
        ),
        SacredShloka(
            id: "mahamrityunjaya",
            chapterId: "neelakantha-shiva-drinks-the-poison--2",
            title: "The Great Death-Transcending Mantra (Mahāmṛtyuñjaya)",
            source: "Rigveda 7.59.12 / Shiva Purana",
            devanagari: "ॐ त्र्यम्बकं यजामहे सुगन्धिं पुष्टिवर्धनम्।\nउर्वारुकमिव बन्धनान्मृत्योर्मुक्षीय मामृतात्॥",
            iast: "oṁ try-ambakaṁ yajāmahe sugandhiṁ puṣṭi-vardhanam |\nurvārukam iva bandhanān mṛtyor mukṣīya māmṛtāt ||",
            translation: "We worship the Three-Eyed Lord (Shiva), fragrant and ever-nourishing all beings. As a ripe gourd is freed from its vine, may we be liberated from death and fear, never severed from immortality.",
            padaChedha: [
                ShlokaPada(word: "om", sanskrit: "ॐ", meaning: "primordial vibration"),
                ShlokaPada(word: "try-ambakam", sanskrit: "त्र्यम्बकम्", meaning: "the Three-Eyed Lord"),
                ShlokaPada(word: "yajāmahe", sanskrit: "यजामहे", meaning: "we revere / worship"),
                ShlokaPada(word: "sugandhim", sanskrit: "सुगन्धिम्", meaning: "the fragrant"),
                ShlokaPada(word: "puṣṭi-vardhanam", sanskrit: "पुष्टिवर्धनम्", meaning: "nourisher of life"),
                ShlokaPada(word: "urvārukam iva", sanskrit: "उर्वारुकमिव", meaning: "like a ripe gourd"),
                ShlokaPada(word: "bandhanāt", sanskrit: "बन्धनात्", meaning: "from the stem / bondage"),
                ShlokaPada(word: "mṛtyoḥ", sanskrit: "मृत्योः", meaning: "from death"),
                ShlokaPada(word: "mukṣīya", sanskrit: "मुक्षीय", meaning: "may I be liberated"),
                ShlokaPada(word: "mā amṛtāt", sanskrit: "मा अमृतात्", meaning: "not from immortality")
            ],
            chantText: "Om tryambakam yajaamahe sugandhim pushtivardhanam. Urvaarukam iva bandhanaan mrityor muksheeya maamritaat."
        ),
        SacredShloka(
            id: "mahishasuramardini",
            chapterId: "mahishasura-mardini--2",
            title: "Invocation of the Mountain's Daughter (Devī Stuti)",
            source: "Devi Mahatmyam / Mahishasuramardini Stotram",
            devanagari: "अयि गिरिनन्दिनि नन्दितमेदिनि विश्वविनोदिनि नन्दनुते।\nगिरिवरविन्ध्यशिरोऽधिनिवासिनि विष्णुविलासिनि जिष्णुनुते॥",
            iast: "ayi giri-nandini nandita-medini viśva-vinodini nanda-nute |\ngiri-vara-vindhya-śiro-'dhi-nivāsini viṣṇu-vilāsini jiṣṇu-nute ||",
            translation: "O Daughter of the sacred Mountain, who fills the earth with joy, who delights the cosmos, praised by Nanda! Dweller on the peaks of the majestic Vindhyas, who rejoices with Vishnu, revered by Indra!",
            padaChedha: [
                ShlokaPada(word: "ayi", sanskrit: "अयि", meaning: "O Divine Mother"),
                ShlokaPada(word: "giri-nandini", sanskrit: "गिरिनन्दिनि", meaning: "daughter of mountain"),
                ShlokaPada(word: "nandita-medini", sanskrit: "नन्दितमेदिनि", meaning: "gladdener of earth"),
                ShlokaPada(word: "viśva-vinodini", sanskrit: "विश्वविनोदिनि", meaning: "delighter of cosmos"),
                ShlokaPada(word: "vindhya-śiro-nivāsini", sanskrit: "विन्ध्यशिरोनिवासिनि", meaning: "dwelling on peaks"),
                ShlokaPada(word: "viṣṇu-vilāsini", sanskrit: "विष्णुविलासिनि", meaning: "delight of Vishnu"),
                ShlokaPada(word: "jiṣṇu-nute", sanskrit: "जिष्णुनुते", meaning: "praised by victorious")
            ],
            chantText: "Ayi girinandini nanditamedini vishvavinodini nandanute. Girivaravindhya shirodhinivaasini vishnuvilaasini jishnunute."
        ),
        SacredShloka(
            id: "narasimha-mantra",
            chapterId: "prahlada-and-narasimha--2",
            title: "The Fierce Protector (Narasiṁha Mahā-Mantra)",
            source: "Narasimha Purana",
            devanagari: "उग्रं वीरं महाविष्णुं ज्वलन्तं सर्वतोमुखम्।\nनृसिंहं भीषणं भद्रं मृत्युमृत्युं नमाम्यहम्॥",
            iast: "ugraṁ vīraṁ mahā-viṣṇuṁ jvalantaṁ sarvato-mukham |\nnṛsiṁhaṁ bhīṣaṇaṁ bhadraṁ mṛtyu-mṛtyuṁ namāmy aham ||",
            translation: "I bow before the ferocious and heroic Maha-Vishnu, burning with splendor from every side, the terrible yet supremely auspicious Narasimha, the death of Death itself.",
            padaChedha: [
                ShlokaPada(word: "ugram", sanskrit: "उग्रम्", meaning: "ferocious"),
                ShlokaPada(word: "vīram", sanskrit: "वीरम्", meaning: "valiant"),
                ShlokaPada(word: "mahā-viṣṇum", sanskrit: "महाविष्णुम्", meaning: "the Supreme Vishnu"),
                ShlokaPada(word: "jvalantam", sanskrit: "ज्वलन्तम्", meaning: "radiant light"),
                ShlokaPada(word: "sarvato-mukham", sanskrit: "सर्वतोमुखम्", meaning: "facing all directions"),
                ShlokaPada(word: "nṛsiṁham", sanskrit: "नृसिंहम्", meaning: "the Man-Lion avatar"),
                ShlokaPada(word: "bhīṣaṇam", sanskrit: "भीषणम्", meaning: "terrible to evil"),
                ShlokaPada(word: "bhadram", sanskrit: "भद्रम्", meaning: "auspicious to devotees"),
                ShlokaPada(word: "mṛtyu-mṛtyum", sanskrit: "मृत्युमृत्युम्", meaning: "the death of death"),
                ShlokaPada(word: "namāmi aham", sanskrit: "नमामि अहम्", meaning: "I bow down")
            ],
            chantText: "Ugram veeram mahaavishnum jvalantam sarvatomukham. Nrisimham bheeshanam bhadram mrityu mrityum namaamyaham."
        ),
        SacredShloka(
            id: "hanuman-dhyanam",
            chapterId: "hanumans-leap-to-lanka--2",
            title: "Meditation on the Messenger of Rama (Hanumān Dhyānam)",
            source: "Valmiki Ramayana, Dhyana Shloka",
            devanagari: "मनोजवं मारुततुल्यवेगं जितेन्द्रियं बुद्धिमतां वरिष्ठम्।\nवातात्मजं वानरयूथमुख्यं श्रीरामदूतं शरणं प्रपद्ये॥",
            iast: "mano-javaṁ māruta-tulya-vegaṁ jitendriyaṁ buddhimatāṁ variṣṭham |\nvātātmajaṁ vānara-yūtha-mukhyaṁ śrī-rāma-dūtaṁ śaraṇaṁ prapadye ||",
            translation: "Speedy as the mind and swift as the wind, master of all senses, supreme among the wise, son of the Wind God, chieftain of the vanaras, and sacred envoy of Sri Rama—in him I take refuge.",
            padaChedha: [
                ShlokaPada(word: "mano-javam", sanskrit: "मनोजवम्", meaning: "swift as thought"),
                ShlokaPada(word: "māruta-tulya-vegam", sanskrit: "मारुततुल्यवेगम्", meaning: "fast as the wind"),
                ShlokaPada(word: "jita-indriyam", sanskrit: "जितेन्द्रियम्", meaning: "master of senses"),
                ShlokaPada(word: "buddhimatām", sanskrit: "बुद्धिमताम्", meaning: "among the wise"),
                ShlokaPada(word: "variṣṭham", sanskrit: "वरिष्ठम्", meaning: "foremost"),
                ShlokaPada(word: "vāta-ātmajam", sanskrit: "वातात्मजम्", meaning: "son of Wind god"),
                ShlokaPada(word: "vānara-yūtha-mukhyam", sanskrit: "वानरयूथमुख्यम्", meaning: "vanara chieftain"),
                ShlokaPada(word: "śrī-rāma-dūtam", sanskrit: "श्रीरामदूतम्", meaning: "messenger of Rama"),
                ShlokaPada(word: "śaraṇam prapadye", sanskrit: "शरणं प्रपद्ये", meaning: "I surrender in refuge")
            ],
            chantText: "Manojavam maaruta tulya vegam jitendriyam buddhimataam varishtham. Vaataatmajam vaanara yootha mukhyam shree raama dootam sharanam prapadye."
        )
    ]

    public static func forChapter(id: String) -> SacredShloka? {
        all.first { $0.chapterId == id }
    }
}
