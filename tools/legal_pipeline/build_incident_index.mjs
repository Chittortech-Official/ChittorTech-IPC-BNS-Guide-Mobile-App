import fs from 'node:fs';
import path from 'node:path';

const datasetPath = path.resolve('tools/legal_pipeline/staging/legal_dataset_repaired_option_a.json');
const dataset = JSON.parse(fs.readFileSync(datasetPath, 'utf8'));
const sectionById = new Map(dataset.sections.map((s) => [s.id, s]));

function normalize(str) {
  return str
    .normalize('NFC')
    .toLowerCase()
    .replace(/[\u200B-\u200D\uFEFF]/g, '')
    .replace(/[^\p{L}\p{N}\s()]/gu, ' ')
    .replace(/\s+/g, ' ')
    .trim();
}

function m(sectionId, role, status, noteEn, noteHi) {
  const sec = sectionById.get(sectionId);
  if (!sec) {
    throw new Error(`Invalid sectionId "${sectionId}" — not found in production dataset.`);
  }
  return {
    section_id: sectionId,
    act_code: sec.act_code,
    section_number: sec.section_number,
    role, // definition | punishment | aggravated | attempt_abetment | related
    verification_status: status, // verified | pending_verification | needs_review
    source_reference: sec.source_url || 'India Code / NCRB Sankalan',
    note_en: noteEn,
    note_hi: noteHi,
  };
}

