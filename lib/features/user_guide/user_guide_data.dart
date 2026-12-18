import 'package:flutter/material.dart';
import '../../core/l10n/app_strings.dart';

class LocalizedText {
  const LocalizedText({required this.en, required this.hi});

  final String en;
  final String hi;

  String resolve(AppLanguage lang) => lang == AppLanguage.hi ? hi : en;
}

class GuideExample {
  const GuideExample({
    required this.query,
    required this.result,
  });

  final LocalizedText query;
  final LocalizedText result;
}

class GuideSection {
  const GuideSection({
    required this.title,
    required this.summary,
    required this.steps,
    this.examples = const [],
    this.note,
  });

  final LocalizedText title;
  final LocalizedText summary;
  final List<LocalizedText> steps;
  final List<GuideExample> examples;
  final LocalizedText? note;
}

class GuideChapter {
  const GuideChapter({
    required this.id,
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.subtitle,
    required this.sections,
    this.showWorkflowDiagram = false,
    this.actionLabel,
    this.actionRoute,
    this.actionBranchIndex,
  });

  final String id;
  final IconData icon;
  final Color accentColor;
  final LocalizedText title;
  final LocalizedText subtitle;
  final List<GuideSection> sections;
  final bool showWorkflowDiagram;
  final LocalizedText? actionLabel;
  final String? actionRoute;
  final int? actionBranchIndex;
}

class GuideFaqItem {
  const GuideFaqItem({
    required this.question,
    required this.answer,
  });

  final LocalizedText question;
  final LocalizedText answer;
}

class UserGuideContent {
  UserGuideContent._();

  static const workflowSteps = <LocalizedText>[
    LocalizedText(en: '1. Select Domain', hi: '1. विधिक क्षेत्र चुनें'),
    LocalizedText(en: '2. Pick Direction', hi: '2. रूपांतरण दिशा चुनें'),
    LocalizedText(en: '3. Search / Browse', hi: '3. खोजें / देखें'),
    LocalizedText(en: '4. New Law First', hi: '4. नया कानून पहले'),
  ];

