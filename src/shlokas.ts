export interface ShlokaPada {
  word: string;
  sanskrit: string;
  meaning: string;
}

export interface SacredShloka {
  id: string;
  chapterId: string;
  title: string;
  source: string;
  devanagari: string;
  iast: string;
  translation: string;
  padaChedha: ShlokaPada[];
  chantText: string;
}

export const SACRED_SHLOKAS: SacredShloka[] = [
  {
    id: "gita-2-47",
    chapterId: "arjunas-despair-and-the-gita--2",
    title: "The Sovereign Law of Action (Nishkama Karma)",
    source: "Bhagavad Gita 2.47",
    devanagari: "कर्मण्येवाधिकारस्ते मा फलेषु कदाचन।\nमा कर्मफलहेतुर्भूर्मा ते सङ्गोऽस्त्वकर्मणि॥",
    iast: "karmaṇy evādhikāras te mā phaleṣu kadācana |\nmā karma-phala-hetur bhūr mā te saṅgo 'stv akarmaṇi ||",
    translation:
      "You have a right only to performing your duty, never to the fruits of action. Let not the fruit of action be your motive, nor let your attachment be to inaction.",
    padaChedha: [
      { word: "karmaṇi", sanskrit: "कर्मणि", meaning: "in prescribed duty / action" },
      { word: "eva", sanskrit: "एव", meaning: "only / alone" },
      { word: "adhikāraḥ", sanskrit: "अधिकारः", meaning: "right / entitlement" },
      { word: "te", sanskrit: "ते", meaning: "your" },
      { word: "mā", sanskrit: "मा", meaning: "never / let not" },
      { word: "phaleṣu", sanskrit: "फलेषु", meaning: "in fruits / outcomes" },
      { word: "kadācana", sanskrit: "कदाचन", meaning: "at any time" },
      { word: "karma-phala-hetuḥ", sanskrit: "कर्मफलहेतुः", meaning: "motivated by rewards of action" },
      { word: "bhūḥ", sanskrit: "भूः", meaning: "become" },
      { word: "saṅgaḥ", sanskrit: "सङ्गः", meaning: "attachment" },
      { word: "astu", sanskrit: "अस्तु", meaning: "let there be" },
      { word: "akarmaṇi", sanskrit: "अकर्मणि", meaning: "to inaction / lethargy" },
    ],
    chantText: "Karmanye vaadhikaaraste maa phaleshu kadaachana. Maa karma phala heturbhoor maa te sango stvakarmany.",
  },
  {
    id: "gita-4-7-8",
    chapterId: "arjunas-despair-and-the-gita--1",
    title: "The Descent for Dharma (Avatāra Vow)",
    source: "Bhagavad Gita 4.7–8",
    devanagari:
      "यदा यदा हि धर्मस्य ग्लानिर्भवति भारत।\nअभ्युत्थानमधर्मस्य तदात्मानं सृजाम्यहम्॥\nपरित्राणाय साधूनां विनाशाय च दुष्कृताम्।\nधर्मसंस्थापनार्थाय सम्भवामि युगे युगे॥",
    iast:
      "yadā yadā hi dharmasya glānir bhavati bhārata |\nabhyutthānam adharmasya tadātmānaṁ sṛjāmy aham ||\nparitrāṇāya sādhūnāṁ vināśāya ca duṣkṛtām |\ndharma-saṁsthāpanārthāya sambhavāmi yuge yuge ||",
    translation:
      "Whenever there is a decline in righteousness, O Bharata, and an uprising of unrighteousness, then I manifest Myself. For the protection of the good, the destruction of evil, and for establishing dharma, I come into being in every age.",
    padaChedha: [
      { word: "yadā yadā", sanskrit: "यदा यदा", meaning: "whenever" },
      { word: "dharmasya", sanskrit: "धर्मस्य", meaning: "of righteousness / dharma" },
      { word: "glāniḥ", sanskrit: "ग्लानिः", meaning: "decline / decay" },
      { word: "bhavati", sanskrit: "भवति", meaning: "occurs" },
      { word: "abhyutthānam", sanskrit: "अभ्युत्थानम्", meaning: "rising / ascendancy" },
      { word: "adharmasya", sanskrit: "अधर्मस्य", meaning: "of unrighteousness" },
      { word: "tadā", sanskrit: "तदा", meaning: "then" },
      { word: "sṛjāmi aham", sanskrit: "सृजामि अहम्", meaning: "I manifest Myself" },
      { word: "paritrāṇāya", sanskrit: "परित्राणाय", meaning: "for the deliverance / protection" },
      { word: "sādhūnām", sanskrit: "साधूनाम्", meaning: "of the virtuous" },
      { word: "vināśāya", sanskrit: "विनाशाय", meaning: "for the destruction" },
      { word: "duṣkṛtām", sanskrit: "दुष्कृताम्", meaning: "of evil-doers" },
      { word: "dharma-saṁsthāpana-arthāya", sanskrit: "धर्मसंस्थापनार्थाय", meaning: "to firmly establish dharma" },
      { word: "sambhavāmi", sanskrit: "सम्भवामि", meaning: "I manifest / take birth" },
      { word: "yuge yuge", sanskrit: "युगे युगे", meaning: "in age after age" },
    ],
    chantText:
      "Yadaa yadaa hi dharmasya glaanir bhavati bhaarata. Abhyutthaanam adharmasya tadaatmaanam srijaamyaham. Paritraanaaya saadhoonaam vinaashaaya cha dushkritaam. Dharma samsthaapanaarthaaya sambhavaami yuge yuge.",
  },
  {
    id: "yaksha-wonder",
    chapterId: "the-yakshas-questions--2",
    title: "The Ultimate Wonder (Kim Āścaryam)",
    source: "Mahabharata, Vana Parva 313.116",
    devanagari:
      "अहन्यहनि भूतानि गच्छन्तीह यमालयम्।\nशेषाः स्थावरमिच्छन्ति किमाश्चर्यमतः परम्॥",
    iast:
      "ahany ahani bhūtāni gacchantīha yamālayam |\nśeṣāḥ sthāvaram icchanti kim āścaryam ataḥ param ||",
    translation:
      "Day after day, countless living beings depart for the abode of Death; yet those who remain believe they will live forever. What greater wonder could there be than this?",
    padaChedha: [
      { word: "ahani ahani", sanskrit: "अहन्यहनि", meaning: "day after day / daily" },
      { word: "bhūtāni", sanskrit: "भूतानि", meaning: "living beings" },
      { word: "gacchanti", sanskrit: "गच्छन्ति", meaning: "depart / go" },
      { word: "iha", sanskrit: "इह", meaning: "here in this world" },
      { word: "yama-ālayam", sanskrit: "यमालयम्", meaning: "to the realm of Yama (Death)" },
      { word: "śeṣāḥ", sanskrit: "शेषाः", meaning: "the remaining ones" },
      { word: "sthāvaram", sanskrit: "स्थावरम्", meaning: "permanence / immortality" },
      { word: "icchanti", sanskrit: "इच्छन्ति", meaning: "desire / assume" },
      { word: "kim", sanskrit: "किम्", meaning: "what" },
      { word: "āścaryam", sanskrit: "आश्चर्यम्", meaning: "wonder / marvel" },
      { word: "ataḥ param", sanskrit: "अतः परम्", meaning: "greater than this" },
    ],
    chantText:
      "Ahany ahani bhootaani gacchanteaha yamaalayam. Sheshaah sthaavaram icchanti kim aashcharyam atah param.",
  },
  {
    id: "mahamrityunjaya",
    chapterId: "neelakantha-shiva-drinks-the-poison--2",
    title: "The Great Death-Transcending Mantra (Mahāmṛtyuñjaya)",
    source: "Rigveda 7.59.12 / Shiva Purana",
    devanagari:
      "ॐ त्र्यम्बकं यजामहे सुगन्धिं पुष्टिवर्धनम्।\nउर्वारुकमिव बन्धनान्मृत्योर्मुक्षीय मामृतात्॥",
    iast:
      "oṁ try-ambakaṁ yajāmahe sugandhiṁ puṣṭi-vardhanam |\nurvārukam iva bandhanān mṛtyor mukṣīya māmṛtāt ||",
    translation:
      "We worship the Three-Eyed Lord (Shiva), fragrant and ever-nourishing all beings. As a ripe gourd is freed from its vine, may we be liberated from death and fear, never severed from immortality.",
    padaChedha: [
      { word: "om", sanskrit: "ॐ", meaning: "the primordial cosmic vibration" },
      { word: "try-ambakam", sanskrit: "त्र्यम्बकम्", meaning: "the Three-Eyed Lord" },
      { word: "yajāmahe", sanskrit: "यजामहे", meaning: "we worship / revere" },
      { word: "sugandhim", sanskrit: "सुगन्धिम्", meaning: "the fragrant / sweet-scented" },
      { word: "puṣṭi-vardhanam", sanskrit: "पुष्टिवर्धनम्", meaning: "nourisher of life and vitality" },
      { word: "urvārukam iva", sanskrit: "उर्वारुकमिव", meaning: "like a cucumber/gourd" },
      { word: "bandhanāt", sanskrit: "बन्धनात्", meaning: "from bondage / stem" },
      { word: "mṛtyoḥ", sanskrit: "मृत्योः", meaning: "from mortality / death" },
      { word: "mukṣīya", sanskrit: "मुक्षीय", meaning: "may I be liberated" },
      { word: "mā amṛtāt", sanskrit: "मा अमृतात्", meaning: "not from immortality" },
    ],
    chantText:
      "Om tryambakam yajaamahe sugandhim pushtivardhanam. Urvaarukam iva bandhanaan mrityor muksheeya maamritaat.",
  },
  {
    id: "mahishasuramardini-opening",
    chapterId: "mahishasura-mardini--2",
    title: "Invocation of the Mountain's Daughter (Devī Stuti)",
    source: "Devi Mahatmyam / Mahishasuramardini Stotram",
    devanagari:
      "अयि गिरिनन्दिनि नन्दितमेदिनि विश्वविनोदिनि नन्दनुते।\nगिरिवरविन्ध्यशिरोऽधिनिवासिनि विष्णुविलासिनि जिष्णुनुते॥",
    iast:
      "ayi giri-nandini nandita-medini viśva-vinodini nanda-nute |\ngiri-vara-vindhya-śiro-'dhi-nivāsini viṣṇu-vilāsini jiṣṇu-nute ||",
    translation:
      "O Daughter of the sacred Mountain, who fills the earth with joy, who delights the cosmos, praised by Nanda! Dweller on the peaks of the majestic Vindhyas, who rejoices with Vishnu, revered by Indra!",
    padaChedha: [
      { word: "ayi", sanskrit: "अयि", meaning: "O Divine Mother" },
      { word: "giri-nandini", sanskrit: "गिरिनन्दिनि", meaning: "daughter of the mountain" },
      { word: "nandita-medini", sanskrit: "नन्दितमेदिनि", meaning: "one who gladdens the earth" },
      { word: "viśva-vinodini", sanskrit: "विश्वविनोदिनि", meaning: "delighter of the entire universe" },
      { word: "vindhya-śiro-nivāsini", sanskrit: "विन्ध्यशिरोनिवासिनि", meaning: "dwelling on Vindhya summits" },
      { word: "viṣṇu-vilāsini", sanskrit: "विष्णुविलासिनि", meaning: "delight of Lord Vishnu" },
      { word: "jiṣṇu-nute", sanskrit: "जिष्णुनुते", meaning: "praised by the victorious" },
    ],
    chantText:
      "Ayi girinandini nanditamedini vishvavinodini nandanute. Girivaravindhya shirodhinivaasini vishnuvilaasini jishnunute.",
  },
  {
    id: "narasimha-maha-mantra",
    chapterId: "prahlada-and-narasimha--2",
    title: "The Fierce Protector (Narasiṁha Mahā-Mantra)",
    source: "Narasimha Purana / Padma Purana",
    devanagari:
      "उग्रं वीरं महाविष्णुं ज्वलन्तं सर्वतोमुखम्।\nनृसिंहं भीषणं भद्रं मृत्युमृत्युं नमाम्यहम्॥",
    iast:
      "ugraṁ vīraṁ mahā-viṣṇuṁ jvalantaṁ sarvato-mukham |\nnṛsiṁhaṁ bhīṣaṇaṁ bhadraṁ mṛtyu-mṛtyuṁ namāmy aham ||",
    translation:
      "I bow before the ferocious and heroic Maha-Vishnu, burning with splendor from every side, the terrible yet supremely auspicious Narasimha, the death of Death itself.",
    padaChedha: [
      { word: "ugram", sanskrit: "उग्रम्", meaning: "ferocious / formidable" },
      { word: "vīram", sanskrit: "वीरम्", meaning: "valiant / heroic" },
      { word: "mahā-viṣṇum", sanskrit: "महाविष्णुम्", meaning: "the Supreme Vishnu" },
      { word: "jvalantam", sanskrit: "ज्वलन्तम्", meaning: "radiant / ablaze with divine light" },
      { word: "sarvato-mukham", sanskrit: "सर्वतोमुखम्", meaning: "with faces turned everywhere" },
      { word: "nṛsiṁham", sanskrit: "नृसिंहम्", meaning: "the Man-Lion avatar" },
      { word: "bhīṣaṇam", sanskrit: "भीषणम्", meaning: "terrifying to adharma" },
      { word: "bhadram", sanskrit: "भद्रम्", meaning: "supremely auspicious to devotees" },
      { word: "mṛtyu-mṛtyum", sanskrit: "मृत्युमृत्युम्", meaning: "the death of death itself" },
      { word: "namāmi aham", sanskrit: "नमामि अहम्", meaning: "I prostrate / bow" },
    ],
    chantText:
      "Ugram veeram mahaavishnum jvalantam sarvatomukham. Nrisimham bheeshanam bhadram mrityu mrityum namaamyaham.",
  },
  {
    id: "hanuman-dhyanam",
    chapterId: "hanumans-leap-to-lanka--2",
    title: "Meditation on the Messenger of Rama (Hanumān Dhyānam)",
    source: "Valmiki Ramayana, Dhyana Shloka",
    devanagari:
      "मनोजवं मारुततुल्यवेगं जितेन्द्रियं बुद्धिमतां वरिष्ठम्।\nवातात्मजं वानरयूथमुख्यं श्रीरामदूतं शरणं प्रपद्ये॥",
    iast:
      "mano-javaṁ māruta-tulya-vegaṁ jitendriyaṁ buddhimatāṁ variṣṭham |\nvātātmajaṁ vānara-yūtha-mukhyaṁ śrī-rāma-dūtaṁ śaraṇaṁ prapadye ||",
    translation:
      "Speedy as the mind and swift as the wind, master of all senses, supreme among the wise, son of the Wind God, chieftain of the vanaras, and sacred envoy of Sri Rama—in him I take refuge.",
    padaChedha: [
      { word: "mano-javam", sanskrit: "मनोजवम्", meaning: "swift as thought / mind" },
      { word: "māruta-tulya-vegam", sanskrit: "मारुततुल्यवेगम्", meaning: "with velocity equal to the wind" },
      { word: "jita-indriyam", sanskrit: "जितेन्द्रियम्", meaning: "victor over the senses" },
      { word: "buddhimatām", sanskrit: "बुद्धिमताम्", meaning: "among the wise" },
      { word: "variṣṭham", sanskrit: "वरिष्ठम्", meaning: "foremost / most eminent" },
      { word: "vāta-ātmajam", sanskrit: "वातात्मजम्", meaning: "son of the Wind God (Vayu)" },
      { word: "vānara-yūtha-mukhyam", sanskrit: "वानरयूथमुख्यम्", meaning: "leader of the vanara host" },
      { word: "śrī-rāma-dūtam", sanskrit: "श्रीरामदूतम्", meaning: "envoy of Lord Sri Rama" },
      { word: "śaraṇam prapadye", sanskrit: "शरणं प्रपद्ये", meaning: "I surrender in refuge" },
    ],
    chantText:
      "Manojavam maaruta tulya vegam jitendriyam buddhimataam varishtham. Vaataatmajam vaanara yootha mukhyam shree raama dootam sharanam prapadye.",
  },
];

export function getShlokaForChapter(chapterId: string): SacredShloka | undefined {
  return SACRED_SHLOKAS.find((s) => s.chapterId === chapterId);
}