// 14 comprehensive incident categories -> 56 granular sub-incidents
const INCIDENTS = [
  // === CATEGORY 1: Murder and Offences Against Life ===
  {
    id: 'inc_murder',
    category_code: 'LIFE',
    category_en: 'Murder & Offences Against Life',
    category_hi: 'हत्या एवं जीवन के विरुद्ध अपराध',
    title_en: 'Murder & Homicide',
    title_hi: 'हत्या एवं मानव वध',
    en: [
      'murder', 'homicide', 'killing', 'intentional killing', 'fatal assault',
      'honour killing', 'contract killing', 'poisoning to death', 'brutal killing',
      'cold blooded murder', 'slaying', 'culpable homicide amounting to murder'
    ],
    hi: [
      'हत्या', 'कत्ल', 'खून', 'जान से मारना', 'इरादतन हत्या', 'ऑनर किलिंग',
      'सुपारी किलिंग', 'जहर देकर हत्या', 'जानलेवा हमला मृत्यु', 'प्राणघातक हमला'
    ],
    roman_hi: [
      'hatya', 'katal', 'qatl', 'khoon', 'jaan se marna', 'kisi ko mar dena',
      'honour killing', 'supari hatya', 'zeher dekar hatya', 'jaanleva hamla maut'
    ],
    mappings: [
      m('BNS_2023_101', 'definition', 'verified', 'Defines murder under BNS 2023.', 'BNS 2023 के तहत हत्या की परिभाषा।'),
      m('BNS_2023_103', 'punishment', 'verified', 'Punishment for murder (and mob lynching under 103(2)).', 'हत्या का दंड (धारा 103(2) में भीड़ द्वारा हत्या सहित)।'),
      m('IPC_1860_300', 'definition', 'verified', 'Historical IPC 1860 definition of murder (pre-1 Jul 2024).', 'पूर्ववर्ती IPC 1860 में हत्या की परिभाषा (1 जुलाई 2024 से पूर्व)।'),
      m('IPC_1860_302', 'punishment', 'verified', 'Historical IPC 1860 punishment for murder (pre-1 Jul 2024).', 'पूर्ववर्ती IPC 1860 में हत्या का दंड (1 जुलाई 2024 से पूर्व)।'),
    ],
  },
  {
    id: 'inc_mob_lynching',
    category_code: 'LIFE',
    category_en: 'Murder & Offences Against Life',
    category_hi: 'हत्या एवं जीवन के विरुद्ध अपराध',
    title_en: 'Mob Lynching / Group Murder',
    title_hi: 'भीड़ द्वारा हत्या (मॉब लिंचिंग)',
    en: [
      'mob lynching', 'mob killing', 'lynching', 'group murder', 'killing by mob',
      'communal mob killing', 'vigilante killing'
    ],
    hi: [
      'मॉब लिंचिंग', 'भीड़ द्वारा हत्या', 'समूह द्वारा हत्या', 'भीड़ ने पीटकर मारा',
      'पांच या अधिक व्यक्तियों द्वारा हत्या'
    ],
    roman_hi: [
      'mob lynching', 'bhid dwara hatya', 'bhid ne peetkar mara', 'samuhik hatya',
      'panch logon dwara hatya'
    ],
    mappings: [
      m('BNS_2023_103_2', 'aggravated', 'verified', 'New standalone BNS provision for murder by a group of five or more persons.', 'पांच या अधिक व्यक्तियों के समूह द्वारा हत्या हेतु BNS में नया प्रावधान।'),
      m('BNS_2023_103', 'punishment', 'verified', 'Parent BNS Section 103 covering murder.', 'हत्या से संबंधित मुख्य BNS धारा 103।'),
    ],
  },
  {
    id: 'inc_attempt_murder',
    category_code: 'LIFE',
    category_en: 'Murder & Offences Against Life',
    category_hi: 'हत्या एवं जीवन के विरुद्ध अपराध',
    title_en: 'Attempt to Murder',
    title_hi: 'हत्या का प्रयास',
    en: [
      'attempted murder', 'attempt to murder', 'attempt to kill', 'tried to kill',
      'murder attempt', 'firing to kill', 'stabbing to kill', 'fatal attack survived'
    ],
    hi: [
      'हत्या का प्रयास', 'जान से मारने की कोशिश', 'कत्ल की कोशिश', 'हत्या करने का प्रयत्न',
      'गोली चलाकर मारने की कोशिश', 'चाकू मारकर हत्या का प्रयास'
    ],
    roman_hi: [
      'hatya ka prayas', 'hatya ki koshish', 'jaan se marne ki koshish',
      'katal ki koshish', 'marne ki koshish', 'attempt to murder'
    ],
    mappings: [
      m('BNS_2023_109', 'attempt_abetment', 'verified', 'Attempt to murder under BNS 2023.', 'BNS 2023 के तहत हत्या का प्रयास।'),
      m('IPC_1860_307', 'attempt_abetment', 'verified', 'Historical IPC 1860 attempt to murder (pre-1 Jul 2024).', 'पूर्ववर्ती IPC 1860 में हत्या का प्रयास (1 जुलाई 2024 से पूर्व)।'),
    ],
  },
  {
    id: 'inc_culpable_homicide',
    category_code: 'LIFE',
    category_en: 'Murder & Offences Against Life',
    category_hi: 'हत्या एवं जीवन के विरुद्ध अपराध',
    title_en: 'Culpable Homicide Not Amounting to Murder',
    title_hi: 'गैर-इरादतन हत्या (आपराधिक मानव वध)',
    en: [
      'culpable homicide', 'manslaughter', 'unintentional killing', 'non murder homicide',
      'suspicious death', 'death in fight without intent to murder'
    ],
    hi: [
      'गैर इरादतन हत्या', 'आपराधिक मानव वध', 'संदिग्ध मृत्यु', 'बिना हत्या के आशय के मृत्यु',
      'झगड़े में मृत्यु'
    ],
    roman_hi: [
      'gair iradatan hatya', 'apradhik manav vadh', 'sandigdh maut', 'jhagde mein maut'
    ],
    mappings: [
      m('BNS_2023_100', 'definition', 'verified', 'Defines culpable homicide under BNS 2023.', 'BNS 2023 में आपराधिक मानव वध की परिभाषा।'),
      m('BNS_2023_105', 'punishment', 'verified', 'Punishment for culpable homicide not amounting to murder.', 'हत्या की कोटि में न आने वाले आपराधिक मानव वध का दंड।'),
      m('IPC_1860_299', 'definition', 'verified', 'Historical IPC 1860 definition of culpable homicide.', 'पूर्ववर्ती IPC 1860 में आपराधिक मानव वध की परिभाषा।'),
      m('IPC_1860_304', 'punishment', 'verified', 'Historical IPC 1860 punishment for culpable homicide not amounting to murder.', 'पूर्ववर्ती IPC 1860 में गैर-इरादतन हत्या का दंड।'),
    ],
  },
  {
    id: 'inc_death_negligence',
    category_code: 'LIFE',
    category_en: 'Murder & Offences Against Life',
    category_hi: 'हत्या एवं जीवन के विरुद्ध अपराध',
    title_en: 'Causing Death by Negligence',
    title_hi: 'लापरवाही से मृत्यु कारित करना',
    en: [
      'death by negligence', 'accidental killing', 'fatal road accident', 'negligent death',
      'medical negligence death', 'hit and run death', 'rash driving death'
    ],
    hi: [
      'लापरवाही से मौत', 'सड़क दुर्घटना में मृत्यु', 'उपेक्षा से मृत्यु', 'हिट एंड रन मौत',
      'चिकित्सा लापरवाही से मृत्यु', 'तेज वाहन से मृत्यु'
    ],
    roman_hi: [
      'laparwahi se maut', 'accident mein maut', 'sadak hadse mein maut',
      'hit and run maut', 'medical laparwahi maut'
    ],
    special_law_limitation_en: 'Road traffic violations may also attract the Motor Vehicles Act, 1988 (outside this dataset). Note: BNS Section 106(2) remains deferred/unnotified.',
    special_law_limitation_hi: 'सड़क यातायात मामलों में मोटर वाहन अधिनियम, 1988 भी लागू हो सकता है (इस डेटासेट से बाहर)। नोट: BNS धारा 106(2) अभी स्थगित/अधिसूचित नहीं है।',
    mappings: [
      m('BNS_2023_106', 'punishment', 'verified', 'Causing death by negligence (Note: 106(2) remains deferred).', 'उपेक्षा द्वारा मृत्यु कारित करना (नोट: धारा 106(2) अभी स्थगित है)।'),
      m('IPC_1860_304A', 'punishment', 'verified', 'Historical IPC 1860 causing death by negligence.', 'पूर्ववर्ती IPC 1860 में लापरवाही से मृत्यु कारित करना।'),
    ],
  },
  {
    id: 'inc_abetment_suicide',
    category_code: 'LIFE',
    category_en: 'Murder & Offences Against Life',
    category_hi: 'हत्या एवं जीवन के विरुद्ध अपराध',
    title_en: 'Abetment of Suicide',
    title_hi: 'आत्महत्या के लिए उकसाना',
    en: [
      'abetment of suicide', 'suicide abetment', 'forced to commit suicide',
      'instigating suicide', 'harassment leading to suicide', 'child suicide abetment'
    ],
    hi: [
      'आत्महत्या के लिए उकसाना', 'आत्महत्या का दुष्प्रेरण', 'खुदकुशी के लिए मजबूर करना',
      'प्रताड़ना से आत्महत्या'
    ],
    roman_hi: [
      'aatmahatya ke liye uksana', 'khudkushi ke liye majboor karna',
      'suicide ke liye uksana', 'pratarna se aatmahatya'
    ],
    mappings: [
      m('BNS_2023_108', 'punishment', 'verified', 'Abetment of suicide under BNS 2023.', 'BNS 2023 में आत्महत्या का दुष्प्रेरण।'),
      m('BNS_2023_107', 'aggravated', 'verified', 'Abetment of suicide of child or person of unsound mind.', 'बालक या विकृतचित्त व्यक्ति की आत्महत्या का दुष्प्रेरण।'),
      m('IPC_1860_306', 'punishment', 'verified', 'Historical IPC 1860 abetment of suicide.', 'पूर्ववर्ती IPC 1860 में आत्महत्या का दुष्प्रेरण।'),
    ],
  },
  {
    id: 'inc_dowry_death',
    category_code: 'LIFE',
    category_en: 'Murder & Offences Against Life',
    category_hi: 'हत्या एवं जीवन के विरुद्ध अपराध',
    title_en: 'Dowry Death',
    title_hi: 'दहेज मृत्यु',
    en: [
      'dowry death', 'bride burning', 'wife killed for dowry', 'dowry murder',
      'suspicious death of bride within 7 years'
    ],
    hi: [
      'दहेज हत्या', 'दहेज मृत्यु', 'दहेज के लिए बहू की हत्या', 'विवाहिता की संदिग्ध मृत्यु'
    ],
    roman_hi: [
      'dahej hatya', 'dahej mrityu', 'dahej ke liye maut', 'dulhan ki hatya'
    ],
    special_law_limitation_en: 'Dowry demands may also attract the Dowry Prohibition Act, 1961 (outside this dataset).',
    special_law_limitation_hi: 'दहेज मांग के मामलों में दहेज प्रतिषेध अधिनियम, 1961 भी लागू हो सकता है (इस डेटासेट से बाहर)।',
    mappings: [
      m('BNS_2023_80', 'punishment', 'verified', 'Dowry death within 7 years of marriage under BNS 2023.', 'BNS 2023 में विवाह के 7 वर्ष के भीतर दहेज मृत्यु।'),
      m('IPC_1860_304B', 'punishment', 'verified', 'Historical IPC 1860 dowry death.', 'पूर्ववर्ती IPC 1860 में दहेज मृत्यु।'),
    ],
  },
  {
    id: 'inc_infanticide',
    category_code: 'LIFE',
    category_en: 'Murder & Offences Against Life',
    category_hi: 'हत्या एवं जीवन के विरुद्ध अपराध',
    title_en: 'Infanticide & Abandonment of Infant',
    title_hi: 'शिशु हत्या एवं नवजात परित्याग',
    en: [
      'infanticide', 'killing newborn', 'abandonment of infant', 'child abandonment',
      'discarding newborn baby', 'exposure and abandonment of child'
    ],
    hi: [
      'शिशु हत्या', 'नवजात की हत्या', 'नवजात शिशु को छोड़ना', 'बच्चे का परित्याग',
      'कन्या भ्रूण या शिशु त्याग'
    ],
    roman_hi: [
      'shishu hatya', 'navjat ko chhodna', 'bacche ko fek dena', 'shishu tyag'
    ],
    mappings: [
      m('BNS_2023_93', 'punishment', 'verified', 'Exposure and abandonment of child under 12 years.', '12 वर्ष से कम आयु के शिशु को आरक्षित स्थान पर छोड़ना।'),
      m('IPC_1860_317', 'punishment', 'verified', 'Historical IPC 1860 exposure and abandonment of child.', 'पूर्ववर्ती IPC 1860 में शिशु का परित्याग।'),
    ],
  },

  // === CATEGORY 2: Assault, Hurt and Physical Violence ===
  {
    id: 'inc_simple_hurt',
    category_code: 'VIOLENCE',
    category_en: 'Assault, Hurt & Physical Violence',
    category_hi: 'हमला, चोट एवं शारीरिक हिंसा',
    title_en: 'Assault, Beating & Voluntarily Causing Hurt',
    title_hi: 'मारपीट, हमला एवं स्वेच्छया चोट पहुँचाना',
    en: [
      'assault', 'physical assault', 'physical attack', 'beating', 'slapping',
      'punching', 'kicking', 'hurt', 'bodily injury', 'voluntary hurt',
      'criminal force', 'group assault', 'road rage', 'fighting injury'
    ],
    hi: [
      'मारपीट', 'शारीरिक हमला', 'हमला', 'थप्पड़ मारना', 'घूंसा मारना', 'लात मारना',
      'चोट पहुँचाना', 'साधारण चोट', 'आपराधिक बल', 'सड़क पर मारपीट'
    ],
    roman_hi: [
      'maarpeet', 'marpit', 'marpeet', 'hamla', 'thappad marna', 'ghunsa marna',
      'chot pahunchana', 'pitai', 'haathapai', 'sadak par jhagda'
    ],
    mappings: [
      m('BNS_2023_115', 'punishment', 'verified', 'Voluntarily causing hurt under BNS 2023.', 'BNS 2023 में स्वेच्छया उपहति (चोट) कारित करना।'),
      m('BNS_2023_131', 'punishment', 'verified', 'Assault or criminal force otherwise than on grave provocation.', 'गंभीर प्रकोपन के बिना हमला या आपराधिक बल का प्रयोग।'),
      m('IPC_1860_323', 'punishment', 'verified', 'Historical IPC 1860 punishment for voluntarily causing hurt.', 'पूर्ववर्ती IPC 1860 में स्वेच्छया चोट का दंड।'),
      m('IPC_1860_352', 'punishment', 'verified', 'Historical IPC 1860 assault or criminal force.', 'पूर्ववर्ती IPC 1860 में हमला या आपराधिक बल।'),
    ],
  },
  {
    id: 'inc_grievous_hurt',
    category_code: 'VIOLENCE',
    category_en: 'Assault, Hurt & Physical Violence',
    category_hi: 'हमला, चोट एवं शारीरिक हिंसा',
    title_en: 'Grievous Hurt & Weapon Attack',
    title_hi: 'गंभीर चोट एवं हथियार से हमला',
    en: [
      'grievous hurt', 'serious injury', 'weapon attack', 'knife attack',
      'dangerous weapon injury', 'fracture injury', 'stabbing', 'sword attack',
      'iron rod attack', 'permanent disfigurement'
    ],
    hi: [
      'गंभीर चोट', 'गंभीर उपहति', 'हथियार से हमला', 'चाकू से हमला', 'धारदार हथियार से हमला',
      'हड्डी तोड़ना', 'लोहे की रॉड से हमला', 'खतरनाक हथियार से चोट'
    ],
    roman_hi: [
      'gambhir chot', 'hathiyar se hamla', 'chaku se hamla', 'chaku marna',
      'haddi todna', 'khatarnak hathiyar hamla', 'serious chot'
    ],
    mappings: [
      m('BNS_2023_116', 'definition', 'verified', 'Defines grievous hurt under BNS 2023.', 'BNS 2023 में गंभीर उपहति की परिभाषा।'),
      m('BNS_2023_117', 'punishment', 'verified', 'Voluntarily causing grievous hurt.', 'स्वेच्छया गंभीर उपहति कारित करना।'),
      m('BNS_2023_118', 'aggravated', 'verified', 'Voluntarily causing hurt or grievous hurt by dangerous weapons or means.', 'खतरनाक हथियारों या साधनों से चोट या गंभीर चोट कारित करना।'),
      m('IPC_1860_325', 'punishment', 'verified', 'Historical IPC 1860 voluntarily causing grievous hurt.', 'पूर्ववर्ती IPC 1860 में गंभीर चोट का दंड।'),
      m('IPC_1860_324', 'aggravated', 'verified', 'Historical IPC 1860 hurt by dangerous weapons.', 'पूर्ववर्ती IPC 1860 में खतरनाक हथियार से चोट।'),
      m('IPC_1860_326', 'aggravated', 'verified', 'Historical IPC 1860 grievous hurt by dangerous weapons.', 'पूर्ववर्ती IPC 1860 में खतरनाक हथियार से गंभीर चोट।'),
    ],
  },
  {
    id: 'inc_acid_attack',
    category_code: 'VIOLENCE',
    category_en: 'Assault, Hurt & Physical Violence',
    category_hi: 'हमला, चोट एवं शारीरिक हिंसा',
    title_en: 'Acid Attack & Attempted Acid Attack',
    title_hi: 'एसिड अटैक (तेज़ाब हमला) एवं प्रयास',
    en: [
      'acid attack', 'attempted acid attack', 'throwing acid', 'acid burn',
      'chemical attack on face'
    ],
    hi: [
      'एसिड अटैक', 'तेज़ाब हमला', 'तेज़ाब फेंकना', 'तेज़ाब फेंकने का प्रयास',
      'एसिड से जलाना'
    ],
    roman_hi: [
      'acid attack', 'tezab hamla', 'tezab fekna', 'acid fekne ki koshish'
    ],
    mappings: [
      m('BNS_2023_124', 'punishment', 'verified', 'Voluntarily causing grievous hurt by use of acid and attempt to throw acid.', 'अम्ल (तेज़ाब) के प्रयोग से गंभीर उपहति और फेंकने का प्रयास।'),
      m('IPC_1860_326A', 'punishment', 'verified', 'Historical IPC 1860 grievous hurt by use of acid.', 'पूर्ववर्ती IPC 1860 में अम्ल द्वारा गंभीर चोट।'),
      m('IPC_1860_326B', 'attempt_abetment', 'verified', 'Historical IPC 1860 throwing or attempting to throw acid.', 'पूर्ववर्ती IPC 1860 में अम्ल फेंकना या प्रयास।'),
    ],
  },

  // === CATEGORY 3: Sexual Offences ===
  {
    id: 'inc_rape',
    category_code: 'SEXUAL',
    category_en: 'Sexual Offences',
    category_hi: 'यौन अपराध',
    title_en: 'Rape & Aggravated Sexual Assault',
    title_hi: 'बलात्कार एवं गंभीर यौन हमला',
    en: [
      'rape', 'sexual assault', 'forced sexual activity', 'sexual coercion',
      'non consensual intercourse', 'custodial rape', 'rape on false promise of marriage'
    ],
    hi: [
      'बलात्कार', 'दुष्कर्म', 'जबरन यौन संबंध', 'यौन हमला', 'शादी का झांसा देकर दुष्कर्म',
      'हिरासत में बलात्कार'
    ],
    roman_hi: [
      'balatkar', 'dushkarm', 'jabardasti yaun sambandh', 'rape', 'shadi ka jhansa balatkar'
    ],
    special_law_limitation_en: 'If the victim is under 18 years of age, the Protection of Children from Sexual Offences (POCSO) Act, 2012 also applies (outside this dataset).',
    special_law_limitation_hi: 'यदि पीड़ित की आयु 18 वर्ष से कम है, तो पॉक्सो (POCSO) अधिनियम, 2012 भी लागू होता है (इस डेटासेट से बाहर)।',
    mappings: [
      m('BNS_2023_63', 'definition', 'verified', 'Defines rape under BNS 2023.', 'BNS 2023 के तहत बलात्कार की परिभाषा।'),
      m('BNS_2023_64', 'punishment', 'verified', 'Punishment for rape under BNS 2023.', 'BNS 2023 के तहत बलात्कार का दंड।'),
      m('BNS_2023_69', 'related', 'verified', 'Sexual intercourse by employing deceitful means (false promise of marriage, etc.).', 'छलपूर्ण साधनों (जैसे विवाह का झूठा वादा) द्वारा यौन संबंध।'),
      m('IPC_1860_375', 'definition', 'verified', 'Historical IPC 1860 definition of rape.', 'पूर्ववर्ती IPC 1860 में बलात्कार की परिभाषा।'),
      m('IPC_1860_376', 'punishment', 'verified', 'Historical IPC 1860 punishment for rape.', 'पूर्ववर्ती IPC 1860 में बलात्कार का दंड।'),
    ],
  },
  {
    id: 'inc_gang_rape',
    category_code: 'SEXUAL',
    category_en: 'Sexual Offences',
    category_hi: 'यौन अपराध',
    title_en: 'Gang Rape',
    title_hi: 'सामूहिक बलात्कार (गैंगरेप)',
    en: [
      'gang rape', 'group rape', 'gang sexual assault', 'rape by multiple persons'
    ],
    hi: [
      'सामूहिक बलात्कार', 'गैंगरेप', 'सामूहिक दुष्कर्म', 'एक से अधिक लोगों द्वारा बलात्कार'
    ],
    roman_hi: [
      'gang rape', 'samuhik balatkar', 'gangrape', 'samuhik dushkarm'
    ],
    special_law_limitation_en: 'If the victim is a minor (under 18), POCSO Act, 2012 applies alongside BNS/IPC (POCSO is outside this dataset).',
    special_law_limitation_hi: 'यदि पीड़ित अवयस्क (18 वर्ष से कम) है, तो पॉक्सो अधिनियम, 2012 भी लागू होता है (इस डेटासेट से बाहर)।',
    mappings: [
      m('BNS_2023_70', 'aggravated', 'verified', 'Gang rape under BNS 2023 (including under 18 years in 70(2)).', 'BNS 2023 में सामूहिक बलात्कार (धारा 70(2) में 18 वर्ष से कम आयु सहित)।'),
      m('IPC_1860_376D', 'aggravated', 'verified', 'Historical IPC 1860 gang rape.', 'पूर्ववर्ती IPC 1860 में सामूहिक बलात्कार।'),
    ],
  },
  {
    id: 'inc_child_sexual_abuse',
    category_code: 'SEXUAL',
    category_en: 'Sexual Offences',
    category_hi: 'यौन अपराध',
    title_en: 'Child Sexual Abuse & Rape of Minor',
    title_hi: 'बाल यौन शोषण एवं नाबालिग से दुष्कर्म',
    en: [
      'child sexual abuse', 'child rape', 'minor rape', 'sexual abuse of child',
      'pocso offence', 'sexual exploitation of minor'
    ],
    hi: [
      'बाल यौन शोषण', 'नाबालिग से बलात्कार', 'बच्चे का यौन उत्पीड़न', 'नाबालिग से दुष्कर्म'
    ],
    roman_hi: [
      'baal yaun shoshan', 'nabalig se balatkar', 'bacche ka yaun shoshan', 'minor rape'
    ],
    special_law_limitation_en: 'Child sexual offences are primarily governed by the Protection of Children from Sexual Offences (POCSO) Act, 2012, which is outside this IPC/BNS dataset.',
    special_law_limitation_hi: 'बाल यौन अपराध मुख्यतः पॉक्सो (POCSO) अधिनियम, 2012 द्वारा शासित होते हैं, जो इस IPC/BNS डेटासेट से बाहर है।',
    mappings: [
      m('BNS_2023_65', 'aggravated', 'verified', 'Punishment for rape in certain cases (under 16 / under 12 years).', 'कुछ मामलों (16/12 वर्ष से कम आयु) में बलात्कार का विशेष दंड।'),
      m('IPC_1860_376AB', 'aggravated', 'verified', 'Historical IPC 1860 rape on woman under 12 years.', 'पूर्ववर्ती IPC 1860 में 12 वर्ष से कम आयु की बालिका से बलात्कार।'),
    ],
  },
  {
    id: 'inc_sexual_harassment',
    category_code: 'SEXUAL',
    category_en: 'Sexual Offences',
    category_hi: 'यौन अपराध',
    title_en: 'Sexual Harassment, Molestation & Outraging Modesty',
    title_hi: 'यौन उत्पीड़न, छेड़छाड़ एवं लज्जा भंग',
    en: [
      'sexual harassment', 'sexual misconduct', 'unwanted touching', 'inappropriate touching',
      'molestation', 'eve teasing', 'outraging modesty', 'insulting modesty',
      'female harassment', 'sexual threats', 'sexual intimidation', 'workplace sexual harassment'
    ],
    hi: [
      'यौन उत्पीड़न', 'छेड़छाड़', 'अश्लील हरकत', 'गलत तरीके से छूना', 'लज्जा भंग करना',
      'महिला से बदसलूकी', 'कार्यस्थल पर यौन उत्पीड़न', 'ईव टीजिंग'
    ],
    roman_hi: [
      'chedchad', 'chhedchhad', 'yaun utpidan', 'galat tarike se chhuna',
      'lajja bhang', 'mahila se badsalooki', 'eve teasing', 'molestation'
    ],
    special_law_limitation_en: 'Workplace harassment may also invoke the POSH Act, 2013 (outside this dataset).',
    special_law_limitation_hi: 'कार्यस्थल पर उत्पीड़न में POSH अधिनियम, 2013 भी लागू हो सकता है (इस डेटासेट से बाहर)।',
    mappings: [
      m('BNS_2023_74', 'punishment', 'verified', 'Assault or use of criminal force to woman with intent to outrage her modesty.', 'स्त्री की लज्जा भंग करने के आशय से हमला या आपराधिक बल।'),
      m('BNS_2023_75', 'punishment', 'verified', 'Sexual harassment and punishment for sexual harassment.', 'यौन उत्पीड़न और उसका दंड।'),
      m('BNS_2023_79', 'punishment', 'verified', 'Word, gesture or act intended to insult the modesty of a woman.', 'स्त्री की लज्जा का अनादर करने के लिए शब्द, अंगविक्षेप या कार्य।'),
      m('IPC_1860_354', 'punishment', 'verified', 'Historical IPC 1860 assault/criminal force to outrage modesty.', 'पूर्ववर्ती IPC 1860 में स्त्री की लज्जा भंग करना।'),
      m('IPC_1860_354A', 'punishment', 'verified', 'Historical IPC 1860 sexual harassment.', 'पूर्ववर्ती IPC 1860 में यौन उत्पीड़न।'),
      m('IPC_1860_509', 'punishment', 'verified', 'Historical IPC 1860 word, gesture or act to insult modesty.', 'पूर्ववर्ती IPC 1860 में स्त्री की लज्जा का अनादर।'),
    ],
  },
  {
    id: 'inc_stalking_voyeurism',
    category_code: 'SEXUAL',
    category_en: 'Sexual Offences',
    category_hi: 'यौन अपराध',
    title_en: 'Stalking & Voyeurism',
    title_hi: 'पीछा करना (स्टॉकिंग) एवं ताक-झांक (वॉयूरिज़्म)',
    en: [
      'stalking', 'voyeurism', 'following woman', 'cyber stalking',
      'secretly filming woman', 'peeping', 'online sexual harassment', 'recording private act'
    ],
    hi: [
      'पीछा करना', 'ताक झांक', 'चोरी छिपे वीडियो बनाना', 'महिला का पीछा करना',
      'ऑनलाइन पीछा करना', 'अश्लील वीडियो रिकॉर्ड करना'
    ],
    roman_hi: [
      'picha karna', 'peecha karna', 'stalking', 'chori chhipe video banana',
      'taak jhaank', 'online picha karna'
    ],
    special_law_limitation_en: 'Electronic transmission of intimate images may also attract Section 66E / 67 of the Information Technology Act, 2000 (outside this dataset).',
    special_law_limitation_hi: 'निजी तस्वीरों/वीडियो के इलेक्ट्रॉनिक प्रसारण पर सूचना प्रौद्योगिकी अधिनियम, 2000 की धारा 66E/67 भी लागू हो सकती है (इस डेटासेट से बाहर)।',
    mappings: [
      m('BNS_2023_77', 'punishment', 'verified', 'Voyeurism under BNS 2023.', 'BNS 2023 में दृश्यरतिकता (ताक-झांक / निजी चित्र लेना)।'),
      m('BNS_2023_78', 'punishment', 'verified', 'Stalking (physical and electronic) under BNS 2023.', 'BNS 2023 में पीछा करना (भौतिक और ऑनलाइन)।'),
      m('IPC_1860_354C', 'punishment', 'verified', 'Historical IPC 1860 voyeurism.', 'पूर्ववर्ती IPC 1860 में दृश्यरतिकता।'),
      m('IPC_1860_354D', 'punishment', 'verified', 'Historical IPC 1860 stalking.', 'पूर्ववर्ती IPC 1860 में पीछा करना।'),
    ],
  },

  // === CATEGORY 4: Theft and Property Offences ===
  {
    id: 'inc_theft',
    category_code: 'PROPERTY',
    category_en: 'Theft & Property Offences',
    category_hi: 'चोरी एवं संपत्ति संबंधी अपराध',
    title_en: 'Theft (Mobile, Bike, Car, Cash, Shop)',
    title_hi: 'चोरी (मोबाइल, बाइक, गाड़ी, नकदी, दुकान)',
    en: [
      'theft', 'stealing', 'mobile theft', 'phone theft', 'bike theft', 'car theft',
      'vehicle theft', 'bicycle theft', 'jewellery theft', 'cash theft', 'shop theft',
      'shoplifting', 'pickpocketing', 'pocket theft', 'bag theft', 'purse theft',
      'house theft', 'office theft', 'employee theft', 'stolen phone', 'stolen bike'
    ],
    hi: [
      'चोरी', 'मोबाइल चोरी', 'फोन चोरी', 'बाइक चोरी', 'गाड़ी चोरी', 'वाहन चोरी',
      'साइकिल चोरी', 'जेवर चोरी', 'नकदी चोरी', 'दुकान में चोरी', 'जेब काटना',
      'पर्स चोरी', 'बैग चोरी', 'घर में चोरी', 'दफ्तर में चोरी', 'नौकर द्वारा चोरी'
    ],
    roman_hi: [
      'chori', 'mobile chori', 'phone chori', 'bike chori', 'gadi chori', 'car chori',
      'cycle chori', 'jewellery chori', 'paise chori', 'dukaan chori', 'jeb katna',
      'purse chori', 'bag chori', 'ghar mein chori', 'naukar chori'
    ],
    mappings: [
      m('BNS_2023_303', 'definition', 'verified', 'Defines theft and prescribes punishment (including petty first-time theft).', 'चोरी की परिभाषा और दंड (प्रथम बार छोटी चोरी सहित)।'),
      m('BNS_2023_305', 'aggravated', 'verified', 'Theft in a dwelling house, means of transportation, or place of worship.', 'निवास-गृह, परिवहन साधन या पूजा स्थल में चोरी।'),
      m('BNS_2023_306', 'aggravated', 'verified', 'Theft by clerk or servant of property in possession of master.', 'लिपिक या सेवक द्वारा स्वामी की संपत्ति की चोरी।'),
      m('IPC_1860_378', 'definition', 'verified', 'Historical IPC 1860 definition of theft.', 'पूर्ववर्ती IPC 1860 में चोरी की परिभाषा।'),
      m('IPC_1860_379', 'punishment', 'verified', 'Historical IPC 1860 punishment for theft.', 'पूर्ववर्ती IPC 1860 में चोरी का दंड।'),
      m('IPC_1860_380', 'aggravated', 'verified', 'Historical IPC 1860 theft in dwelling house.', 'पूर्ववर्ती IPC 1860 में निवास-गृह में चोरी।'),
    ],
  },
  {
    id: 'inc_snatching',
    category_code: 'PROPERTY',
    category_en: 'Theft & Property Offences',
    category_hi: 'चोरी एवं संपत्ति संबंधी अपराध',
    title_en: 'Snatching (Chain, Mobile, Bag)',
    title_hi: 'झपटमारी / छीनना (चेन, मोबाइल, बैग)',
    en: [
      'snatching', 'chain snatching', 'bag snatching', 'mobile snatching',
      'phone snatching', 'purse snatching', 'forcible snatching'
    ],
    hi: [
      'झपटमारी', 'चेन छीनना', 'मोबाइल छीनना', 'बैग छीनना', 'पर्स छीनना', 'छिनैती'
    ],
    roman_hi: [
      'jhapatmari', 'chain snatching', 'chain chhinna', 'mobile chhinna',
      'bag chhinna', 'chhinaiti', 'snatching'
    ],
    mappings: [
      m('BNS_2023_304', 'punishment', 'verified', 'New standalone BNS offence of snatching (sudden, quick or forcible seizure).', 'BNS 2023 में झपटमारी (अचानक या बलपूर्वक छीनना) का नया पृथक अपराध।'),
      m('IPC_1860_379', 'related', 'verified', 'Under IPC 1860, snatching without robbery elements was generally charged as theft (379) or assault-theft (356).', 'IPC 1860 में छिनैती को सामान्यतः धारा 379 या 356 के अंतर्गत लिया जाता था।'),
    ],
  },
  {
    id: 'inc_robbery_dacoity',
    category_code: 'PROPERTY',
    category_en: 'Theft & Property Offences',
    category_hi: 'चोरी एवं संपत्ति संबंधी अपराध',
    title_en: 'Robbery & Dacoity',
    title_hi: 'लूट एवं डकैती',
    en: [
      'robbery', 'armed robbery', 'dacoity', 'attempted robbery', 'highway robbery',
      'bank robbery', 'looting', 'gang robbery', 'robbery with weapon'
    ],
    hi: [
      'लूट', 'सशस्त्र लूट', 'डकैती', 'लूट का प्रयास', 'राहजनी', 'बैंक डकैती', 'हथियारबंद लूट'
    ],
    roman_hi: [
      'loot', 'dacoity', 'dakaiti', 'lootpaat', 'hathiyarband loot', 'loot ka prayas', 'rahjani'
    ],
    mappings: [
      m('BNS_2023_309', 'punishment', 'verified', 'Defines and punishes robbery and attempt to commit robbery.', 'लूट और लूट के प्रयास की परिभाषा व दंड।'),
      m('BNS_2023_310', 'aggravated', 'verified', 'Dacoity (robbery by five or more persons).', 'डकैती (पांच या अधिक व्यक्तियों द्वारा लूट)।'),
      m('IPC_1860_392', 'punishment', 'verified', 'Historical IPC 1860 punishment for robbery.', 'पूर्ववर्ती IPC 1860 में लूट का दंड।'),
      m('IPC_1860_395', 'aggravated', 'verified', 'Historical IPC 1860 punishment for dacoity.', 'पूर्ववर्ती IPC 1860 में डकैती का दंड।'),
    ],
  },
  {
    id: 'inc_stolen_property',
    category_code: 'PROPERTY',
    category_en: 'Theft & Property Offences',
    category_hi: 'चोरी एवं संपत्ति संबंधी अपराध',
    title_en: 'Receiving or Possessing Stolen Property',
    title_hi: 'चोरी की संपत्ति रखना या खरीदना',
    en: [
      'receiving stolen property', 'possession of stolen property', 'buying stolen goods',
      'stolen property', 'dishonestly receiving stolen property'
    ],
    hi: [
      'चोरी का माल रखना', 'चोरी की संपत्ति प्राप्त करना', 'चोरी का सामान खरीदना',
      'चोरी की संपत्ति'
    ],
    roman_hi: [
      'chori ka maal rakhna', 'chori ka saman kharidna', 'chori ki sampatti'
    ],
    mappings: [
      m('BNS_2023_317', 'punishment', 'verified', 'Dishonestly receiving stolen property under BNS 2023.', 'BNS 2023 में चोरी की संपत्ति बेईमानी से प्राप्त करना।'),
      m('IPC_1860_411', 'punishment', 'verified', 'Historical IPC 1860 dishonestly receiving stolen property.', 'पूर्ववर्ती IPC 1860 में चोरी की संपत्ति प्राप्त करना।'),
    ],
  },
  {
    id: 'inc_breach_of_trust',
    category_code: 'PROPERTY',
    category_en: 'Theft & Property Offences',
    category_hi: 'चोरी एवं संपत्ति संबंधी अपराध',
    title_en: 'Criminal Breach of Trust & Misappropriation',
    title_hi: 'आपराधिक विश्वासघात एवं संपत्ति का दुरुपयोग',
    en: [
      'criminal breach of trust', 'misappropriation', 'misappropriation of funds',
      'embezzlement', 'dishonest misappropriation', 'employee embezzlement'
    ],
    hi: [
      'आपराधिक विश्वासघात', 'अमानत में खयानत', 'धन का गबन', 'संपत्ति का बेईमानी से दुर्विनियोग',
      'गबन'
    ],
    roman_hi: [
      'amanat mein khayanat', 'gaban', 'apradhik vishwasghat', 'paise ka gaban',
      'misappropriation'
    ],
    mappings: [
      m('BNS_2023_314', 'punishment', 'verified', 'Dishonest misappropriation of property.', 'संपत्ति का बेईमानी से दुर्विनियोग।'),
      m('BNS_2023_316', 'punishment', 'verified', 'Criminal breach of trust under BNS 2023.', 'BNS 2023 में आपराधिक न्यासभंग (विश्वासघात)।'),
      m('IPC_1860_403', 'punishment', 'verified', 'Historical IPC 1860 dishonest misappropriation.', 'पूर्ववर्ती IPC 1860 में बेईमानी से दुर्विनियोग।'),
      m('IPC_1860_406', 'punishment', 'verified', 'Historical IPC 1860 criminal breach of trust.', 'पूर्ववर्ती IPC 1860 में आपराधिक न्यासभंग।'),
    ],
  },

  // === CATEGORY 5: Cheating and Financial Fraud ===
  {
    id: 'inc_cheating_fraud',
    category_code: 'FRAUD',
    category_en: 'Cheating & Financial Fraud',
    category_hi: 'छल एवं वित्तीय धोखाधड़ी',
    title_en: 'Cheating, Financial Fraud & Dishonest Inducement',
    title_hi: 'छल, वित्तीय धोखाधड़ी एवं ठगी',
    en: [
      'cheating', 'fraud', 'financial fraud', 'money fraud', 'investment fraud',
      'loan fraud', 'banking fraud', 'insurance fraud', 'property fraud', 'land fraud',
      'job fraud', 'recruitment fraud', 'admission fraud', 'education fraud',
      'business fraud', 'partnership fraud', 'advance payment fraud', 'fake investment',
      'fake scheme', 'ponzi scheme', 'criminal deception', 'dishonest inducement',
      'payment fraud', 'fake seller', 'fake buyer', 'financial cheating'
    ],
    hi: [
      'धोखाधड़ी', 'छल', 'ठगी', 'वित्तीय धोखाधड़ी', 'पैसे की ठगी', 'निवेश धोखाधड़ी',
      'लोन धोखाधड़ी', 'बैंक धोखाधड़ी', 'जमीन धोखाधड़ी', 'प्रॉपर्टी फ्रॉड',
      'नौकरी के नाम पर ठगी', 'एडमिशन फ्रॉड', 'व्यापार धोखाधड़ी', 'फर्जी स्कीम',
      'एडवांस पेमेंट फ्रॉड'
    ],
    roman_hi: [
      'dhokhadhadi', 'dhokadhadi', 'dhokha', 'thagi', 'paise ki thagi', 'fraud',
      'bank fraud', 'loan fraud', 'jamin fraud', 'property fraud', 'naukri ke naam par thagi',
      'investment fraud', 'ponzi scheme', 'nakli seller'
    ],
    mappings: [
      m('BNS_2023_318', 'punishment', 'verified', 'Cheating and dishonestly inducing delivery of property (includes 318(4) aggravated).', 'छल और संपत्ति परिदत्त करने के लिए बेईमानी से उत्प्रेरित करना।'),
      m('IPC_1860_415', 'definition', 'verified', 'Historical IPC 1860 definition of cheating.', 'पूर्ववर्ती IPC 1860 में छल की परिभाषा।'),
      m('IPC_1860_420', 'punishment', 'verified', 'Historical IPC 1860 cheating and dishonestly inducing delivery of property.', 'पूर्ववर्ती IPC 1860 में छल और बेईमानी से संपत्ति परिदत्त कराना।'),
    ],
  },
  {
    id: 'inc_impersonation',
    category_code: 'FRAUD',
    category_en: 'Cheating & Financial Fraud',
    category_hi: 'छल एवं वित्तीय धोखाधड़ी',
    title_en: 'Cheating by Personation & Identity Fraud',
    title_hi: 'प्रतिरूपण द्वारा छल एवं पहचान धोखाधड़ी',
    en: [
      'impersonation', 'identity fraud', 'cheating by personation', 'posing as someone else',
      'fake identity fraud'
    ],
    hi: [
      'प्रतिरूपण द्वारा छल', 'पहचान की चोरी', 'नकली पहचान बनाकर ठगी', 'दूसरा व्यक्ति बनकर धोखा'
    ],
    roman_hi: [
      'nakli pehchan', 'dusra vyakti bankar thagi', 'impersonation fraud', 'identity fraud'
    ],
    mappings: [
      m('BNS_2023_319', 'punishment', 'verified', 'Cheating by personation under BNS 2023.', 'BNS 2023 में प्रतिरूपण द्वारा छल।'),
      m('IPC_1860_416', 'definition', 'verified', 'Historical IPC 1860 cheating by personation.', 'पूर्ववर्ती IPC 1860 में प्रतिरूपण द्वारा छल।'),
      m('IPC_1860_419', 'punishment', 'verified', 'Historical IPC 1860 punishment for cheating by personation.', 'पूर्ववर्ती IPC 1860 में प्रतिरूपण द्वारा छल का दंड।'),
    ],
  },

  // === CATEGORY 6: Cybercrime-Related Incidents ===
  {
    id: 'inc_cyber_fraud',
    category_code: 'CYBER',
    category_en: 'Cybercrime-Related Incidents',
    category_hi: 'साइबर अपराध से जुड़ी घटनाएँ',
    title_en: 'Online Fraud, UPI/OTP Scam & Digital Arrest Scam',
    title_hi: 'ऑनलाइन ठगी, UPI/OTP फ्रॉड एवं डिजिटल अरेस्ट स्कैम',
    en: [
      'cybercrime', 'cyber fraud', 'online fraud', 'upi fraud', 'otp fraud',
      'qr code fraud', 'online scam', 'phishing', 'online shopping fraud',
      'digital arrest scam', 'online investment scam', 'payment link scam',
      'fake website', 'cyber scam'
    ],
    hi: [
      'साइबर अपराध', 'साइबर धोखाधड़ी', 'ऑनलाइन ठगी', 'यूपीआई फ्रॉड', 'ओटीपी फ्रॉड',
      'क्यूआर कोड फ्रॉड', 'फिशिंग', 'ऑनलाइन शॉपिंग फ्रॉड', 'डिजिटल अरेस्ट स्कैम',
      'फर्जी वेबसाइट', 'पेमेंट लिंक ठगी'
    ],
    roman_hi: [
      'online thagi', 'online fraud', 'cyber fraud', 'upi fraud', 'otp fraud',
      'qr code scam', 'digital arrest scam', 'online shopping fraud', 'payment link scam'
    ],
    special_law_limitation_en: 'Cybercrimes primarily attract the Information Technology Act, 2000 (e.g., Sec. 66C, 66D), which is outside this IPC/BNS dataset. Only IPC/BNS cheating/personation/extortion provisions are shown.',
    special_law_limitation_hi: 'साइबर अपराधों पर मुख्यतः सूचना प्रौद्योगिकी अधिनियम, 2000 (जैसे धारा 66C, 66D) लागू होता है, जो इस IPC/BNS डेटासेट से बाहर है। यहाँ केवल प्रासंगिक IPC/BNS प्रावधान दिखाए गए हैं।',
    mappings: [
      m('BNS_2023_318', 'punishment', 'verified', 'Cheating and dishonestly inducing delivery of property (online financial deception).', 'ऑनलाइन वित्तीय छल एवं संपत्ति उत्प्रेरण।'),
      m('BNS_2023_319', 'related', 'verified', 'Cheating by personation (e.g. posing as bank/police officer in digital arrest scams).', 'प्रतिरूपण द्वारा छल (जैसे बैंक या पुलिस अधिकारी बनकर ठगी)।'),
      m('IPC_1860_420', 'punishment', 'verified', 'Historical IPC 1860 cheating (pre-1 Jul 2024).', 'पूर्ववर्ती IPC 1860 में छल (1 जुलाई 2024 से पूर्व)।'),
    ],
  },
  {
    id: 'inc_cyber_hacking_blackmail',
    category_code: 'CYBER',
    category_en: 'Cybercrime-Related Incidents',
    category_hi: 'साइबर अपराध से जुड़ी घटनाएँ',
    title_en: 'Account Hacking, Sextortion & Online Blackmail',
    title_hi: 'अकाउंट हैकिंग, सेक्सटॉर्शन एवं ऑनलाइन ब्लैकमेल',
    en: [
      'identity theft', 'account hacking', 'email hacking', 'social media hacking',
      'fake profile', 'online impersonation', 'online blackmail', 'cyber harassment',
      'digital extortion', 'online threats', 'sextortion', 'sexual blackmail'
    ],
    hi: [
      'अकाउंट हैकिंग', 'ईमेल हैकिंग', 'सोशल मीडिया हैकिंग', 'फर्जी प्रोफाइल',
      'ऑनलाइन ब्लैकमेल', 'साइबर उत्पीड़न', 'डिजिटल जबरन वसूली', 'ऑनलाइन धमकी',
      'सेक्सटॉर्शन'
    ],
    roman_hi: [
      'account hack', 'social media hack', 'fake profile', 'online blackmail',
      'online dhamki', 'sextortion', 'cyber harassment'
    ],
    special_law_limitation_en: 'Unauthorized computer access/hacking and intimate-image offences are primarily governed by Sections 43, 66, 66C, 66E, 67 of the Information Technology Act, 2000 (outside this dataset).',
    special_law_limitation_hi: 'अनधिकृत कंप्यूटर एक्सेस/हैकिंग और निजी तस्वीरों से जुड़े अपराध मुख्यतः आईटी अधिनियम, 2000 की धारा 43, 66, 66C, 66E, 67 के अधीन हैं (इस डेटासेट से बाहर)।',
    mappings: [
      m('BNS_2023_308', 'punishment', 'verified', 'Extortion (including putting a person in fear of injury to reputation/privacy).', 'जबरन वसूली / ब्लैकमेल (प्रतिष्ठा या निजता की हानि के भय से)।'),
      m('BNS_2023_351', 'related', 'verified', 'Criminal intimidation (including anonymous or electronic threats).', 'आपराधिक अभित्रास (गुमनाम या ऑनलाइन धमकी सहित)।'),
      m('BNS_2023_78', 'related', 'verified', 'Stalking (monitoring electronic communication of a woman).', 'पीछा करना (इलेक्ट्रॉनिक संचार की निगरानी सहित)।'),
      m('IPC_1860_384', 'punishment', 'verified', 'Historical IPC 1860 extortion.', 'पूर्ववर्ती IPC 1860 में जबरन वसूली।'),
    ],
  },

  // === CATEGORY 7: Kidnapping and Wrongful Confinement ===
  {
    id: 'inc_kidnapping',
    category_code: 'KIDNAPPING',
    category_en: 'Kidnapping & Wrongful Confinement',
    category_hi: 'अपहरण एवं सदोष परिरोध',
    title_en: 'Kidnapping, Abduction & Hostage Taking',
    title_hi: 'अपहरण, व्यपहरण एवं बंधक बनाना',
    en: [
      'kidnapping', 'child kidnapping', 'abduction', 'child abduction',
      'hostage taking', 'kidnapping for ransom', 'ransom demand', 'forced marriage'
    ],
    hi: [
      'अपहरण', 'व्यपहरण', 'बच्चे का अपहरण', 'नाबालिग का अपहरण', 'बंधक बनाना',
      'फिरौती के लिए अपहरण', 'फिरौती की मांग', 'जबरन विवाह के लिए अपहरण'
    ],
    roman_hi: [
      'apharan', 'kidnap', 'bacche ka apharan', 'firauti ke liye apharan',
      'bandhak banana', 'firauti mangna', 'jabran shadi apharan'
    ],
    mappings: [
      m('BNS_2023_137', 'definition', 'verified', 'Kidnapping from India or from lawful guardianship.', 'भारत से या विधिपूर्ण संरक्षकता से व्यपहरण।'),
      m('BNS_2023_138', 'definition', 'verified', 'Defines abduction under BNS 2023.', 'BNS 2023 में अपहरण की परिभाषा।'),
      m('BNS_2023_140', 'aggravated', 'verified', 'Kidnapping or abducting in order to murder or for ransom.', 'हत्या या फिरौती के लिए व्यपहरण या अपहरण।'),
      m('IPC_1860_363', 'punishment', 'verified', 'Historical IPC 1860 punishment for kidnapping.', 'पूर्ववर्ती IPC 1860 में व्यपहरण का दंड।'),
      m('IPC_1860_364A', 'aggravated', 'verified', 'Historical IPC 1860 kidnapping for ransom.', 'पूर्ववर्ती IPC 1860 में फिरौती के लिए अपहरण।'),
    ],
  },
  {
    id: 'inc_confinement',
    category_code: 'KIDNAPPING',
    category_en: 'Kidnapping & Wrongful Confinement',
    category_hi: 'अपहरण एवं सदोष परिरोध',
    title_en: 'Wrongful Confinement & Wrongful Restraint',
    title_hi: 'सदोष परिरोध एवं सदोष अवरोध',
    en: [
      'wrongful confinement', 'wrongful restraint', 'forced detention', 'illegal detention',
      'unlawful confinement', 'secret confinement', 'illegal custody', 'blocking path'
    ],
    hi: [
      'अवैध हिरासत', 'सदोष परिरोध', 'सदोष अवरोध', 'बंधक बनाकर रखना',
      'गुप्त रूप से कैद करना', 'रास्ता रोकना'
    ],
    roman_hi: [
      'avaidh hirasat', 'kaid karke rakhna', 'rasta rokna', 'bandhak rakhna',
      'galat tarike se rokna'
    ],
    mappings: [
      m('BNS_2023_126', 'punishment', 'verified', 'Wrongful restraint under BNS 2023.', 'BNS 2023 में सदोष अवरोध।'),
      m('BNS_2023_127', 'punishment', 'verified', 'Wrongful confinement (including secret confinement).', 'सदोष परिरोध (गुप्त परिरोध सहित)।'),
      m('IPC_1860_341', 'punishment', 'verified', 'Historical IPC 1860 wrongful restraint.', 'पूर्ववर्ती IPC 1860 में सदोष अवरोध।'),
      m('IPC_1860_342', 'punishment', 'verified', 'Historical IPC 1860 wrongful confinement.', 'पूर्ववर्ती IPC 1860 में सदोष परिरोध।'),
    ],
  },
  {
    id: 'inc_trafficking',
    category_code: 'KIDNAPPING',
    category_en: 'Kidnapping & Wrongful Confinement',
    category_hi: 'अपहरण एवं सदोष परिरोध',
    title_en: 'Human Trafficking & Forced Labour',
    title_hi: 'मानव तस्करी एवं बलात् श्रम',
    en: [
      'human trafficking', 'child trafficking', 'trafficking', 'forced labour',
      'bonded labour', 'child begging', 'exploitation of trafficked person'
    ],
    hi: [
      'मानव तस्करी', 'बाल तस्करी', 'तस्करी', 'बलात् श्रम', 'बंधुआ मजदूरी',
      'बच्चों से भीख मंगवाना'
    ],
    roman_hi: [
      'manav taskari', 'baal taskari', 'bandhua majdoori', 'jabardasti majdoori',
      'bacchon se bheekh mangwana'
    ],
    special_law_limitation_en: 'Bonded labour and child labour may also attract the Bonded Labour System (Abolition) Act, 1976 and Child Labour Act (outside this dataset).',
    special_law_limitation_hi: 'बंधुआ मजदूरी और बाल श्रम पर संबंधित विशेष अधिनियम भी लागू हो सकते हैं (इस डेटासेट से बाहर)।',
    mappings: [
      m('BNS_2023_143', 'punishment', 'verified', 'Trafficking of person (including child trafficking).', 'व्यक्ति (एवं बालक) का दुर्व्यापार।'),
      m('BNS_2023_146', 'punishment', 'verified', 'Unlawful compulsory labour.', 'विधिविरुद्ध अनिवार्य श्रम।'),
      m('BNS_2023_139', 'aggravated', 'verified', 'Kidnapping or maiming a child for purposes of begging.', 'भीख मांगने के लिए बालक का व्यपहरण या विकलांग करना।'),
      m('IPC_1860_370', 'punishment', 'verified', 'Historical IPC 1860 trafficking of person.', 'पूर्ववर्ती IPC 1860 में मानव दुर्व्यापार।'),
      m('IPC_1860_374', 'punishment', 'verified', 'Historical IPC 1860 unlawful compulsory labour.', 'पूर्ववर्ती IPC 1860 में बलात् श्रम।'),
    ],
  },

  // === CATEGORY 8: Offences Against Women and Children ===
  {
    id: 'inc_domestic_cruelty',
    category_code: 'WOMEN_CHILDREN',
    category_en: 'Offences Against Women & Children',
    category_hi: 'महिलाओं एवं बच्चों के विरुद्ध अपराध',
    title_en: 'Domestic Violence, Cruelty by Husband & Dowry Harassment',
    title_hi: 'घरेलू हिंसा, पति द्वारा क्रूरता एवं दहेज उत्पीड़न',
    en: [
      'domestic violence', 'domestic abuse', 'cruelty by husband', 'marital cruelty',
      'dowry harassment', 'dowry demand', 'harassment by in-laws', 'wife beating'
    ],
    hi: [
      'घरेलू हिंसा', 'पति द्वारा क्रूरता', 'ससुराल वालों द्वारा प्रताड़ना',
      'दहेज उत्पीड़न', 'दहेज की मांग', 'विवाहिता के साथ क्रूरता'
    ],
    roman_hi: [
      'gharelu hinsa', 'dahej utpidan', 'dahej ki mang', 'sasural walon ki pratarna',
      'pati dwara maarpeet', 'domestic violence'
    ],
    special_law_limitation_en: 'Civil protection orders and monetary relief are governed by the Protection of Women from Domestic Violence Act, 2005 and Dowry Prohibition Act, 1961 (outside this dataset).',
    special_law_limitation_hi: 'दीवानी संरक्षण आदेश व आर्थिक सहायता घरेलू हिंसा से महिलाओं का संरक्षण अधिनियम, 2005 तथा दहेज प्रतिषेध अधिनियम, 1961 के अंतर्गत आते हैं (इस डेटासेट से बाहर)।',
    mappings: [
      m('BNS_2023_85', 'punishment', 'verified', 'Husband or relative of husband subjecting woman to cruelty.', 'पति या पति के नातेदार द्वारा स्त्री के प्रति क्रूरता।'),
      m('BNS_2023_86', 'definition', 'verified', 'Defines "cruelty" for purposes of Section 85 BNS.', 'धारा 85 BNS के प्रयोजन हेतु "क्रूरता" की परिभाषा।'),
      m('IPC_1860_498A', 'punishment', 'verified', 'Historical IPC 1860 cruelty by husband or relatives.', 'पूर्ववर्ती IPC 1860 में पति या नातेदारों द्वारा क्रूरता।'),
    ],
  },
  {
    id: 'inc_miscarriage_child_offence',
    category_code: 'WOMEN_CHILDREN',
    category_en: 'Offences Against Women & Children',
    category_hi: 'महिलाओं एवं बच्चों के विरुद्ध अपराध',
    title_en: 'Forced Miscarriage & Concealment of Birth',
    title_hi: 'जबरन गर्भपात एवं जन्म छिपाना',
    en: [
      'forced miscarriage', 'causing miscarriage', 'miscarriage without consent',
      'pregnancy-related offences', 'concealment of birth', 'child abuse',
      'child cruelty', 'child neglect', 'child exploitation', 'child marriage'
    ],
    hi: [
      'जबरन गर्भपात', 'सहमति के बिना गर्भपात', 'जन्म छिपाना', 'गर्भावस्था संबंधी अपराध',
      'बाल उत्पीड़न', 'बाल विवाह'
    ],
    roman_hi: [
      'jabran garbhpat', 'garbhpat karana', 'janm chhipana', 'baal utpidan', 'baal vivah'
    ],
    special_law_limitation_en: 'Child marriage and child cruelty also attract the Prohibition of Child Marriage Act, 2006 and Juvenile Justice Act, 2015 (outside this dataset).',
    special_law_limitation_hi: 'बाल विवाह एवं बाल क्रूरता पर बाल विवाह प्रतिषेध अधिनियम, 2006 एवं किशोर न्याय अधिनियम, 2015 भी लागू होते हैं (इस डेटासेट से बाहर)।',
    mappings: [
      m('BNS_2023_88', 'punishment', 'verified', 'Causing miscarriage.', 'गर्भपात कारित करना।'),
      m('BNS_2023_89', 'aggravated', 'verified', 'Causing miscarriage without woman’s consent.', 'स्त्री की सहमति के बिना गर्भपात कारित करना।'),
      m('BNS_2023_94', 'punishment', 'verified', 'Concealment of birth by secret disposal of dead body.', 'मृत शरीर के गुप्त व्ययन द्वारा जन्म छिपाना।'),
      m('IPC_1860_313', 'aggravated', 'verified', 'Historical IPC 1860 miscarriage without consent.', 'पूर्ववर्ती IPC 1860 में सहमति के बिना गर्भपात।'),
    ],
  },

  // === CATEGORY 9: Threats, Intimidation and Harassment ===
  {
    id: 'inc_threats',
    category_code: 'THREATS',
    category_en: 'Threats, Intimidation & Harassment',
    category_hi: 'धमकी, अभित्रास एवं उत्पीड़न',
    title_en: 'Criminal Intimidation & Death Threat',
    title_hi: 'आपराधिक धमकी एवं जान से मारने की धमकी',
    en: [
      'threat', 'criminal intimidation', 'death threat', 'threatening calls',
      'threatening messages', 'physical threats', 'anonymous threat',
      'criminal intimidation by anonymous communication'
    ],
    hi: [
      'धमकी', 'जान से मारने की धमकी', 'आपराधिक अभित्रास', 'धमकी भरा कॉल',
      'धमकी भरा संदेश', 'गुमनाम धमकी'
    ],
    roman_hi: [
      'dhamki', 'jaan se marne ki dhamki', 'dhamki dena', 'dhamki bhara call',
      'gumnam dhamki'
    ],
    mappings: [
      m('BNS_2023_351', 'punishment', 'verified', 'Criminal intimidation (351(2) standard; 351(3) death/grievous hurt threat; 351(4) anonymous).', 'आपराधिक अभित्रास (मृत्यु/गंभीर चोट व गुमनाम धमकी सहित)।'),
      m('IPC_1860_503', 'definition', 'verified', 'Historical IPC 1860 definition of criminal intimidation.', 'पूर्ववर्ती IPC 1860 में आपराधिक अभित्रास की परिभाषा।'),
      m('IPC_1860_506', 'punishment', 'verified', 'Historical IPC 1860 punishment for criminal intimidation.', 'पूर्ववर्ती IPC 1860 में आपराधिक अभित्रास का दंड।'),
      m('IPC_1860_507', 'aggravated', 'verified', 'Historical IPC 1860 criminal intimidation by anonymous communication.', 'पूर्ववर्ती IPC 1860 में गुमनाम संसूचना द्वारा धमकी।'),
    ],
  },
  {
    id: 'inc_extortion',
    category_code: 'THREATS',
    category_en: 'Threats, Intimidation & Harassment',
    category_hi: 'धमकी, अभित्रास एवं उत्पीड़न',
    title_en: 'Extortion & Blackmail',
    title_hi: 'जबरन वसूली (रंगदारी) एवं ब्लैकमेल',
    en: [
      'extortion', 'blackmail', 'money extortion', 'forced payment', 'ransom threat',
      'protection money', 'threatening to expose for money'
    ],
    hi: [
      'जबरन वसूली', 'रंगदारी', 'ब्लैकमेल', 'धमकाकर पैसे मांगना', 'हफ्ता वसूली'
    ],
    roman_hi: [
      'jabran vasooli', 'rangdari', 'blackmail', 'hafta vasooli', 'dhamkakar paise mangna'
    ],
    mappings: [
      m('BNS_2023_308', 'punishment', 'verified', 'Extortion under BNS 2023.', 'BNS 2023 में उद्दापन (जबरन वसूली)।'),
      m('IPC_1860_383', 'definition', 'verified', 'Historical IPC 1860 definition of extortion.', 'पूर्ववर्ती IPC 1860 में उद्दापन की परिभाषा।'),
      m('IPC_1860_384', 'punishment', 'verified', 'Historical IPC 1860 punishment for extortion.', 'पूर्ववर्ती IPC 1860 में उद्दापन का दंड।'),
    ],
  },
  {
    id: 'inc_defamation_insult',
    category_code: 'THREATS',
    category_en: 'Threats, Intimidation & Harassment',
    category_hi: 'धमकी, अभित्रास एवं उत्पीड़न',
    title_en: 'Defamation & Intentional Insult',
    title_hi: 'मानहानि एवं साशय अपमान',
    en: [
      'defamation', 'false accusation', 'intentional insult', 'abusive language',
      'provoking breach of peace', 'character assassination', 'harassment',
      'repeated harassment', 'workplace harassment'
    ],
    hi: [
      'मानहानि', 'झूठा आरोप', 'साशय अपमान', 'गाली गलौज', 'शांति भंग करने हेतु अपमान',
      'बदनामी'
    ],
    roman_hi: [
      'manhani', 'maanhani', 'jhutha aarop', 'apmaan', 'gaali galauj', 'badnami'
    ],
    mappings: [
      m('BNS_2023_356', 'punishment', 'verified', 'Defamation (definition, exceptions and punishment) under BNS 2023.', 'BNS 2023 में मानहानि (परिभाषा, अपवाद व दंड)।'),
      m('BNS_2023_352', 'punishment', 'verified', 'Intentional insult with intent to provoke breach of peace.', 'शांति भंग करने के आशय से साशय अपमान।'),
      m('IPC_1860_499', 'definition', 'verified', 'Historical IPC 1860 definition of defamation.', 'पूर्ववर्ती IPC 1860 में मानहानि की परिभाषा।'),
      m('IPC_1860_500', 'punishment', 'verified', 'Historical IPC 1860 punishment for defamation.', 'पूर्ववर्ती IPC 1860 में मानहानि का दंड।'),
      m('IPC_1860_504', 'punishment', 'verified', 'Historical IPC 1860 intentional insult to provoke breach of peace.', 'पूर्ववर्ती IPC 1860 में साशय अपमान।'),
    ],
  },

  // === CATEGORY 10: Forgery and Document Offences ===
  {
    id: 'inc_forgery',
    category_code: 'FORGERY',
    category_en: 'Forgery & Document Offences',
    category_hi: 'जालसाजी एवं दस्तावेज़ संबंधी अपराध',
    title_en: 'Forgery, Fake Documents & Forged Signatures',
    title_hi: 'जालसाजी, फर्जी दस्तावेज़ एवं नकली हस्ताक्षर',
    en: [
      'forgery', 'fake documents', 'forged signature', 'fake signature', 'fake certificate',
      'fake identity card', 'fake aadhaar', 'fake marksheet', 'fake degree',
      'fake agreement', 'fake property papers', 'forged will', 'document tampering',
      'record manipulation', 'false document', 'forged electronic record',
      'using forged documents'
    ],
    hi: [
      'जालसाजी', 'फर्जी दस्तावेज', 'नकली हस्ताक्षर', 'फर्जी प्रमाणपत्र', 'फर्जी आधार',
      'फर्जी मार्कशीट', 'फर्जी डिग्री', 'जमीन के फर्जी कागज', 'दस्तावेज में छेड़छाड़',
      'जाली वसीयत', 'फर्जी दस्तावेज का उपयोग'
    ],
    roman_hi: [
      'jalsaji', 'farzi document', 'nakli document', 'nakli hastakshar', 'fake signature',
      'nakli certificate', 'farzi marksheet', 'farzi kagaz', 'farzi registry'
    ],
    mappings: [
      m('BNS_2023_336', 'punishment', 'verified', 'Forgery (making false document/electronic record and punishment).', 'जालसाजी (मिथ्या दस्तावेज/इलेक्ट्रॉनिक अभिलेख रचना व दंड)।'),
      m('BNS_2023_338', 'aggravated', 'verified', 'Forgery of valuable security, will, etc.', 'मूल्यवान प्रतिभूति, वसीयत आदि की जालसाजी।'),
      m('BNS_2023_340', 'punishment', 'verified', 'Forged document or electronic record and using it as genuine.', 'जाली दस्तावेज या इलेक्ट्रॉनिक अभिलेख को असली के रूप में उपयोग करना।'),
      m('IPC_1860_463', 'definition', 'verified', 'Historical IPC 1860 definition of forgery.', 'पूर्ववर्ती IPC 1860 में जालसाजी की परिभाषा।'),
      m('IPC_1860_465', 'punishment', 'verified', 'Historical IPC 1860 punishment for forgery.', 'पूर्ववर्ती IPC 1860 में जालसाजी का दंड।'),
      m('IPC_1860_467', 'aggravated', 'verified', 'Historical IPC 1860 forgery of valuable security, will, etc.', 'पूर्ववर्ती IPC 1860 में मूल्यवान प्रतिभूति/वसीयत की जालसाजी।'),
      m('IPC_1860_471', 'punishment', 'verified', 'Historical IPC 1860 using forged document as genuine.', 'पूर्ववर्ती IPC 1860 में जाली दस्तावेज का उपयोग।'),
    ],
  },
  {
    id: 'inc_fake_currency',
    category_code: 'FORGERY',
    category_en: 'Forgery & Document Offences',
    category_hi: 'जालसाजी एवं दस्तावेज़ संबंधी अपराध',
    title_en: 'Fake Currency & Counterfeit Stamps',
    title_hi: 'नकली नोट एवं जाली स्टाम्प',
    en: [
      'fake currency', 'counterfeit currency', 'fake notes', 'counterfeit stamp',
      'using fake notes', 'possessing counterfeit notes'
    ],
    hi: [
      'नकली नोट', 'जाली मुद्रा', 'नकली करेंसी', 'नकली स्टाम्प', 'नकली नोट चलाना'
    ],
    roman_hi: [
      'nakli note', 'jali note', 'fake currency', 'nakli stamp', 'nakli note chalana'
    ],
    mappings: [
      m('BNS_2023_178', 'punishment', 'verified', 'Counterfeiting coin, government stamps, currency-notes or bank-notes.', 'सिक्के, सरकारी स्टाम्प, करेंसी नोट या बैंक नोट का कूटकरण।'),
      m('BNS_2023_179', 'punishment', 'verified', 'Using as genuine forged or counterfeit coin, stamp or currency-note.', 'जाली नोट, सिक्के या स्टाम्प को असली के रूप में उपयोग करना।'),
      m('BNS_2023_180', 'punishment', 'verified', 'Possession of forged or counterfeit coin, stamp or currency-note.', 'जाली नोट या स्टाम्प अपने कब्जे में रखना।'),
      m('IPC_1860_489A', 'punishment', 'verified', 'Historical IPC 1860 counterfeiting currency-notes or bank-notes.', 'पूर्ववर्ती IPC 1860 में करेंसी नोट का कूटकरण।'),
      m('IPC_1860_489B', 'punishment', 'verified', 'Historical IPC 1860 using forged currency-notes.', 'पूर्ववर्ती IPC 1860 में जाली नोट चलाना।'),
      m('IPC_1860_489C', 'punishment', 'verified', 'Historical IPC 1860 possession of forged currency-notes.', 'पूर्ववर्ती IPC 1860 में जाली नोट रखना।'),
    ],
  },

  // === CATEGORY 11: Public Order and Unlawful Assembly ===
  {
    id: 'inc_rioting_assembly',
    category_code: 'PUBLIC_ORDER',
    category_en: 'Public Order & Unlawful Assembly',
    category_hi: 'लोक व्यवस्था एवं विधिविरुद्ध जमाव',
    title_en: 'Rioting, Unlawful Assembly & Affray',
    title_hi: 'दंगा, विधिविरुद्ध जमाव एवं सार्वजनिक झगड़ा',
    en: [
      'rioting', 'riot', 'unlawful assembly', 'violent assembly', 'mob violence',
      'public violence', 'affray', 'public fighting', 'disturbing public peace'
    ],
    hi: [
      'दंगा', 'बलवा', 'विधिविरुद्ध जमाव', 'भीड़ हिंसा', 'सार्वजनिक स्थान पर झगड़ा',
      'लोक शांति भंग करना'
    ],
    roman_hi: [
      'danga', 'balwa', 'bhid hinsa', 'sarvajanik jhagda', 'shanti bhang'
    ],
    mappings: [
      m('BNS_2023_189', 'definition', 'verified', 'Unlawful assembly (five or more persons with common unlawful object).', 'विधिविरुद्ध जमाव।'),
      m('BNS_2023_191', 'punishment', 'verified', 'Rioting (force/violence by unlawful assembly).', 'बलवा (दंगा) करना।'),
      m('BNS_2023_194', 'punishment', 'verified', 'Affray (fighting in a public place disturbing public peace).', 'दंगा (सार्वजनिक स्थान में लड़कर लोक शांति भंग करना)।'),
      m('IPC_1860_147', 'punishment', 'verified', 'Historical IPC 1860 punishment for rioting.', 'पूर्ववर्ती IPC 1860 में बलवे का दंड।'),
      m('IPC_1860_160', 'punishment', 'verified', 'Historical IPC 1860 punishment for affray.', 'पूर्ववर्ती IPC 1860 में दंगे (affray) का दंड।'),
    ],
  },
  {
    id: 'inc_public_servant_obstruction',
    category_code: 'PUBLIC_ORDER',
    category_en: 'Public Order & Unlawful Assembly',
    category_hi: 'लोक व्यवस्था एवं विधिविरुद्ध जमाव',
    title_en: 'Obstructing or Assaulting Public Servant',
    title_hi: 'लोक सेवक के कार्य में बाधा या हमला',
    en: [
      'obstructing public servant', 'assault on public servant', 'resistance to lawful arrest',
      'attack on police', 'obstruction of duty', 'public nuisance'
    ],
    hi: [
      'लोक सेवक के कार्य में बाधा', 'सरकारी कर्मचारी पर हमला', 'पुलिस पर हमला',
      'गिरफ्तारी का विरोध', 'लोक न्यूसेंस'
    ],
    roman_hi: [
      'sarkari kaam mein badha', 'police par hamla', 'lok sevak par hamla',
      'giraftari ka virodh'
    ],
    mappings: [
      m('BNS_2023_221', 'punishment', 'verified', 'Obstructing public servant in discharge of public functions.', 'लोक सेवक के लोक कृत्यों के निर्वहन में बाधा डालना।'),
      m('BNS_2023_132', 'punishment', 'verified', 'Assault or criminal force to deter public servant from discharge of duty.', 'लोक सेवक को कर्तव्य से रोकने हेतु हमला या आपराधिक बल।'),
      m('BNS_2023_263', 'punishment', 'verified', 'Resistance or obstruction by a person to his lawful apprehension.', 'विधिपूर्ण पकड़े जाने में प्रतिरोध या बाधा।'),
      m('IPC_1860_186', 'punishment', 'verified', 'Historical IPC 1860 obstructing public servant.', 'पूर्ववर्ती IPC 1860 में लोक सेवक के कार्य में बाधा।'),
      m('IPC_1860_353', 'punishment', 'verified', 'Historical IPC 1860 assault/criminal force to deter public servant.', 'पूर्ववर्ती IPC 1860 में लोक सेवक पर हमला।'),
    ],
  },
  {
    id: 'inc_hate_speech_enmity',
    category_code: 'PUBLIC_ORDER',
    category_en: 'Public Order & Unlawful Assembly',
    category_hi: 'लोक व्यवस्था एवं विधिविरुद्ध जमाव',
    title_en: 'Promoting Enmity, Hate Speech & Religious Insult',
    title_hi: 'वैमनस्य फैलाना, घृणास्पद भाषण एवं धार्मिक अपमान',
    en: [
      'promoting enmity', 'religious insult', 'hate speech', 'public mischief',
      'hurting religious feelings', 'communal hate speech'
    ],
    hi: [
      'वैमनस्य फैलाना', 'धार्मिक भावना आहत करना', 'धार्मिक अपमान', 'नफरत फैलाने वाला भाषण',
      'लोक रिष्टि'
    ],
    roman_hi: [
      'dharmik bhavna aahat karna', 'nafrat failana', 'vaimanasya failana', 'hate speech'
    ],
    mappings: [
      m('BNS_2023_196', 'punishment', 'verified', 'Promoting enmity between different groups on grounds of religion, race, etc.', 'धर्म, जाति आदि के आधार पर विभिन्न समूहों में शत्रुता फैलाना।'),
      m('BNS_2023_299', 'punishment', 'verified', 'Deliberate and malicious acts intended to outrage religious feelings.', 'धार्मिक भावनाओं को आहत करने के विमर्शित और विद्वेषपूर्ण कार्य।'),
      m('BNS_2023_353', 'punishment', 'verified', 'Statements conducing to public mischief.', 'लोक रिष्टि कारित करने वाले कथन।'),
      m('IPC_1860_153A', 'punishment', 'verified', 'Historical IPC 1860 promoting enmity.', 'पूर्ववर्ती IPC 1860 में शत्रुता फैलाना।'),
      m('IPC_1860_295A', 'punishment', 'verified', 'Historical IPC 1860 outraging religious feelings.', 'पूर्ववर्ती IPC 1860 में धार्मिक भावना आहत करना।'),
    ],
  },

  // === CATEGORY 12: Criminal Trespass and Property Damage ===
  {
    id: 'inc_trespass_burglary',
    category_code: 'TRESPASS_DAMAGE',
    category_en: 'Criminal Trespass & Property Damage',
    category_hi: 'आपराधिक अतिचार एवं संपत्ति नुकसान',
    title_en: 'Criminal Trespass, Housebreaking & Burglary',
    title_hi: 'आपराधिक अतिचार, गृह-भेदन एवं सेंधमारी',
    en: [
      'criminal trespass', 'house trespass', 'illegal entry', 'forced entry',
      'unlawful entry', 'housebreaking', 'burglary', 'night burglary', 'trespassing'
    ],
    hi: [
      'आपराधिक अतिचार', 'घर में अवैध प्रवेश', 'जबरन घुसना', 'गृह भेदन',
      'सेंधमारी', 'ताला तोड़कर घुसना'
    ],
    roman_hi: [
      'ghar mein ghusna', 'avaidh pravesh', 'sendhmari', 'tala todna',
      'jabardasti ghusna', 'trespass'
    ],
    mappings: [
      m('BNS_2023_329', 'punishment', 'verified', 'Criminal trespass and house-trespass.', 'आपराधिक अतिचार और गृह-अतिचार।'),
      m('BNS_2023_330', 'definition', 'verified', 'Lurking house-trespass and house-breaking.', 'प्रच्छन्न गृह-अतिचार और गृह-भेदन।'),
      m('BNS_2023_331', 'punishment', 'verified', 'Punishment for house-trespass or house-breaking.', 'गृह-अतिचार या गृह-भेदन का दंड।'),
      m('IPC_1860_447', 'punishment', 'verified', 'Historical IPC 1860 criminal trespass.', 'पूर्ववर्ती IPC 1860 में आपराधिक अतिचार।'),
      m('IPC_1860_448', 'punishment', 'verified', 'Historical IPC 1860 house-trespass.', 'पूर्ववर्ती IPC 1860 में गृह-अतिचार।'),
      m('IPC_1860_457', 'aggravated', 'verified', 'Historical IPC 1860 lurking house-trespass or house-breaking by night.', 'पूर्ववर्ती IPC 1860 में रात्रि गृह-भेदन।'),
    ],
  },
  {
    id: 'inc_mischief_arson',
    category_code: 'TRESPASS_DAMAGE',
    category_en: 'Criminal Trespass & Property Damage',
    category_hi: 'आपराधिक अतिचार एवं संपत्ति नुकसान',
    title_en: 'Property Damage, Vandalism, Mischief & Arson',
    title_hi: 'संपत्ति नुकसान, तोड़फोड़, रिष्टि एवं आगजनी',
    en: [
      'property damage', 'vehicle damage', 'vandalism', 'mischief', 'arson',
      'burning property', 'fire damage', 'crop damage', 'animal injury',
      'damage to public property', 'destruction of documents', 'boundary damage',
      'damage to building'
    ],
    hi: [
      'संपत्ति को नुकसान', 'तोड़फोड़', 'गाड़ी में तोड़फोड़', 'रिष्टि', 'आगजनी',
      'आग लगाना', 'फसल नष्ट करना', 'पशु को मारना या चोट', 'सार्वजनिक संपत्ति नुकसान',
      'दस्तावेज नष्ट करना'
    ],
    roman_hi: [
      'sampatti nuksan', 'todfod', 'gadi todna', 'aagjani', 'aag lagana',
      'fasal barbad karna', 'janwar ko marna', 'mischief'
    ],
    special_law_limitation_en: 'Damage to public property may also attract the Prevention of Damage to Public Property Act, 1984 (outside this dataset).',
    special_law_limitation_hi: 'सार्वजनिक संपत्ति को नुकसान पर सार्वजनिक संपत्ति नुकसान निवारण अधिनियम, 1984 भी लागू हो सकता है (इस डेटासेट से बाहर)।',
    mappings: [
      m('BNS_2023_324', 'punishment', 'verified', 'Mischief (intentional/knowing damage or destruction of property).', 'रिष्टि (संपत्ति को क्षति या नष्ट करना)।'),
      m('BNS_2023_325', 'aggravated', 'verified', 'Mischief by killing or maiming animal.', 'पशु को मारकर या विकलांग करके रिष्टि।'),
      m('BNS_2023_326', 'aggravated', 'verified', 'Mischief by fire or explosive substance (arson).', 'अग्नि या विस्फोटक पदार्थ द्वारा रिष्टि (आगजनी)।'),
      m('IPC_1860_427', 'punishment', 'verified', 'Historical IPC 1860 mischief causing damage.', 'पूर्ववर्ती IPC 1860 में रिष्टि।'),
      m('IPC_1860_435', 'aggravated', 'verified', 'Historical IPC 1860 mischief by fire or explosive.', 'पूर्ववर्ती IPC 1860 में अग्नि द्वारा रिष्टि।'),
      m('IPC_1860_436', 'aggravated', 'verified', 'Historical IPC 1860 mischief by fire with intent to destroy house.', 'पूर्ववर्ती IPC 1860 में घर जलाने हेतु आगजनी।'),
    ],
  },

  // === CATEGORY 13: Negligence and Accidents ===
  {
    id: 'inc_rash_driving_negligence',
    category_code: 'NEGLIGENCE',
    category_en: 'Negligence & Accidents',
    category_hi: 'लापरवाही एवं दुर्घटनाएँ',
    title_en: 'Rash Driving & Endangering Human Life by Negligence',
    title_hi: 'तेज व लापरवाही से वाहन चलाना एवं जीवन संकट में डालना',
    en: [
      'road accident', 'rash driving', 'negligent driving', 'dangerous driving',
      'medical negligence', 'construction negligence', 'workplace accident',
      'negligent conduct', 'fire negligence', 'machinery negligence', 'animal negligence',
      'accidental injury', 'endangering life', 'negligent handling of dangerous substances'
    ],
    hi: [
      'सड़क दुर्घटना', 'तेज व लापरवाही से वाहन चलाना', 'खतरनाक ड्राइविंग',
      'लापरवाही से चोट', 'चिकित्सा लापरवाही', 'निर्माण लापरवाही', 'आग संबंधी लापरवाही',
      'जीवन संकट में डालना'
    ],
    roman_hi: [
      'sadak durghatna', 'accident', 'tez gadi chalana', 'laparwahi se driving',
      'laparwahi se chot', 'dangerous driving'
    ],
    special_law_limitation_en: 'Criminal negligence requires rash/negligent conduct beyond ordinary civil error. Traffic offences also attract the Motor Vehicles Act, 1988 (outside this dataset).',
    special_law_limitation_hi: 'आपराधिक उपेक्षा के लिए साधारण दीवानी भूल से अधिक गंभीर लापरवाही आवश्यक है। यातायात अपराधों पर मोटर वाहन अधिनियम, 1988 भी लागू होता है (इस डेटासेट से बाहर)।',
    mappings: [
      m('BNS_2023_281', 'punishment', 'verified', 'Rash driving or riding on a public way.', 'लोक मार्ग पर उतावलेपन से वाहन चलाना।'),
      m('BNS_2023_125', 'punishment', 'verified', 'Act endangering life or personal safety of others (including hurt/grievous hurt).', 'दूसरों के जीवन या वैयक्तिक क्षेम को संकटापन्न करने वाला कार्य।'),
      m('BNS_2023_287', 'punishment', 'verified', 'Negligent conduct with respect to fire or combustible matter.', 'अग्नि या ज्वलनशील पदार्थ के संबंध में उपेक्षापूर्ण आचरण।'),
      m('BNS_2023_289', 'punishment', 'verified', 'Negligent conduct with respect to machinery.', 'मशीनरी के संबंध में उपेक्षापूर्ण आचरण।'),
      m('IPC_1860_279', 'punishment', 'verified', 'Historical IPC 1860 rash driving on a public way.', 'पूर्ववर्ती IPC 1860 में उतावलेपन से वाहन चलाना।'),
      m('IPC_1860_337', 'punishment', 'verified', 'Historical IPC 1860 causing hurt by act endangering life.', 'पूर्ववर्ती IPC 1860 में जीवन संकटापन्न कर चोट पहुँचाना।'),
      m('IPC_1860_338', 'aggravated', 'verified', 'Historical IPC 1860 causing grievous hurt by act endangering life.', 'पूर्ववर्ती IPC 1860 में गंभीर चोट पहुँचाना।'),
    ],
  },

  // === CATEGORY 14: Other Criminal Offences ===
  {
    id: 'inc_false_evidence',
    category_code: 'OTHER',
    category_en: 'Other Criminal Offences',
    category_hi: 'अन्य आपराधिक मामले',
    title_en: 'False Evidence, Perjury & Destruction of Evidence',
    title_hi: 'झूठी गवाही, मिथ्या साक्ष्य एवं सबूत मिटाना',
    en: [
      'false evidence', 'perjury', 'fabricating evidence', 'evidence destruction',
      'concealing evidence', 'destroying evidence', 'false information',
      'false complaint', 'false charge', 'obstruction of justice'
    ],
    hi: [
      'झूठी गवाही', 'मिथ्या साक्ष्य', 'झूठे सबूत गढ़ना', 'सबूत मिटाना', 'साक्ष्य नष्ट करना',
      'झूठी सूचना देना', 'झूठी शिकायत', 'झूठा मुकदमा'
    ],
    roman_hi: [
      'jhuthi gawahi', 'saboot mitana', 'jhutha saboot', 'jhuthi shikayat',
      'jhutha case', 'perjury'
    ],
    mappings: [
      m('BNS_2023_227', 'definition', 'verified', 'Giving false evidence.', 'मिथ्या साक्ष्य देना।'),
      m('BNS_2023_229', 'punishment', 'verified', 'Punishment for false evidence.', 'मिथ्या साक्ष्य के लिए दंड।'),
      m('BNS_2023_238', 'punishment', 'verified', 'Causing disappearance of evidence of offence, or giving false information.', 'अपराध के साक्ष्य का विलोपन या मिथ्या इत्तिला देना।'),
      m('BNS_2023_248', 'punishment', 'verified', 'False charge of offence made with intent to injure.', 'क्षति कारित करने के आशय से अपराध का मिथ्या आरोप।'),
      m('IPC_1860_193', 'punishment', 'verified', 'Historical IPC 1860 punishment for false evidence.', 'पूर्ववर्ती IPC 1860 में मिथ्या साक्ष्य का दंड।'),
      m('IPC_1860_201', 'punishment', 'verified', 'Historical IPC 1860 disappearance of evidence.', 'पूर्ववर्ती IPC 1860 में साक्ष्य मिटाना।'),
      m('IPC_1860_211', 'punishment', 'verified', 'Historical IPC 1860 false charge of offence.', 'पूर्ववर्ती IPC 1860 में अपराध का मिथ्या आरोप।'),
    ],
  },
  {
    id: 'inc_conspiracy_abetment',
    category_code: 'OTHER',
    category_en: 'Other Criminal Offences',
    category_hi: 'अन्य आपराधिक मामले',
    title_en: 'Criminal Conspiracy, Abetment & Harbouring Offender',
    title_hi: 'आपराधिक षड्यंत्र, दुष्प्रेरण एवं अपराधी को शरण देना',
    en: [
      'criminal conspiracy', 'conspiracy', 'abetment', 'abetment of offence',
      'attempt to commit offence', 'harbouring offender', 'assisting offender',
      'escape from custody', 'public servant impersonation', 'fake police'
    ],
    hi: [
      'आपराधिक षड्यंत्र', 'साजिश', 'दुष्प्रेरण', 'अपराध का प्रयास', 'अपराधी को शरण देना',
      'हिरासत से भागना', 'नकली पुलिस बनना', 'लोक सेवक का प्रतिरूपण'
    ],
    roman_hi: [
      'sajish', 'apradhik shadyantra', 'apradhi ko sharan dena', 'hirasat se bhagna',
      'nakli police', 'conspiracy', 'abetment'
    ],
    mappings: [
      m('BNS_2023_61', 'punishment', 'verified', 'Criminal conspiracy under BNS 2023.', 'BNS 2023 में आपराधिक षड्यंत्र।'),
      m('BNS_2023_45', 'definition', 'verified', 'Abetment of a thing under BNS 2023.', 'BNS 2023 में किसी बात का दुष्प्रेरण।'),
      m('BNS_2023_62', 'attempt_abetment', 'verified', 'Punishment for attempting to commit offences punishable with imprisonment.', 'कारावास से दंडनीय अपराध करने के प्रयत्न का दंड।'),
      m('BNS_2023_249', 'punishment', 'verified', 'Harbouring offender.', 'अपराधी को संश्रय (शरण) देना।'),
      m('BNS_2023_204', 'punishment', 'verified', 'Personating a public servant.', 'लोक सेवक का प्रतिरूपण करना।'),
      m('IPC_1860_120B', 'punishment', 'verified', 'Historical IPC 1860 criminal conspiracy.', 'पूर्ववर्ती IPC 1860 में आपराधिक षड्यंत्र।'),
      m('IPC_1860_511', 'attempt_abetment', 'verified', 'Historical IPC 1860 attempting to commit offences.', 'पूर्ववर्ती IPC 1860 में अपराध करने का प्रयत्न।'),
    ],
  },
  {
    id: 'inc_bigamy_obscenity',
    category_code: 'OTHER',
    category_en: 'Other Criminal Offences',
    category_hi: 'अन्य आपराधिक मामले',
    title_en: 'Bigamy & Obscene Acts / Material',
    title_hi: 'द्विविवाह एवं अश्लील कार्य / सामग्री',
    en: [
      'bigamy', 'second marriage without divorce', 'marrying again during lifetime of spouse',
      'obscene acts', 'obscene material', 'public obscenity', 'selling obscene content'
    ],
    hi: [
      'द्विविवाह', 'दूसरी शादी बिना तलाक', 'सार्वजनिक अश्लीलता', 'अश्लील सामग्री बेचना',
      'अश्लील हरकत सार्वजनिक'
    ],
    roman_hi: [
      'doosri shadi bina talaq', 'bigamy', 'ashleel harkat', 'ashleel samagri'
    ],
    mappings: [
      m('BNS_2023_82', 'punishment', 'verified', 'Marrying again during lifetime of husband or wife (bigamy).', 'पति या पत्नी के जीवनकाल में पुनः विवाह करना।'),
      m('BNS_2023_294', 'punishment', 'verified', 'Sale, etc., of obscene books, etc.', 'अश्लील पुस्तकों आदि का विक्रय आदि।'),
      m('BNS_2023_296', 'punishment', 'verified', 'Obscene acts and songs in public place.', 'सार्वजनिक स्थान में अश्लील कार्य और गाने।'),
      m('IPC_1860_494', 'punishment', 'verified', 'Historical IPC 1860 bigamy.', 'पूर्ववर्ती IPC 1860 में द्विविवाह।'),
      m('IPC_1860_294', 'punishment', 'verified', 'Historical IPC 1860 obscene acts and songs.', 'पूर्ववर्ती IPC 1860 में अश्लील कार्य और गाने।'),
    ],
  },
];