  static const List<GuideChapter> chapters = [
    GuideChapter(
      id: 'getting_started',
      icon: Icons.explore_outlined,
      accentColor: Color(0xFF0B1F4B),
      title: LocalizedText(
        en: '1. Getting Started & Navigation',
        hi: '1. शुरुआत और ऐप नेविगेशन',
      ),
      subtitle: LocalizedText(
        en: 'Bottom tabs, hamburger menu, offline architecture and date format',
        hi: 'निचले टैब, हैमबर्गर मेनू, ऑफ़लाइन कार्यप्रणाली और दिनांक प्रारूप',
      ),
      sections: [
        GuideSection(
          title: LocalizedText(
            en: 'Three Primary Bottom Navigation Tabs',
            hi: 'तीन मुख्य निचले नेविगेशन टैब',
          ),
          summary: LocalizedText(
            en: 'The app opens directly to the Converter tab and provides three color-coded bottom tabs.',
            hi: 'ऐप सीधे कन्वर्टर टैब पर खुलता है और नीचे तीन रंग-कोडित मुख्य टैब प्रदान करता है।',
          ),
          steps: [
            LocalizedText(
              en: 'Converter (Green): Convert and search provisions across IPC–BNS and CrPC–BNSS.',
              hi: 'कन्वर्टर (हरा): IPC–BNS और CrPC–BNSS की धाराओं को खोजें और रूपांतरित करें।',
            ),
            LocalizedText(
              en: 'Changes (Red): Review key statutory modifications, new offences, and repealed provisions.',
              hi: 'बदलाव (लाल): प्रमुख विधिक संशोधनों, नए प्रावधानों और निरसित धाराओं की समीक्षा करें।',
            ),
            LocalizedText(
              en: 'Situations (Royal Blue): Find relevant sections by real-world incident or procedural stage.',
              hi: 'परिस्थितियाँ (नीला): वास्तविक घटना या प्रक्रियात्मक चरण के आधार पर संबंधित धाराएँ खोजें।',
            ),
          ],
        ),
        GuideSection(
          title: LocalizedText(
            en: 'Hamburger Menu & Offline Design',
            hi: 'हैमबर्गर मेनू और 100% ऑफ़लाइन डिज़ाइन',
          ),
          summary: LocalizedText(
            en: 'Tap the top-left menu icon to access support and settings without needing an internet connection.',
            hi: 'बिना इंटरनेट के सहायता और सेटिंग्स खोलने के लिए ऊपर-बाएँ मेनू आइकन पर टैप करें।',
          ),
          steps: [
            LocalizedText(
              en: 'Menu order: About the Developer, Feedback & Suggestions, How to Use the App, and Settings.',
              hi: 'मेनू क्रम: डेवलपर के बारे में, प्रतिक्रिया और सुझाव, ऐप का उपयोग कैसे करें, और सेटिंग्स।',
            ),
            LocalizedText(
              en: 'All statutory records, mappings, and search indexes are stored locally in SQLite for zero-internet access.',
              hi: 'सभी विधिक अभिलेख, मैपिंग और खोज सूचकांक बिना इंटरनेट के उपयोग हेतु स्थानीय SQLite डेटाबेस में संग्रहीत हैं।',
            ),
            LocalizedText(
              en: 'All dates across the app follow the standardized DD/MM/YYYY format (for example, 01/07/2024).',
              hi: 'ऐप में सभी तिथियाँ मानक DD/MM/YYYY प्रारूप में दिखाई जाती हैं (उदाहरण: 01/07/2024)।',
            ),
          ],
        ),
      ],
    ),
    GuideChapter(
      id: 'domains_and_directions',
      icon: Icons.account_balance_outlined,
      accentColor: Color(0xFF15803D),
      title: LocalizedText(
        en: '2. Legal Domains & Conversion Directions',
        hi: '2. विधिक क्षेत्र और रूपांतरण दिशाएँ',
      ),
      subtitle: LocalizedText(
        en: 'Switching between Criminal Offences, Criminal Procedure and Evidence Law',
        hi: 'आपराधिक अपराध, आपराधिक प्रक्रिया और साक्ष्य विधि के बीच स्विच करना',
      ),
      showWorkflowDiagram: true,
      actionLabel: LocalizedText(en: 'Open Converter', hi: 'कन्वर्टर खोलें'),
      actionBranchIndex: 0,
      sections: [
        GuideSection(
          title: LocalizedText(
            en: 'Selecting a Legal Domain',
            hi: 'विधिक क्षेत्र का चयन',
          ),
          summary: LocalizedText(
            en: 'Use the domain selector bar at the top of Converter, Changes, and Situations to switch law pairs.',
            hi: 'अधिनियम युग्म बदलने के लिए कन्वर्टर, बदलाव और परिस्थितियाँ के शीर्ष पर दिए गए डोमेन चयनकर्ता का उपयोग करें।',
          ),
          steps: [
            LocalizedText(
              en: 'Criminal Offences (IPC ↔ BNS): Active with 943 statutory records, 576 correspondences, and 6 situation categories.',
              hi: 'आपराधिक अपराध (IPC ↔ BNS): 943 विधिक अभिलेखों, 576 पत्राचार और 6 परिस्थिति श्रेणियों के साथ सक्रिय।',
            ),
            LocalizedText(
              en: 'Criminal Procedure (CrPC ↔ BNSS): Active in this build with 535 CrPC and 531 BNSS sections, 537 correspondences, and 17 procedural situations.',
              hi: 'आपराधिक प्रक्रिया (CrPC ↔ BNSS): 535 CrPC और 531 BNSS धाराओं, 537 पत्राचार और 17 प्रक्रियात्मक परिस्थितियों के साथ सक्रिय।',
            ),
            LocalizedText(
              en: 'Law of Evidence (IEA ↔ BSA): Active with 185 IEA and 170 BSA sections, 181 correspondences, and 18 evidence-related situations (electronic records, CCTV, documents, presumptions, and witness examination).',
              hi: 'साक्ष्य विधि (IEA ↔ BSA): 185 IEA और 170 BSA धाराओं, 181 पत्राचार और 18 साक्ष्य परिस्थितियों (इलेक्ट्रॉनिक अभिलेख, CCTV, दस्तावेज़, उपधारणाएँ व साक्षी परीक्षा) के साथ सक्रिय।',
            ),
          ],
        ),
        GuideSection(
          title: LocalizedText(
            en: 'Using Bidirectional Conversion Toggles',
            hi: 'द्वि-दिशात्मक रूपांतरण टॉगल का उपयोग',
          ),
          summary: LocalizedText(
            en: 'Each active domain provides two equal-width direction buttons directly below the search bar.',
            hi: 'प्रत्येक सक्रिय डोमेन में खोज बार के ठीक नीचे दो समान-चौड़ाई वाले दिशा बटन होते हैं।',
          ),
          steps: [
            LocalizedText(
              en: 'In Criminal Offences, switch between IPC → BNS (default) and BNS → IPC.',
              hi: 'आपराधिक अपराध में IPC → BNS (डिफ़ॉल्ट) और BNS → IPC के बीच स्विच करें।',
            ),
            LocalizedText(
              en: 'In Criminal Procedure, switch between CrPC → BNSS (default) and BNSS → CrPC.',
              hi: 'आपराधिक प्रक्रिया में CrPC → BNSS (डिफ़ॉल्ट) और BNSS → CrPC के बीच स्विच करें।',
            ),
            LocalizedText(
              en: 'In Law of Evidence, switch between IEA → BSA (default) and BSA → IEA.',
              hi: 'साक्ष्य विधि में IEA → BSA (डिफ़ॉल्ट) और BSA → IEA के बीच स्विच करें।',
            ),
          ],
          examples: [
            GuideExample(
              query: LocalizedText(en: 'IPC 302 (IPC → BNS)', hi: 'IPC 302 (IPC → BNS)'),
              result: LocalizedText(en: 'Maps to BNS 103(1) — Punishment for murder', hi: 'BNS 103(1) से संबंधित — हत्या के लिए दंड'),
            ),
            GuideExample(
              query: LocalizedText(en: 'CrPC 154 (CrPC → BNSS)', hi: 'CrPC 154 (CrPC → BNSS)'),
              result: LocalizedText(en: 'Maps to BNSS 173 — Information in cognizable cases (FIR)', hi: 'BNSS 173 से संबंधित — संज्ञेय मामलों में इत्तिला (FIR)'),
            ),
            GuideExample(
              query: LocalizedText(en: 'IEA 65B (IEA → BSA)', hi: 'IEA 65B (IEA → BSA)'),
              result: LocalizedText(en: 'Maps to BSA 63 — Admissibility of electronic records', hi: 'BSA 63 से संबंधित — इलेक्ट्रॉनिक अभिलेखों की ग्राह्यता'),
            ),
          ],
        ),
      ],
    ),
    GuideChapter(
      id: 'search_and_converter',
      icon: Icons.search_rounded,
      accentColor: Color(0xFF0F766E),
      title: LocalizedText(
        en: '3. Searching by Section & Keywords',
        hi: '3. धारा संख्या और कीवर्ड द्वारा खोज',
      ),
      subtitle: LocalizedText(
        en: 'Section numbers, English terms, Hindi Devanagari and Roman Hindi search',
        hi: 'धारा संख्या, अंग्रेज़ी शब्द, हिंदी देवनागरी और रोमन हिंदी में खोज',
      ),
      actionLabel: LocalizedText(en: 'Try Search in Converter', hi: 'कन्वर्टर में खोजें'),
      actionBranchIndex: 0,
      sections: [
        GuideSection(
          title: LocalizedText(
            en: 'Smart Query Recognition',
            hi: 'स्मार्ट क्वेरी पहचान',
          ),
          summary: LocalizedText(
            en: 'Type a bare number, an Act + number, or everyday incident words in English, Hindi, or Roman Hindi.',
            hi: 'अंग्रेज़ी, हिंदी या रोमन हिंदी में केवल संख्या, अधिनियम + संख्या, या सामान्य घटना के शब्द लिखें।',
          ),
          steps: [
            LocalizedText(
              en: 'By Section Number: Enter "302", "IPC 302", "BNS 103", "CrPC 438", or "BNSS 173".',
              hi: 'धारा संख्या से: "302", "IPC 302", "BNS 103", "CrPC 438", या "BNSS 173" लिखें।',
            ),
            LocalizedText(
              en: 'By English Keywords: Search terms like "theft", "murder", "bail", "arrest", or "cheating".',
              hi: 'अंग्रेज़ी कीवर्ड से: "theft", "murder", "bail", "arrest", या "cheating" जैसे शब्द खोजें।',
            ),
            LocalizedText(
              en: 'By Hindi & Roman Hindi: Search "हत्या", "चोरी", "जमानत", "chori", or "zamanat" — offline FTS5 indexes match both.',
              hi: 'हिंदी व रोमन हिंदी से: "हत्या", "चोरी", "जमानत", "chori", या "zamanat" खोजें — ऑफ़लाइन FTS5 दोनों से परिणाम लाता है।',
            ),
          ],
          examples: [
            GuideExample(
              query: LocalizedText(en: 'Search: "जमानत" or "bail"', hi: 'खोजें: "जमानत" या "bail"'),
              result: LocalizedText(en: 'Finds bail & anticipatory bail sections (e.g., CrPC 438 ↔ BNSS 482)', hi: 'ज़मानत और अग्रिम ज़मानत धाराएँ (जैसे CrPC 438 ↔ BNSS 482) दिखाता है'),
            ),
            GuideExample(
              query: LocalizedText(en: 'Search: "chori"', hi: 'खोजें: "chori"'),
              result: LocalizedText(en: 'Matches Theft provisions (BNS 303 / IPC 378–379)', hi: 'चोरी से संबंधित प्रावधान (BNS 303 / IPC 378–379) दिखाता है'),
            ),
          ],
        ),
      ],
    ),
    GuideChapter(
      id: 'mappings_and_changes',
      icon: Icons.compare_arrows_rounded,
      accentColor: Color(0xFFDC2626),
      title: LocalizedText(
        en: '4. Mappings, New-Law-First & Changes Tab',
        hi: '4. मैपिंग प्रकार, नया-कानून-प्रथम और बदलाव टैब',
      ),
      subtitle: LocalizedText(
        en: 'New-law-first display rule, correspondence types, and related vs. exact equivalents',
        hi: 'नया-कानून-प्रथम नियम, पत्राचार के प्रकार, और संबंधित बनाम सटीक समतुल्य',
      ),
      actionLabel: LocalizedText(en: 'Open Changes Tab', hi: 'बदलाव टैब खोलें'),
      actionBranchIndex: 1,
      sections: [
        GuideSection(
          title: LocalizedText(
            en: 'Directional Converter Cards vs. New-Law-First Details',
            hi: 'दिशा-आधारित कन्वर्टर कार्ड बनाम नया-कानून-प्रथम विवरण',
          ),
          summary: LocalizedText(
            en: 'Converter cards follow your chosen conversion direction (Source left → Destination right), while Details, Comparison, and Changes always display the New Law first.',
            hi: 'कन्वर्टर कार्ड आपकी चुनी हुई दिशा (स्रोत बाएँ → गंतव्य दाएँ) का पालन करते हैं, जबकि विवरण, तुलना और बदलाव स्क्रीन हमेशा नया कानून पहले दिखाती हैं।',
          ),
          steps: [
            LocalizedText(
              en: 'Converter Cards: IPC → BNS shows IPC on the left and BNS on the right; switching to BNS → IPC shows BNS on the left and IPC on the right (same for CrPC ↔ BNSS and IEA ↔ BSA).',
              hi: 'कन्वर्टर कार्ड: IPC → BNS में बाएँ IPC और दाएँ BNS दिखता है; BNS → IPC चुनने पर बाएँ BNS और दाएँ IPC दिखता है (यही नियम CrPC ↔ BNSS और IEA ↔ BSA पर भी लागू होता है)।',
            ),
            LocalizedText(
              en: 'Section Details, Comparison & Changes: BNS 2023 / BNSS 2023 / BSA 2023 always appear at the top (primary), with IPC 1860 / CrPC 1973 / IEA 1872 below for historical reference.',
              hi: 'धारा विवरण, तुलना व बदलाव: BNS 2023 / BNSS 2023 / BSA 2023 हमेशा शीर्ष (प्राथमिक) पर रहते हैं और IPC 1860 / CrPC 1973 / IEA 1872 ऐतिहासिक संदर्भ हेतु नीचे।',
            ),
          ],
        ),
        GuideSection(
          title: LocalizedText(
            en: 'Mapping Types & Related vs. Exact Equivalents',
            hi: 'मैपिंग प्रकार और संबंधित बनाम सटीक समतुल्य',
          ),
          summary: LocalizedText(
            en: 'A mapped section is not always an identical copy; always check the mapping badge and comparison summary.',
            hi: 'मैप की गई धारा सदैव हूबहू समान नहीं होती; हमेशा मैपिंग बैज और तुलना सारांश अवश्य पढ़ें।',
          ),
          steps: [
            LocalizedText(
              en: 'Exact Equivalent (1:1): Substantially carries forward the provision with updated numbering.',
              hi: 'सटीक समतुल्य (1:1): अद्यतन धारा संख्या के साथ मूल प्रावधान को मुख्यतः यथावत रखता है।',
            ),
            LocalizedText(
              en: 'Partial / Modified: Related provision where punishments, timelines, ingredients, or procedures changed.',
              hi: 'आंशिक / संशोधित: संबंधित प्रावधान जहाँ दंड, समय-सीमा, तत्व या प्रक्रिया में बदलाव हुआ है।',
            ),
            LocalizedText(
              en: 'One-to-Many (1:N) & Many-to-One (N:1): One old section split into multiple new sections, or multiple old sections merged into one.',
              hi: 'एक-से-अनेक (1:N) व अनेक-से-एक (N:1): एक पुरानी धारा कई नई धाराओं में बँटी या कई पुरानी धाराएँ एक में समाहित हुईं।',
            ),
            LocalizedText(
              en: 'New Provision / Repealed or Omitted: Newly introduced sections (e.g., BNSS 530 electronic trial) or deleted old sections (e.g., CrPC 8 Metropolitan areas).',
              hi: 'नया प्रावधान / निरसित या विलोपित: नए जोड़े गए प्रावधान (जैसे BNSS 530 इलेक्ट्रॉनिक विचारण) या हटाई गई धाराएँ (जैसे CrPC 8 महानगर क्षेत्र)।',
            ),
          ],
          note: LocalizedText(
            en: 'Important: A "related" or "partial" correspondence highlights legislative continuity, not legal equivalence. Always read both full texts before citing.',
            hi: 'महत्वपूर्ण: "संबंधित" या "आंशिक" पत्राचार विधिक निरंतरता दर्शाता है, पूर्ण समानता नहीं। उद्धरण देने से पहले दोनों मूल पाठ अवश्य पढ़ें।',
          ),
        ),
      ],
    ),
    GuideChapter(
      id: 'situations_and_details',
      icon: Icons.gavel_rounded,
      accentColor: Color(0xFF2563EB),
      title: LocalizedText(
        en: '5. Situations Finder & Section Details',
        hi: '5. परिस्थितियाँ खोजक और धारा विवरण',
      ),
      subtitle: LocalizedText(
        en: 'Browsing by incident or procedure stage and reading full statutory text',
        hi: 'घटना या प्रक्रियात्मक चरण से खोज और संपूर्ण वैधानिक पाठ पढ़ना',
      ),
      actionLabel: LocalizedText(en: 'Open Situations Tab', hi: 'परिस्थितियाँ टैब खोलें'),
      actionBranchIndex: 2,
      sections: [
        GuideSection(
          title: LocalizedText(
            en: 'Using the Situations Tab',
            hi: 'परिस्थितियाँ टैब का उपयोग',
          ),
          summary: LocalizedText(
            en: 'Ideal when you know the real-life situation or police/court stage but not the section number.',
            hi: 'जब आपको वास्तविक घटना या पुलिस/न्यायालय चरण पता हो पर धारा संख्या न पता हो, तब यह अत्यंत उपयोगी है।',
          ),
          steps: [
            LocalizedText(
              en: 'Select Offences (6 categories) or Procedure (17 stages such as FIR/e-FIR, Arrest, Bail, Search & Seizure, Trial).',
              hi: 'अपराध (6 श्रेणियाँ) या प्रक्रिया (17 चरण जैसे FIR/e-FIR, गिरफ्तारी, ज़मानत, तलाशी व ज़ब्ती, विचारण) चुनें।',
            ),
            LocalizedText(
              en: 'Tap any situation card to view all linked new and old sections with direct links to full details.',
              hi: 'किसी भी परिस्थिति कार्ड पर टैप करके सभी संबंधित नई व पुरानी धाराएँ और उनके पूर्ण विवरण देखें।',
            ),
          ],
        ),
        GuideSection(
          title: LocalizedText(
            en: 'Reading Section & Comparison Details',
            hi: 'धारा और तुलना विवरण पढ़ना',
          ),
          summary: LocalizedText(
            en: 'Tap any card to inspect the full statutory text, subsections, exceptions, comparison summary, and source reference.',
            hi: 'पूर्ण वैधानिक पाठ, उपधाराएँ, अपवाद, तुलना सारांश और स्रोत संदर्भ देखने के लिए किसी भी कार्ड पर टैप करें।',
          ),
          steps: [
            LocalizedText(
              en: 'Section Details: Displays chapter title, full statutory wording, subsections/explanations, and linked correspondences.',
              hi: 'धारा विवरण: अध्याय का नाम, संपूर्ण वैधानिक पाठ, उपधाराएँ/स्पष्टीकरण और जुड़े पत्राचार दिखाता है।',
            ),
            LocalizedText(
              en: 'Comparison Screen: Places New Law first and Old Law second, followed by key differences, exceptions, and official source citations.',
              hi: 'तुलना स्क्रीन: पहले नया कानून और फिर पुराना कानून दिखाती है, साथ ही प्रमुख अंतर, अपवाद और आधिकारिक स्रोत संदर्भ देती है।',
            ),
          ],
        ),
      ],
    ),
    GuideChapter(
      id: 'verification_and_history',
      icon: Icons.verified_user_outlined,
      accentColor: Color(0xFFB45309),
      title: LocalizedText(
        en: '6. Verification, Sources & Historical Law',
        hi: '6. सत्यापन, स्रोत और ऐतिहासिक कानून की प्रयोज्यता',
      ),
      subtitle: LocalizedText(
        en: 'Source references, translation qualifications, and pre-01/07/2024 applicability',
        hi: 'स्रोत संदर्भ, अनुवाद योग्यता और 01/07/2024 से पूर्व के मामलों की प्रयोज्यता',
      ),
      sections: [
        GuideSection(
          title: LocalizedText(
            en: 'Verification Qualifications & Source Transparency',
            hi: 'सत्यापन योग्यता और स्रोत पारदर्शिता',
          ),
          summary: LocalizedText(
            en: 'The app distinguishes official statutory texts from AI-assisted Hindi translations and pending verifications.',
            hi: 'ऐप आधिकारिक वैधानिक पाठ को AI-सहायता प्राप्त हिंदी अनुवाद और लंबित सत्यापन से स्पष्ट रूप से अलग रखता है।',
          ),
          steps: [
            LocalizedText(
              en: 'Official English sources include NCRB Sankalan tables, India Code, eCourts PDFs, and Gazette publications.',
              hi: 'आधिकारिक अंग्रेज़ी स्रोतों में NCRB संकलन तालिकाएँ, इंडिया कोड, ई-कोर्ट्स PDF और राजपत्र प्रकाशन शामिल हैं।',
            ),
            LocalizedText(
              en: 'Where official Unicode Hindi Gazette text was unavailable, clean AI-assisted Hindi translations are clearly marked as reference aids.',
              hi: 'जहाँ आधिकारिक यूनिकोड हिंदी राजपत्र पाठ उपलब्ध नहीं था, वहाँ स्पष्ट रूप से संदर्भ सहायता हेतु स्वच्छ AI-सहायता प्राप्त हिंदी अनुवाद दिया गया है।',
            ),
            LocalizedText(
              en: 'Unverified or conflicting comparisons carry a concise qualification on their details screen so uncertain data is never presented as final.',
              hi: 'असत्यापित या विवादित तुलनाओं पर उनके विवरण पृष्ठ पर संक्षिप्त योग्यता नोट दिखाया जाता है।',
            ),
          ],
        ),
        GuideSection(
          title: LocalizedText(
            en: 'Historical Legal Applicability (Before 01/07/2024)',
            hi: 'ऐतिहासिक विधिक प्रयोज्यता (01/07/2024 से पूर्व)',
          ),
          summary: LocalizedText(
            en: 'BNS 2023 and BNSS 2023 took effect on 01/07/2024, but IPC 1860 and CrPC 1973 remain legally relevant.',
            hi: 'BNS 2023 और BNSS 2023 दिनांक 01/07/2024 से लागू हुए, परंतु IPC 1860 और CrPC 1973 अभी भी विधिक रूप से प्रासंगिक हैं।',
          ),
          steps: [
            LocalizedText(
              en: 'Offences committed before 01/07/2024 and pending investigations/trials initiated prior to that date continue under savings provisions.',
              hi: '01/07/2024 से पहले किए गए अपराध और उससे पूर्व प्रारंभ हुई जाँच/विचारण व्यावृत्ति (savings) उपबंधों के अधीन चलते रहते हैं।',
            ),
            LocalizedText(
              en: 'This guide is an informational legal reference and not formal legal advice; always verify against the Gazette for court filings.',
              hi: 'यह मार्गदर्शिका केवल सूचनात्मक संदर्भ है, औपचारिक विधिक सलाह नहीं; न्यायालय में प्रस्तुति से पहले राजपत्र से मिलान अवश्य करें।',
            ),
          ],
        ),
      ],
    ),
    GuideChapter(
      id: 'language_settings_feedback',
      icon: Icons.tune_rounded,
      accentColor: Color(0xFF475569),
      title: LocalizedText(
        en: '7. Language, Settings & Reporting Issues',
        hi: '7. भाषा, सेटिंग्स और त्रुटि रिपोर्ट करना',
      ),
      subtitle: LocalizedText(
        en: 'Switching English/Hindi, offline preferences, and sending feedback',
        hi: 'अंग्रेज़ी/हिंदी बदलना, ऑफ़लाइन प्राथमिकताएँ और प्रतिक्रिया भेजना',
      ),
      actionLabel: LocalizedText(en: 'Open Settings', hi: 'सेटिंग्स खोलें'),
      actionRoute: '/settings',
      sections: [
        GuideSection(
          title: LocalizedText(
            en: 'Switching Between English & Hindi',
            hi: 'अंग्रेज़ी और हिंदी के बीच स्विच करना',
          ),
          summary: LocalizedText(
            en: 'Open Menu → Settings → Language to switch the entire interface and legal content immediately.',
            hi: 'पूरा इंटरफ़ेस और विधिक सामग्री तुरंत बदलने के लिए मेनू → सेटिंग्स → भाषा खोलें।',
          ),
          steps: [
            LocalizedText(
              en: 'Select English or हिंदी; your choice is saved locally and persists across app restarts.',
              hi: 'English या हिंदी चुनें; आपकी पसंद स्थानीय रूप से सहेजी जाती है और ऐप पुनः खोलने पर बनी रहती है।',
            ),
            LocalizedText(
              en: 'Settings also displays offline database status and app version information.',
              hi: 'सेटिंग्स में ऑफ़लाइन डेटाबेस स्थिति और ऐप संस्करण की जानकारी भी दिखती है।',
            ),
          ],
        ),
        GuideSection(
          title: LocalizedText(
            en: 'Submitting Feedback & Legal Data Corrections',
            hi: 'प्रतिक्रिया और विधिक डेटा सुधार भेजना',
          ),
          summary: LocalizedText(
            en: 'Use Menu → Feedback & Suggestions to report bugs, translation issues, or mapping discrepancies.',
            hi: 'बग, अनुवाद समस्या या मैपिंग त्रुटि की रिपोर्ट करने के लिए मेनू → प्रतिक्रिया और सुझाव का उपयोग करें।',
          ),
          steps: [
            LocalizedText(
              en: 'Choose a category (e.g., Incorrect Legal Information or Incorrect IPC–BNS Mapping) — the Subject auto-populates.',
              hi: 'एक श्रेणी चुनें (जैसे गलत विधिक जानकारी या गलत IPC–BNS मैपिंग) — विषय स्वतः भर जाता है।',
            ),
            LocalizedText(
              en: 'Optionally include Act name, section number, and official source reference, then tap Review Feedback to open your email app or copy the formatted report.',
              hi: 'वैकल्पिक रूप से अधिनियम, धारा संख्या और आधिकारिक स्रोत लिखें, फिर ईमेल ऐप खोलने या रिपोर्ट कॉपी करने के लिए "प्रतिक्रिया की समीक्षा करें" पर टैप करें।',
            ),
          ],
        ),
      ],
    ),
  ];