// Additional everyday Hindi & Roman Hindi expressions mapped strictly to existing verified incidents
const EXTRA_ALIASES = {
  inc_murder: {
    hi: ['कत्ल कर दिया', 'जान से मार डाला'],
    roman_hi: ['katal kar diya', 'jaan se maar dala', 'murder ho gaya'],
  },
  inc_attempt_murder: {
    hi: ['मारने की कोशिश की', 'जानलेवा हमला किया'],
    roman_hi: ['marne ki koshish ki', 'jaanleva hamla kiya', 'goli chala di'],
  },
  inc_death_negligence: {
    hi: ['एक्सीडेंट में मौत', 'गाड़ी से कुचलकर मौत'],
    roman_hi: ['gadi se kuchal kar maut', 'accident se death', 'negligent death'],
  },
  inc_abetment_suicide: {
    hi: ['खुदकुशी के लिए उकसाया', 'मरने पर मजबूर किया'],
    roman_hi: ['khudkushi ke liye uksaya', 'marne par majboor kiya'],
  },
  inc_dowry_death: {
    hi: ['दहेज के लिए जलाया', 'दहेज हत्या मामला'],
    roman_hi: ['dahej ke liye jalaya', 'dahej murder', 'bahu ki hatya'],
  },
  inc_simple_hurt: {
    hi: ['हाथ उठाया', 'डंडे से मारा', 'पिटाई की'],
    roman_hi: ['kisi ne mara', 'dande se mara', 'pitai ki', 'marpeet ki', 'thappad mara'],
  },
  inc_grievous_hurt: {
    hi: ['सिर फोड़ दिया', 'चाकू मार दिया', 'गंभीर रूप से घायल'],
    roman_hi: ['sir fod diya', 'chaku maar diya', 'gambhir chot mari', 'knife attack'],
  },
  inc_acid_attack: {
    hi: ['चेहरे पर तेज़ाब फेंका', 'तेज़ाब से हमला'],
    roman_hi: ['chehre par tezab feka', 'acid dal diya'],
  },
  inc_rape: {
    hi: ['रेप', 'इज्जत लूटी', 'जबरदस्ती की'],
    roman_hi: ['balatkar kiya', 'izzat looti', 'jabardasti ki', 'rape case'],
  },
  inc_gang_rape: {
    hi: ['गैंग रेप', 'कई लोगों ने दुष्कर्म किया'],
    roman_hi: ['gangrape case', 'kai logon ne balatkar kiya'],
  },
  inc_sexual_harassment: {
    hi: ['अश्लील इशारा', 'छेड़खानी', 'बदतमीजी की'],
    roman_hi: ['chedkhani', 'chhedkhani', 'ashleel ishara', 'badtameezi ki'],
  },
  inc_stalking_voyeurism: {
    hi: ['चोरी से फोटो खींचना', 'पीछा कर रहा है'],
    roman_hi: ['picha kar raha hai', 'chori se photo khinchna', 'video bana liya'],
  },
  inc_theft: {
    hi: ['चोरी हो गई', 'मोबाइल चोरी हो गया', 'बाइक चोरी हो गई', 'गाड़ी चोरी हो गई', 'पैसे चोरी हो गए', 'सामान चोरी'],
    roman_hi: ['chori ho gayi', 'mobile chori ho gaya', 'bike chori ho gayi', 'gadi chori ho gayi', 'paise chori ho gaye', 'saman chori', 'ghar chori'],
  },
  inc_snatching: {
    hi: ['चेन झपट ली', 'मोबाइल छीन लिया', 'पर्स झपट लिया'],
    roman_hi: ['chain jhapat li', 'mobile chhin liya', 'purse chhin liya', 'chain snatcher'],
  },
  inc_robbery_dacoity: {
    hi: ['लूटपाट', 'हथियार दिखाकर लूटा', 'डाका डाला'],
    roman_hi: ['loot liya', 'hathiyar dikhakar loota', 'daka dala', 'robbery ho gayi'],
  },
  inc_stolen_property: {
    hi: ['चोरी का मोबाइल खरीदा', 'चोरी का सामान बेचा'],
    roman_hi: ['chori ka mobile kharida', 'chori ka saman becha'],
  },
  inc_breach_of_trust: {
    hi: ['पैसे हड़प लिए', 'अमानत हड़प ली'],
    roman_hi: ['paise hadap liye', 'amanat hadap li', 'paisa kha gaya'],
  },
  inc_cheating_fraud: {
    hi: ['पैसे ठग लिए', 'धोखा दिया', 'फ्रॉड हो गया', 'नौकरी के नाम पर पैसे लिए'],
    roman_hi: ['paise thag liye', 'dhokha diya', 'fraud ho gaya', 'naukri ke naam par paise liye', 'cheating ki'],
  },
  inc_impersonation: {
    hi: ['फर्जी आदमी बनकर ठगा', 'दूसरा नाम बताकर धोखा'],
    roman_hi: ['nakli aadmi bankar thaga', 'naam badalkar dhokha'],
  },
  inc_cyber_fraud: {
    hi: ['ऑनलाइन पैसे कट गए', 'यूपीआई से ठगी', 'ओटीपी पूछकर पैसे निकाले', 'लिंक से फ्रॉड'],
    roman_hi: ['online paise kat gaye', 'upi se paise kat gaye', 'otp puchkar paise nikale', 'link se fraud', 'cyber crime'],
  },
  inc_cyber_hacking_blackmail: {
    hi: ['अकाउंट हैक हो गया', 'फोटो वायरल करने की धमकी', 'अश्लील वीडियो से ब्लैकमेल'],
    roman_hi: ['account hack ho gaya', 'photo viral karne ki dhamki', 'video se blackmail'],
  },
  inc_kidnapping: {
    hi: ['बच्चा गायब हो गया', 'किडनैप कर लिया', 'अगवा कर लिया'],
    roman_hi: ['kidnap kar liya', 'agwa kar liya', 'baccha gayab ho gaya', 'baccha chori'],
  },
  inc_confinement: {
    hi: ['कमरे में बंद कर दिया', 'जबरदस्ती रोक लिया'],
    roman_hi: ['kamre mein band kar diya', 'jabardasti rok liya'],
  },
  inc_domestic_cruelty: {
    hi: ['पत्नी से मारपीट', 'घर से निकाल दिया', 'दहेज के लिए परेशान करना'],
    roman_hi: ['patni se marpit', 'ghar se nikal diya', 'dahej ke liye pareshan karna', 'sasural wale pareshan'],
  },
  inc_threats: {
    hi: ['धमकी दे रहा है', 'जान से मारने की बात'],
    roman_hi: ['dhamki de raha hai', 'maar dene ki dhamki', 'death threat'],
  },
  inc_extortion: {
    hi: ['पैसे के लिए धमकाना', 'रंगदारी मांगना'],
    roman_hi: ['paise ke liye dhamkana', 'rangdari mangna', 'extortion call'],
  },
  inc_defamation_insult: {
    hi: ['झूठा बदनाम करना', 'गाली देना'],
    roman_hi: ['jhutha badnaam karna', 'gaali dena', 'beizzati karna'],
  },
  inc_forgery: {
    hi: ['जाली कागज बनाए', 'नकली साइन किए'],
    roman_hi: ['jali kagaz banaye', 'nakli sign kiye', 'farzi paper'],
  },
  inc_fake_currency: {
    hi: ['नकली नोट दिया', 'जाली नोट पकड़े गए'],
    roman_hi: ['nakli note diya', 'jali note pakde gaye'],
  },
  inc_rioting_assembly: {
    hi: ['दंगा भड़काना', 'भीड़ ने तोड़फोड़ की'],
    roman_hi: ['danga bhadkana', 'bhid ne todfod ki'],
  },
  inc_public_servant_obstruction: {
    hi: ['पुलिस से हाथापाई', 'सरकारी काम रोका'],
    roman_hi: ['police se hathapai', 'sarkari kaam roka'],
  },
  inc_trespass_burglary: {
    hi: ['घर का ताला तोड़ा', 'मकान पर कब्जा'],
    roman_hi: ['ghar ka tala toda', 'makan par kabza', 'ghar mein ghus aaya'],
  },
  inc_mischief_arson: {
    hi: ['आग लगा दी', 'गाड़ी तोड़ दी'],
    roman_hi: ['aag laga di', 'gadi tod di', 'nuksan pahunchaya'],
  },
  inc_rash_driving_negligence: {
    hi: ['गाड़ी ठोक दी', 'एक्सीडेंट कर दिया'],
    roman_hi: ['gadi thok di', 'accident kar diya', 'rash driving'],
  },
  inc_false_evidence: {
    hi: ['झूठा केस दर्ज कराया', 'सबूत मिटा दिया'],
    roman_hi: ['jhutha case kar diya', 'saboot mita diya', 'jhuthi gawahi di'],
  },
  inc_conspiracy_abetment: {
    hi: ['साजिश रची', 'नकली पुलिस बनकर आया'],
    roman_hi: ['sajish rachi', 'nakli police bankar aaya'],
  },
};

for (const inc of INCIDENTS) {
  const extra = EXTRA_ALIASES[inc.id];
  if (extra) {
    if (extra.hi) inc.hi.push(...extra.hi);
    if (extra.roman_hi) inc.roman_hi.push(...extra.roman_hi);
  }
}

// Build normalized keyword index & deduplicate
const keywords = [];
const seenGlobal = new Set();
let kwId = 1;
const stats = {
  categories: new Set(),
  incidents: INCIDENTS.length,
  en: 0,
  hi: 0,
  roman_hi: 0,
  totalUniqueNormalized: 0,
  mappingsTotal: 0,
  verifiedMappings: 0,
  unverifiedMappings: 0,
  ipcRefs: new Set(),
  bnsRefs: new Set(),
  specialLawIncidents: 0,
};

for (const inc of INCIDENTS) {
  stats.categories.add(inc.category_code);
  if (inc.special_law_limitation_en) stats.specialLawIncidents++;
  for (const mp of inc.mappings) {
    stats.mappingsTotal++;
    if (mp.verification_status === 'verified') stats.verifiedMappings++;
    else stats.unverifiedMappings++;
    if (mp.act_code === 'IPC_1860') stats.ipcRefs.add(mp.section_id);
    if (mp.act_code === 'BNS_2023') stats.bnsRefs.add(mp.section_id);
  }

  const addBatch = (arr, langCode, type, weight) => {
    for (const raw of arr) {
      const norm = normalize(raw);
      if (!norm) continue;
      const dedupKey = `${inc.id}::${norm}`;
      if (seenGlobal.has(dedupKey)) continue;
      seenGlobal.add(dedupKey);
      keywords.push({
        keyword_id: `kw_${kwId++}`,
        incident_id: inc.id,
        keyword: raw.trim(),
        normalized_keyword: norm,
        language_code: langCode,
        keyword_type: type,
        relevance_weight: weight,
      });
      if (langCode === 'en') stats.en++;
      else if (langCode === 'hi') stats.hi++;
      else if (langCode === 'roman_hi') stats.roman_hi++;
    }
  };

  addBatch(inc.en.slice(0, 1), 'en', 'primary', 100);
  addBatch(inc.en.slice(1), 'en', 'synonym', 90);
  addBatch(inc.hi.slice(0, 1), 'hi', 'primary', 100);
  addBatch(inc.hi.slice(1), 'hi', 'hindi', 90);
  addBatch(inc.roman_hi, 'roman_hi', 'roman_hindi', 85);
}