  static const List<GuideFaqItem> faqs = [
    GuideFaqItem(
      question: LocalizedText(
        en: 'Does this app require an internet connection?',
        hi: 'क्या इस ऐप के लिए इंटरनेट कनेक्शन आवश्यक है?',
      ),
      answer: LocalizedText(
        en: 'No. All legal sections, correspondences, comparison summaries, situations, and this User Guide work 100% offline using the local SQLite database. Internet is only needed if you choose to send an email from Feedback & Suggestions or open an external website link.',
        hi: 'नहीं। सभी विधिक धाराएँ, पत्राचार, तुलना सारांश, परिस्थितियाँ और यह उपयोगकर्ता मार्गदर्शिका स्थानीय SQLite डेटाबेस से 100% ऑफ़लाइन काम करते हैं। इंटरनेट केवल तभी आवश्यक है जब आप प्रतिक्रिया पृष्ठ से ईमेल भेजना चाहें या कोई बाहरी वेबसाइट लिंक खोलें।',
      ),
    ),
    GuideFaqItem(
      question: LocalizedText(
        en: 'How does Electronic Evidence (IEA 65B) map in BSA 2023?',
        hi: 'BSA 2023 में इलेक्ट्रॉनिक साक्ष्य (IEA 65B) की मैपिंग कैसे की गई है?',
      ),
      answer: LocalizedText(
        en: 'Under Law of Evidence, IEA 65B corresponds to BSA 63 (with BSA 61 newly recognizing electronic/digital records on par with documents). Always review the full comparison and Schedule certificate requirements before relying on a provision.',
        hi: 'साक्ष्य विधि के अंतर्गत IEA 65B का मिलान BSA 63 से है (साथ ही BSA 61 इलेक्ट्रॉनिक/डिजिटल अभिलेखों को दस्तावेज़ के समान मान्यता देता है)। किसी प्रावधान पर निर्भर होने से पहले पूर्ण तुलना और अनुसूची प्रमाणपत्र शर्तें अवश्य देखें।',
      ),
    ),
    GuideFaqItem(
      question: LocalizedText(
        en: 'What is the difference between a related provision and an exact equivalent?',
        hi: 'संबंधित प्रावधान और सटीक समतुल्य में क्या अंतर है?',
      ),
      answer: LocalizedText(
        en: 'An exact equivalent (1:1) preserves the core legal rule with updated numbering. A related or partial correspondence means the subject matter corresponds, but punishments, timelines, exceptions, or subsections may have changed under the new law.',
        hi: 'सटीक समतुल्य (1:1) अद्यतन संख्या के साथ मूल विधिक नियम को यथावत रखता है। संबंधित या आंशिक पत्राचार का अर्थ है कि विषय समान है, परंतु नए कानून में दंड, समय-सीमा, अपवाद या उपधाराएँ बदली हो सकती हैं।',
      ),
    ),
    GuideFaqItem(
      question: LocalizedText(
        en: 'Why are BNS and BNSS shown above IPC and CrPC?',
        hi: 'IPC और CrPC के ऊपर BNS और BNSS क्यों दिखाए जाते हैं?',
      ),
      answer: LocalizedText(
        en: 'BNS 2023 and BNSS 2023 are the current laws in force from 01/07/2024, so the app prioritizes the active legislation first while keeping IPC 1860 and CrPC 1973 below for historical and transitional reference.',
        hi: 'BNS 2023 और BNSS 2023 दिनांक 01/07/2024 से प्रभावी वर्तमान कानून हैं, इसलिए ऐप सक्रिय कानून को पहले दिखाता है और ऐतिहासिक व संक्रमणकालीन संदर्भ के लिए IPC 1860 व CrPC 1973 को नीचे रखता है।',
      ),
    ),
    GuideFaqItem(
      question: LocalizedText(
        en: 'Why could a keyword search return no results?',
        hi: 'कीवर्ड खोजने पर कभी-कभी कोई परिणाम क्यों नहीं दिखता?',
      ),
      answer: LocalizedText(
        en: 'Check that you have selected the right Legal Domain (Criminal Offences vs. Criminal Procedure) and the right direction toggle, or try searching a shorter root word or exact section number.',
        hi: 'जाँचें कि आपने सही विधिक क्षेत्र (आपराधिक अपराध बनाम आपराधिक प्रक्रिया) और सही दिशा टॉगल चुना है, या छोटा मूल शब्द अथवा सटीक धारा संख्या लिखकर खोजें।',
      ),
    ),
    GuideFaqItem(
      question: LocalizedText(
        en: 'How can I report an error in a section text, Hindi translation, or mapping?',
        hi: 'मैं किसी धारा के पाठ, हिंदी अनुवाद या मैपिंग में त्रुटि की रिपोर्ट कैसे करूँ?',
      ),
      answer: LocalizedText(
        en: 'Open the top-left Menu → Feedback & Suggestions, select "Incorrect Legal Information", "Incorrect IPC–BNS Mapping", or "Hindi Translation Issue", and submit the details with optional official source references.',
        hi: 'ऊपर-बाएँ मेनू → प्रतिक्रिया और सुझाव खोलें, "गलत विधिक जानकारी", "गलत IPC–BNS मैपिंग", या "हिंदी अनुवाद समस्या" चुनें, और वैकल्पिक आधिकारिक स्रोत संदर्भ के साथ विवरण भेजें।',
      ),
    ),
  ];
}