const uniqueAllNorm = new Set(keywords.map((k) => k.normalized_keyword));
stats.totalUniqueNormalized = uniqueAllNorm.size;

const output = {
  version: '2026.12.16-incident-index-v1',
  incidents: INCIDENTS.map((inc) => ({
    incident_id: inc.id,
    category_code: inc.category_code,
    category_en: inc.category_en,
    category_hi: inc.category_hi,
    title_en: inc.title_en,
    title_hi: inc.title_hi,
    special_law_limitation_en: inc.special_law_limitation_en || null,
    special_law_limitation_hi: inc.special_law_limitation_hi || null,
    mappings: inc.mappings,
  })),
  keywords,
};

fs.mkdirSync(path.resolve('assets/data'), { recursive: true });
fs.mkdirSync(path.resolve('docs/incident_search'), { recursive: true });

const jsonOut = path.resolve('assets/data/incident_keyword_index.json');
fs.writeFileSync(jsonOut, JSON.stringify(output), 'utf8');

const csvRows = ['keyword_id,incident_id,category_code,language_code,keyword_type,keyword,normalized_keyword'];
const incById = new Map(INCIDENTS.map((i) => [i.id, i]));
for (const k of keywords) {
  const inc = incById.get(k.incident_id);
  const esc = (v) => `"${String(v).replace(/"/g, '""')}"`;
  csvRows.push([k.keyword_id, k.incident_id, inc.category_code, k.language_code, k.keyword_type, k.keyword, k.normalized_keyword].map(esc).join(','));
}
fs.writeFileSync(path.resolve('docs/incident_search/incident_keyword_inventory.csv'), '\uFEFF' + csvRows.join('\n'), 'utf8');

const bytes = fs.statSync(jsonOut).size;
console.log(JSON.stringify({
  categories: stats.categories.size,
  incidents: stats.incidents,
  en_keywords: stats.en,
  hi_keywords: stats.hi,
  roman_hi_aliases: stats.roman_hi,
  total_keywords: keywords.length,
  unique_normalized_expressions: stats.totalUniqueNormalized,
  mappings_total: stats.mappingsTotal,
  verified_mappings: stats.verifiedMappings,
  unverified_mappings: stats.unverifiedMappings,
  ipc_sections_referenced: stats.ipcRefs.size,
  bns_sections_referenced: stats.bnsRefs.size,
  special_law_incidents: stats.specialLawIncidents,
  asset_bytes: bytes,
  asset_kb: (bytes / 1024).toFixed(1),
}, null, 2));
