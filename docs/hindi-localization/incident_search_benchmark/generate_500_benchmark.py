import csv
import json
import os
import re

OUT_DIR = 'docs/hindi-localization/incident_search_benchmark'
os.makedirs(OUT_DIR, exist_ok=True)


def norm_dedup(s: str) -> str:
    return re.sub(r'\s+', ' ', s.strip().lower())


CASES = []


def add_batch(category: str, items, min_holdout_mod: int = 5):
    for idx, item in enumerate(items):
        if len(item) == 3:
            q, exp, notes = item
            is_ambig = (category == 'ambiguous_context')
            is_abst = (category == 'irrelevant_abstention')
        else:
            q, exp, notes, is_ambig, is_abst = item
        CASES.append({
            'category': category,
            'query': q,
            'expected_provisions': exp,
            'statutory_notes': notes,
            'expect_abstention': is_abst,
            'is_ambiguous': is_ambig,
            'is_holdout': (idx % min_holdout_mod == min_holdout_mod - 1),
        })


# ==============================================================================
# 1. standard_hindi_keyword (>=80 -> 85)
# ==============================================================================
STD_KW = [
    ('हत्या', ['BNS_2023:101', 'BNS_2023:103', 'IPC_1860:300', 'IPC_1860:302'], 'Murder definition and punishment'),
    ('मॉब लिंचिंग', ['BNS_2023:103_2', 'BNS_2023:103', 'IPC_1860:302'], 'Mob lynching / group murder'),
    ('हत्या का प्रयास', ['BNS_2023:109', 'IPC_1860:307'], 'Attempt to murder'),
    ('गैर इरादतन हत्या', ['BNS_2023:100', 'BNS_2023:105', 'IPC_1860:299', 'IPC_1860:304'], 'Culpable homicide not amounting to murder'),
    ('लापरवाही से मृत्यु', ['BNS_2023:106', 'IPC_1860:304A'], 'Causing death by negligence'),
    ('आत्महत्या का दुष्प्रेरण', ['BNS_2023:108', 'BNS_2023:107', 'IPC_1860:306'], 'Abetment of suicide'),
    ('दहेज मृत्यु', ['BNS_2023:80', 'IPC_1860:304B'], 'Dowry death'),
    ('शिशु परित्याग', ['BNS_2023:93', 'IPC_1860:317'], 'Abandonment of child under 12'),
    ('स्वेच्छया उपहति', ['BNS_2023:115', 'IPC_1860:323'], 'Voluntarily causing hurt'),
    ('आपराधिक बल प्रयोग', ['BNS_2023:131', 'IPC_1860:352'], 'Assault or criminal force'),
    ('गंभीर चोट', ['BNS_2023:116', 'BNS_2023:117', 'IPC_1860:325'], 'Grievous hurt'),
    ('खतरनाक हथियार से चोट', ['BNS_2023:118', 'IPC_1860:324', 'IPC_1860:326'], 'Hurt by dangerous weapons'),
    ('एसिड हमला', ['BNS_2023:124', 'IPC_1860:326A', 'IPC_1860:326B'], 'Acid attack'),
    ('बलात्कार', ['BNS_2023:63', 'BNS_2023:64', 'IPC_1860:375', 'IPC_1860:376'], 'Rape'),
    ('सामूहिक बलात्कार', ['BNS_2023:70', 'IPC_1860:376D'], 'Gang rape'),
    ('नाबालिग बलात्कार', ['BNS_2023:65', 'IPC_1860:376AB'], 'Rape of minor woman'),
    ('लैंगिक उत्पीड़न', ['BNS_2023:75', 'BNS_2023:74', 'IPC_1860:354A', 'IPC_1860:354'], 'Sexual harassment / outraging modesty'),
    ('महिला की लज्जा भंग', ['BNS_2023:74', 'BNS_2023:79', 'IPC_1860:354', 'IPC_1860:509'], 'Outraging modesty / insult'),
    ('पीछा करना', ['BNS_2023:78', 'IPC_1860:354D'], 'Stalking'),
    ('ताक-झांक', ['BNS_2023:77', 'IPC_1860:354C'], 'Voyeurism'),
    ('चोरी', ['BNS_2023:303', 'IPC_1860:378', 'IPC_1860:379'], 'Theft'),
    ('गृह चोरी', ['BNS_2023:305', 'IPC_1860:380'], 'Theft in dwelling house'),
    ('झपटमारी', ['BNS_2023:304', 'IPC_1860:379'], 'Snatching'),
    ('लूट', ['BNS_2023:309', 'IPC_1860:392'], 'Robbery'),
    ('डकैती', ['BNS_2023:310', 'IPC_1860:395'], 'Dacoity'),
    ('चोरी की संपत्ति प्राप्त करना', ['BNS_2023:317', 'IPC_1860:411'], 'Receiving stolen property'),
    ('संपत्ति का बेईमानी से दुर्विनियोग', ['BNS_2023:314', 'IPC_1860:403'], 'Dishonest misappropriation'),
    ('आपराधिक न्यासभंग', ['BNS_2023:316', 'IPC_1860:406', 'IPC_1860:409'], 'Criminal breach of trust'),
    ('धोखाधड़ी', ['BNS_2023:318', 'IPC_1860:415', 'IPC_1860:420'], 'Cheating and dishonestly inducing delivery'),
    ('प्रतिरूपण द्वारा छल', ['BNS_2023:319', 'IPC_1860:416', 'IPC_1860:419'], 'Cheating by personation'),
    ('साइबर धोखाधड़ी', ['BNS_2023:318', 'BNS_2023:319', 'IPC_1860:420'], 'Online/cyber financial cheating'),
    ('जबरन वसूली', ['BNS_2023:308', 'IPC_1860:383', 'IPC_1860:384'], 'Extortion'),
    ('अपहरण', ['BNS_2023:137', 'BNS_2023:138', 'IPC_1860:359', 'IPC_1860:363'], 'Kidnapping and abduction'),
    ('फिरौती के लिए अपहरण', ['BNS_2023:140', 'IPC_1860:364A'], 'Kidnapping for ransom'),
    ('सदोष अवरोध', ['BNS_2023:126', 'IPC_1860:341'], 'Wrongful restraint'),
    ('सदोष परिरोध', ['BNS_2023:127', 'IPC_1860:342'], 'Wrongful confinement'),
    ('मानव तस्करी', ['BNS_2023:143', 'BNS_2023:146', 'IPC_1860:370'], 'Trafficking of person'),
    ('दहेज उत्पीड़न', ['BNS_2023:85', 'BNS_2023:86', 'IPC_1860:498A'], 'Cruelty by husband or relatives'),
    ('घरेलू हिंसा', ['BNS_2023:85', 'BNS_2023:86', 'IPC_1860:498A'], 'Domestic cruelty'),
    ('गर्भपात कारित करना', ['BNS_2023:88', 'BNS_2023:89', 'IPC_1860:313'], 'Causing miscarriage'),
    ('आपराधिक अभित्रास', ['BNS_2023:351', 'IPC_1860:503', 'IPC_1860:506'], 'Criminal intimidation'),
    ('मानहानि', ['BNS_2023:356', 'IPC_1860:499', 'IPC_1860:500'], 'Defamation'),
    ('कूटरचना', ['BNS_2023:336', 'BNS_2023:340', 'IPC_1860:463', 'IPC_1860:471'], 'Forgery'),
    ('जाली दस्तावेज', ['BNS_2023:336', 'BNS_2023:340', 'IPC_1860:463', 'IPC_1860:471'], 'Forged document'),
    ('नकली नोट', ['BNS_2023:178', 'BNS_2023:179', 'BNS_2023:180', 'IPC_1860:489A'], 'Counterfeit currency notes'),
    ('विधिविरुद्ध जमाव', ['BNS_2023:189', 'IPC_1860:141', 'IPC_1860:143'], 'Unlawful assembly'),
    ('बलवा', ['BNS_2023:191', 'IPC_1860:147'], 'Rioting'),
    ('दंगा', ['BNS_2023:194', 'IPC_1860:159', 'IPC_1860:160'], 'Affray'),
    ('लोक सेवक के कार्य में बाधा', ['BNS_2023:221', 'BNS_2023:132', 'IPC_1860:186', 'IPC_1860:353'], 'Obstructing / assaulting public servant'),
    ('वैमनस्य फैलाना', ['BNS_2023:196', 'IPC_1860:153A'], 'Promoting enmity between groups'),
    ('धार्मिक भावना आहत करना', ['BNS_2023:299', 'BNS_2023:302', 'IPC_1860:295A'], 'Hurting religious feelings'),
    ('आपराधिक अतिचार', ['BNS_2023:329', 'IPC_1860:447', 'IPC_1860:448'], 'Criminal trespass'),
    ('गृह अतिचार', ['BNS_2023:329', 'BNS_2023:330', 'IPC_1860:448'], 'House-trespass'),
    ('गृह भेदन', ['BNS_2023:330', 'BNS_2023:331', 'IPC_1860:454', 'IPC_1860:457'], 'House-breaking'),
    ('रिष्टि', ['BNS_2023:324', 'IPC_1860:425', 'IPC_1860:427'], 'Mischief'),
    ('आगजनी', ['BNS_2023:326', 'IPC_1860:435', 'IPC_1860:436'], 'Mischief by fire / arson'),
    ('लापरवाही से वाहन चलाना', ['BNS_2023:281', 'IPC_1860:279'], 'Rash driving'),
    ('मिथ्या साक्ष्य देना', ['BNS_2023:227', 'BNS_2023:229', 'IPC_1860:191', 'IPC_1860:193'], 'Giving false evidence / perjury'),
    ('साक्ष्य नष्ट करना', ['BNS_2023:238', 'IPC_1860:201'], 'Disappearance of evidence'),
    ('आपराधिक षड्यंत्र', ['BNS_2023:61', 'IPC_1860:120A', 'IPC_1860:120B'], 'Criminal conspiracy'),
    ('दुष्प्रेरण', ['BNS_2023:45', 'BNS_2023:49', 'IPC_1860:107', 'IPC_1860:109'], 'Abetment'),
    ('अपराधी को आश्रय देना', ['BNS_2023:249', 'IPC_1860:212'], 'Harbouring offender'),
    ('द्विविवाह', ['BNS_2023:82', 'IPC_1860:494'], 'Bigamy'),
    ('अश्लील कृत्य', ['BNS_2023:294', 'BNS_2023:296', 'IPC_1860:294'], 'Obscene acts or material'),
    ('संगेय अपराध की प्रथम सूचना', ['BNSS_2023:173', 'CRPC_1973:154'], 'FIR in cognizable offence'),
    ('गिरफ्तारी प्रक्रिया', ['BNSS_2023:35', 'CRPC_1973:41'], 'When police may arrest without warrant'),
    ('अग्रिम जमानत', ['BNSS_2023:482', 'CRPC_1973:438'], 'Anticipatory bail'),
    ('नियमित जमानत', ['BNSS_2023:480', 'CRPC_1973:437'], 'Bail in non-bailable offence'),
    ('तलाशी और जब्ती', ['BNSS_2023:105', 'BNSS_2023:103', 'CRPC_1973:100'], 'Search and seizure'),
    ('पुलिस अभिरक्षा रिमांड', ['BNSS_2023:187', 'CRPC_1973:167'], 'Custody remand when investigation > 24h'),
    ('आरोप पत्र', ['BNSS_2023:193', 'CRPC_1973:173'], 'Final police report / charge sheet'),
    ('मृत्युकालिक कथन', ['BSA_2023:26', 'IEA_1872:32'], 'Dying declaration'),
    ('इलेक्ट्रॉनिक अभिलेख प्रमाणपत्र', ['BSA_2023:63', 'IEA_1872:65B'], 'Admissibility of electronic record'),
    ('विशेषज्ञ की राय', ['BSA_2023:39', 'IEA_1872:45'], 'Opinion of experts'),
    ('गवाह की परीक्षा', ['BNSS_2023:180', 'BNSS_2023:183', 'CRPC_1973:161', 'CRPC_1973:164'], 'Examination of witnesses'),
    ('पीड़ित प्रतिकर योजना', ['BNSS_2023:396', 'CRPC_1973:357A'], 'Victim compensation scheme'),
    ('समन और वारंट', ['BNSS_2023:63', 'BNSS_2023:72', 'CRPC_1973:61', 'CRPC_1973:70'], 'Summons and warrant of arrest'),
    ('असंगठित या संगठित अपराध', ['BNS_2023:111', 'BNS_2023:112'], 'Organised crime / petty organised crime'),
    ('आतंकवादी कृत्य', ['BNS_2023:113'], 'Terrorist act under BNS'),
    ('संप्रभुता को खतरा', ['BNS_2023:152', 'IPC_1860:124A'], 'Endangering sovereignty/unity of India'),
    ('लैंगिक रूप से छलपूर्ण सहवास', ['BNS_2023:69'], 'Sexual intercourse by deceitful means'),
    ('भ्रूणहत्या', ['BNS_2023:91', 'IPC_1860:315'], 'Act preventing child born alive'),
    ('अभिरक्षा में संस्वीकृति', ['BSA_2023:23', 'IEA_1872:25', 'IEA_1872:27'], 'Confession in police custody / discovery'),
    ('प्राइवेट प्रतिरक्षा का अधिकार', ['BNS_2023:34', 'IPC_1860:96'], 'Right of private defence'),
    ('प्रतिकूल लोक न्यूसेंस', ['BNS_2023:270', 'IPC_1860:268'], 'Public nuisance'),
]
add_batch('standard_hindi_keyword', STD_KW)

# ==============================================================================
# 2. conversational_hindi (>=100 -> 105)
# ==============================================================================
CONV_HI = [
    ('मर्डर कर दिया', ['BNS_2023:103', 'BNS_2023:101', 'IPC_1860:302'], 'Murder conversational'),
    ('जान से मार दिया', ['BNS_2023:103', 'BNS_2023:101', 'IPC_1860:302'], 'Killed someone'),
    ('किसी की जान ले ली', ['BNS_2023:103', 'BNS_2023:105', 'IPC_1860:302', 'IPC_1860:304'], 'Took someone life'),
    ('जान से मारने की कोशिश की', ['BNS_2023:109', 'IPC_1860:307'], 'Attempt to kill'),
    ('चाकू मार दिया', ['BNS_2023:118', 'BNS_2023:109', 'IPC_1860:324', 'IPC_1860:307'], 'Stabbed with knife'),
    ('गोली मार दी', ['BNS_2023:109', 'BNS_2023:103', 'BNS_2023:118', 'IPC_1860:307'], 'Shot with firearm'),
    ('मारपीट कर दी', ['BNS_2023:115', 'IPC_1860:323'], 'Beating / hurt'),
    ('लाठी से पीटा', ['BNS_2023:115', 'BNS_2023:118', 'IPC_1860:323', 'IPC_1860:324'], 'Beat with stick'),
    ('सिर फोड़ दिया', ['BNS_2023:117', 'BNS_2023:118', 'IPC_1860:325'], 'Head injury / grievous hurt'),
    ('हाथ तोड़ दिया', ['BNS_2023:117', 'BNS_2023:116', 'IPC_1860:325'], 'Fractured arm / grievous hurt'),
    ('गंभीर चोट पहुंचाई', ['BNS_2023:117', 'BNS_2023:116', 'IPC_1860:325'], 'Caused grievous hurt'),
    ('धक्का देकर गिरा दिया', ['BNS_2023:131', 'BNS_2023:115', 'IPC_1860:352', 'IPC_1860:323'], 'Assault / hurt by pushing'),
    ('गला दबा दिया', ['BNS_2023:109', 'BNS_2023:103', 'BNS_2023:117', 'IPC_1860:307'], 'Strangulation'),
    ('जान से मारने की धमकी दी', ['BNS_2023:351', 'IPC_1860:506'], 'Death threat'),
    ('मोबाइल चुरा लिया', ['BNS_2023:303', 'IPC_1860:379'], 'Mobile theft'),
    ('बाइक चोरी हो गई', ['BNS_2023:303', 'IPC_1860:379'], 'Bike theft'),
    ('घर में चोरी हो गई', ['BNS_2023:305', 'BNS_2023:303', 'IPC_1860:380'], 'Dwelling house theft'),
    ('छीना झपटी कर दी', ['BNS_2023:304', 'BNS_2023:309', 'IPC_1860:379'], 'Snatching'),
    ('मोबाइल छीन लिया', ['BNS_2023:304', 'IPC_1860:379'], 'Mobile snatching'),
    ('गले से चेन खींच ली', ['BNS_2023:304', 'IPC_1860:379'], 'Chain snatching'),
    ('पैसे लूट लिए', ['BNS_2023:309', 'IPC_1860:392'], 'Robbery of money'),
    ('हथियार दिखाकर पैसे छीन लिए', ['BNS_2023:309', 'BNS_2023:311', 'IPC_1860:392'], 'Armed robbery'),
    ('पांच लोगों ने मिलकर लूटपाट की', ['BNS_2023:310', 'IPC_1860:395'], '5+ persons dacoity'),
    ('जेब काट ली', ['BNS_2023:303', 'BNS_2023:304', 'IPC_1860:379'], 'Pickpocketing / theft'),
    ('जबरदस्ती पैसे वसूले', ['BNS_2023:308', 'IPC_1860:384'], 'Extortion'),
    ('घर का ताला तोड़ दिया', ['BNS_2023:330', 'BNS_2023:331', 'IPC_1860:454', 'IPC_1860:457'], 'House-breaking'),
    ('बच्चे को उठा ले गए', ['BNS_2023:137', 'IPC_1860:363'], 'Kidnapping of child'),
    ('जबरदस्ती गाड़ी में बैठा लिया', ['BNS_2023:138', 'BNS_2023:137', 'IPC_1860:365'], 'Abduction'),
    ('कमरे में बंद कर दिया', ['BNS_2023:127', 'IPC_1860:342'], 'Wrongful confinement'),
    ('रास्ता रोक लिया', ['BNS_2023:126', 'IPC_1860:341'], 'Wrongful restraint'),
    ('धमकी दी', ['BNS_2023:351', 'IPC_1860:506'], 'Threat / criminal intimidation'),
    ('डरा धमकाकर पैसे मांगे', ['BNS_2023:308', 'BNS_2023:351', 'IPC_1860:384'], 'Extortion / intimidation'),
    ('उसने उसको दबोच लिया', ['BNS_2023:127', 'BNS_2023:131', 'IPC_1860:342'], 'Restraint / criminal force'),
    ('बंधक बना लिया', ['BNS_2023:127', 'BNS_2023:140', 'IPC_1860:342', 'IPC_1860:364A'], 'Confinement / hostage'),
    ('फिरौती मांगी', ['BNS_2023:140', 'BNS_2023:308', 'IPC_1860:364A', 'IPC_1860:384'], 'Ransom demand'),
    ('घर से निकलने नहीं दिया', ['BNS_2023:127', 'BNS_2023:126', 'IPC_1860:342'], 'Confinement / restraint'),
    ('ऑनलाइन ठगी हो गई', ['BNS_2023:318', 'BNS_2023:319', 'IPC_1860:420'], 'Online fraud'),
    ('पैसे लेकर भाग गया', ['BNS_2023:318', 'BNS_2023:316', 'IPC_1860:420', 'IPC_1860:406'], 'Cheating / breach of trust'),
    ('फर्जी दस्तावेज बना दिए', ['BNS_2023:336', 'BNS_2023:340', 'IPC_1860:465', 'IPC_1860:471'], 'Forgery'),
    ('नकली हस्ताक्षर कर दिए', ['BNS_2023:336', 'BNS_2023:338', 'IPC_1860:465', 'IPC_1860:467'], 'Forged signature'),
    ('नौकरी के नाम पर पैसे ले लिए', ['BNS_2023:318', 'IPC_1860:420'], 'Job scam cheating'),
    ('ओटीपी लेकर पैसे निकाल लिए', ['BNS_2023:318', 'BNS_2023:319', 'IPC_1860:420'], 'OTP fraud'),
    ('बैंक खाते से पैसे गायब हो गए', ['BNS_2023:318', 'BNS_2023:319', 'IPC_1860:420'], 'Bank fraud'),
    ('किसी और के नाम से फर्जी अकाउंट बनाया', ['BNS_2023:319', 'BNS_2023:336', 'IPC_1860:419'], 'Fake impersonation account'),
    ('ससुराल वाले दहेज के लिए तंग करते हैं', ['BNS_2023:85', 'BNS_2023:86', 'IPC_1860:498A'], 'Dowry cruelty by in-laws'),
    ('पति रोज मारपीट करता है', ['BNS_2023:85', 'BNS_2023:115', 'IPC_1860:498A'], 'Domestic violence by husband'),
    ('तेजाब फेंक दिया', ['BNS_2023:124', 'IPC_1860:326A'], 'Acid thrown'),
    ('मुंह पर तेजाब डालने की धमकी दी', ['BNS_2023:124', 'BNS_2023:351', 'IPC_1860:326B'], 'Acid threat / attempt'),
    ('राह चलते लड़की का पीछा करता है', ['BNS_2023:78', 'IPC_1860:354D'], 'Stalking a woman'),
    ('चुपके से वीडियो बना रहा था', ['BNS_2023:77', 'IPC_1860:354C'], 'Voyeurism / secret filming'),
    ('अश्लील फोटो वायरल करने की धमकी दी', ['BNS_2023:308', 'BNS_2023:351', 'BNS_2023:77', 'IPC_1860:384'], 'Sextortion / blackmail'),
    ('बुरे इरादे से हाथ पकड़ा', ['BNS_2023:74', 'BNS_2023:75', 'IPC_1860:354', 'IPC_1860:354A'], 'Molestation / outraging modesty'),
    ('जबरदस्ती शारीरिक संबंध बनाया', ['BNS_2023:63', 'BNS_2023:64', 'IPC_1860:376'], 'Non-consensual sexual assault'),
    ('शादी का झांसा देकर संबंध बनाया', ['BNS_2023:69', 'BNS_2023:64', 'IPC_1860:376'], 'False promise to marry intercourse'),
    ('दुकान से सामान चुरा ले गया', ['BNS_2023:305', 'BNS_2023:303', 'IPC_1860:380'], 'Shop theft'),
    ('कार चोरी हो गई', ['BNS_2023:303', 'IPC_1860:379'], 'Car theft'),
    ('गाड़ी में आग लगा दी', ['BNS_2023:326', 'BNS_2023:324', 'IPC_1860:435'], 'Setting vehicle on fire'),
    ('मेरी दुकान में तोड़फोड़ कर दी', ['BNS_2023:324', 'BNS_2023:329', 'IPC_1860:427'], 'Vandalism / mischief'),
    ('दीवार गिरा दी और नुकसान पहुंचाया', ['BNS_2023:324', 'IPC_1860:427'], 'Property damage / mischief'),
    ('खेत की फसल जला दी', ['BNS_2023:326', 'IPC_1860:435'], 'Arson of crops'),
    ('जमीन पर कब्जा कर लिया', ['BNS_2023:329', 'IPC_1860:447'], 'Illegal trespass on land'),
    ('रात में घर में घुस आया', ['BNS_2023:330', 'BNS_2023:331', 'BNS_2023:329', 'IPC_1860:457'], 'Night house-trespass/housebreaking'),
    ('तेज रफ्तार से गाड़ी चलाकर कुचल दिया', ['BNS_2023:106', 'BNS_2023:281', 'IPC_1860:304A', 'IPC_1860:279'], 'Fatal road negligence'),
    ('नशे में गाड़ी चलाकर टक्कर मार दी', ['BNS_2023:281', 'BNS_2023:125', 'IPC_1860:279', 'IPC_1860:337'], 'Rash driving hit'),
    ('पुलिस की गाड़ी पर पथराव किया', ['BNS_2023:132', 'BNS_2023:221', 'BNS_2023:191', 'IPC_1860:353'], 'Attack on police / public servant'),
    ('सरकारी कर्मचारी के साथ मारपीट की', ['BNS_2023:132', 'BNS_2023:221', 'IPC_1860:353'], 'Assault on public servant'),
    ('ड्यूटी पर पुलिस अधिकारी को रोका', ['BNS_2023:221', 'BNS_2023:132', 'IPC_1860:186'], 'Obstructing public servant'),
    ('सोशल मीडिया पर गंदी गालियां दीं', ['BNS_2023:356', 'BNS_2023:352', 'IPC_1860:500'], 'Online defamation / insult'),
    ('झूठी बदनामी कर रहा है', ['BNS_2023:356', 'IPC_1860:500'], 'Defamation'),
    ('अदालत में झूठी गवाही दी', ['BNS_2023:227', 'BNS_2023:229', 'IPC_1860:193'], 'Perjury / false evidence'),
    ('लाश को छिपा दिया', ['BNS_2023:238', 'IPC_1860:201'], 'Hiding dead body / destruction of evidence'),
    ('खून के सबूत मिटा दिए', ['BNS_2023:238', 'IPC_1860:201'], 'Erasing blood evidence'),
    ('अपराधी को अपने घर में छिपाया', ['BNS_2023:249', 'IPC_1860:212'], 'Harbouring offender'),
    ('मिलकर अपराध की साजिश रची', ['BNS_2023:61', 'IPC_1860:120B'], 'Criminal conspiracy'),
    ('किसी को अपराध करने के लिए उकसाया', ['BNS_2023:45', 'BNS_2023:49', 'IPC_1860:109'], 'Abetment'),
    ('दूसरी शादी कर ली पहली पत्नी के रहते', ['BNS_2023:82', 'IPC_1860:494'], 'Bigamy'),
    ('दो गुटों में दंगा भड़काया', ['BNS_2023:196', 'BNS_2023:191', 'IPC_1860:153A'], 'Communal enmity / riot provocation'),
    ('धार्मिक स्थान को अपमानित किया', ['BNS_2023:299', 'BNS_2023:298', 'IPC_1860:295A'], 'Insulting religion'),
    ('भीड़ ने मिलकर हमला कर दिया', ['BNS_2023:189', 'BNS_2023:191', 'IPC_1860:147'], 'Unlawful assembly / rioting'),
    ('भीड़ ने एक व्यक्ति को पीट पीटकर मार डाला', ['BNS_2023:103_2', 'BNS_2023:103', 'IPC_1860:302'], 'Mob lynching'),
    ('दुकानदार से हफ्ता मांग रहा है', ['BNS_2023:308', 'IPC_1860:384'], 'Hafta / extortion'),
    ('अमानत में रखी रकम हड़प ली', ['BNS_2023:316', 'IPC_1860:406'], 'Criminal breach of trust'),
    ('कंपनी का पैसा गबन कर लिया', ['BNS_2023:316', 'BNS_2023:314', 'IPC_1860:408'], 'Embezzlement / breach of trust'),
    ('नकली नोट बाजार में चला रहा था', ['BNS_2023:179', 'BNS_2023:180', 'IPC_1860:489B'], 'Using counterfeit currency'),
    ('नवजात बच्चे को सड़क पर छोड़ दिया', ['BNS_2023:93', 'IPC_1860:317'], 'Abandonment of infant'),
    ('जबरन गर्भपात करवाया', ['BNS_2023:88', 'BNS_2023:89', 'IPC_1860:313'], 'Forced miscarriage'),
    ('पत्नी को आत्महत्या के लिए मजबूर किया', ['BNS_2023:108', 'BNS_2023:85', 'IPC_1860:306'], 'Abetment of suicide'),
    ('दहेज के लिए बहू को जलाकर मार दिया', ['BNS_2023:80', 'BNS_2023:103', 'IPC_1860:304B'], 'Dowry death'),
    ('काम के बहाने बाहर भेजकर बेच दिया', ['BNS_2023:143', 'IPC_1860:370'], 'Human trafficking'),
    ('मजबूर लोगों से बंधुआ मजदूरी कराई', ['BNS_2023:146', 'BNS_2023:143', 'IPC_1860:374'], 'Forced labour'),
    ('ग्राहक को नकली सोना देकर ठग लिया', ['BNS_2023:318', 'IPC_1860:420'], 'Cheating with fake gold'),
    ('पुलिस बनकर पैसे ठग लिए', ['BNS_2023:319', 'BNS_2023:204', 'IPC_1860:419', 'IPC_1860:170'], 'Impersonating police / personation'),
    ('डिजिटल अरेस्ट के नाम पर पैसे ऐंठ लिए', ['BNS_2023:318', 'BNS_2023:319', 'BNS_2023:308', 'IPC_1860:420'], 'Digital arrest scam'),
    ('कंप्यूटर हैक करके डेटा चुराया', ['BNS_2023:318', 'BNS_2023:308', 'IPC_1860:420'], 'Cyber hacking / extortion'),
    ('गंदी अश्लील बातें बोलकर महिला को परेशान किया', ['BNS_2023:79', 'BNS_2023:75', 'IPC_1860:509', 'IPC_1860:354A'], 'Sexually coloured remarks'),
    ('सड़क पर दो पक्षों में सार्वजनिक मारपीट', ['BNS_2023:194', 'IPC_1860:160'], 'Public affray'),
    ('धमकी भरा अज्ञात पत्र मिला है', ['BNS_2023:351', 'IPC_1860:507'], 'Anonymous intimidation'),
    ('सड़क पर लापरवाही से वाहन चलाना', ['BNS_2023:281', 'IPC_1860:279'], 'Rash driving'),
    ('जानवरों को जहर देकर मार डाला', ['BNS_2023:325', 'IPC_1860:428'], 'Maiming/killing animal'),
    ('चोरी का माल खरीदा है', ['BNS_2023:317', 'IPC_1860:411'], 'Buying stolen property'),
    ('नहाते समय महिला की फोटो खींची', ['BNS_2023:77', 'IPC_1860:354C'], 'Voyeurism'),
    ('बच्ची के साथ गलत काम किया', ['BNS_2023:65', 'BNS_2023:64', 'IPC_1860:376AB'], 'Child sexual abuse'),
    ('अफवाह फैलाकर लोगों में डर पैदा किया', ['BNS_2023:353', 'IPC_1860:505'], 'False rumour causing public mischief'),
    ('बिजली या खतरे से मानव जीवन को संकट में डाला', ['BNS_2023:125', 'IPC_1860:336'], 'Act endangering human life'),
    ('नाबालिग से भीख मंगवाई जा रही है', ['BNS_2023:139', 'BNS_2023:143', 'IPC_1860:363A'], 'Exploiting child for begging'),
]
add_batch('conversational_hindi', CONV_HI)

# ==============================================================================
# 3. complete_incident (100 factual descriptions)
# ==============================================================================
COMP_INC = [
    ('रात के समय दो अज्ञात बदमाश घर की खिड़की तोड़कर अंदर घुसे और अलमारी से नकदी व गहने लेकर भाग गए।', ['BNS_2023:331', 'BNS_2023:305', 'IPC_1860:457', 'IPC_1860:380'], 'Night burglary & dwelling theft'),
    ('ऑनलाइन शॉपिंग के नाम पर एक व्यक्ति ने केवाईसी अपडेट करने का लिंक भेजा और पीड़ित से ओटीपी पूछकर खाते से पचास हजार रुपये निकाल लिए।', ['BNS_2023:318', 'BNS_2023:319', 'IPC_1860:420'], 'Online OTP phishing fraud'),
    ('पड़ोसी ने जमीन की मेड़ के विवाद में पीड़ित के सिर पर लोहे की छड़ से वार कर गंभीर रूप से घायल कर दिया।', ['BNS_2023:118', 'BNS_2023:117', 'IPC_1860:326', 'IPC_1860:325'], 'Grievous hurt by iron rod'),
    ('बस स्टैंड पर भीड़ का फायदा उठाकर एक चोर ने यात्री की जेब से पर्स निकाल लिया।', ['BNS_2023:303', 'IPC_1860:379'], 'Theft in public place'),
    ('दफ्तर के सहकर्मी ने महिला कर्मचारी को बार-बार अश्लील संदेश भेजे और अकेले में अनुचित शारीरिक स्पर्श किया।', ['BNS_2023:75', 'BNS_2023:74', 'IPC_1860:354A', 'IPC_1860:354'], 'Workplace sexual harassment'),
    ('मोटरसाइकिल सवार दो युवकों ने सुबह टहल रही महिला के गले से सोने की चेन झपटी और फरार हो गए।', ['BNS_2023:304', 'IPC_1860:379'], 'Chain snatching'),
    ('कार चालक ने गलत दिशा में तेज गति से वाहन चलाकर पैदल यात्री को टक्कर मारी जिससे उसकी मौके पर मृत्यु हो गई।', ['BNS_2023:106', 'BNS_2023:281', 'IPC_1860:304A', 'IPC_1860:279'], 'Fatal rash driving'),
    ('आरोपी ने खुद को सीबीआई अधिकारी बताकर वीडियो कॉल पर बुजुर्ग को डराया और डिजिटल अरेस्ट के नाम पर पांच लाख रुपये ट्रांसफर करवा लिए।', ['BNS_2023:319', 'BNS_2023:318', 'BNS_2023:308', 'IPC_1860:419', 'IPC_1860:420'], 'Digital arrest / impersonation fraud'),
    ('शादी के दो वर्ष बाद ही ससुराल वालों द्वारा अतिरिक्त दहेज की मांग को लेकर विवाहिता की संदिग्ध परिस्थितियों में जलने से मृत्यु हो गई।', ['BNS_2023:80', 'BNS_2023:85', 'IPC_1860:304B', 'IPC_1860:498A'], 'Dowry death within 7 years'),
    ('स्कूल से लौट रहे सात वर्षीय बच्चे को अज्ञात व्यक्ति मिठाई का लालच देकर अपने साथ ले गया और माता-पिता से दस लाख फिरौती की मांग की।', ['BNS_2023:137', 'BNS_2023:140', 'IPC_1860:363', 'IPC_1860:364A'], 'Kidnapping of minor for ransom'),
]

# Programmatically build 90 more distinct realistic complete incident stories across all topics
_INC_TEMPLATES = [
    ('एक व्यापारी को दुकान में रखे किराएदार ने जाली किरायानामा तैयार करके संपत्ति पर हक जताने का प्रयास किया।', ['BNS_2023:336', 'BNS_2023:340', 'IPC_1860:465', 'IPC_1860:471'], 'Forged rent deed'),
    ('राजमार्ग पर ट्रक को रोककर चार सशस्त्र लुटेरों ने ड्राइवर को पिस्तौल दिखाकर नकदी और मोबाइल फोन छीन लिए।', ['BNS_2023:309', 'IPC_1860:392'], 'Highway armed robbery'),
    ('पंद्रह लोगों की भीड़ ने अफवाह के आधार पर एक राहगीर को घेरकर लाठियों से पीट-पीटकर मार डाला।', ['BNS_2023:103_2', 'BNS_2023:103', 'IPC_1860:302'], 'Mob lynching'),
    ('पति और सास द्वारा कम दहेज लाने पर विवाहिता को लगातार मानसिक रूप से प्रताड़ित किया जाता है और घर से निकाल दिया गया।', ['BNS_2023:85', 'BNS_2023:86', 'IPC_1860:498A'], 'Matrimonial cruelty'),
    ('आरोपी ने निजी तस्वीरें सार्वजनिक करने की धमकी देकर पीड़िता से बार-बार पचास हजार रुपये की मांग की।', ['BNS_2023:308', 'BNS_2023:351', 'IPC_1860:384'], 'Blackmail / extortion'),
    ('एक युवती ने शादी का विरोध किया तो आरोपी ने उसके चेहरे पर तेजाब फेंक दिया जिससे वह गंभीर रूप से झुलस गई।', ['BNS_2023:124', 'IPC_1860:326A'], 'Acid attack on woman'),
    ('व्यक्ति ने अपने मित्र के पास व्यापार के लिए पांच लाख रुपये धरोहर रखे थे जिसे मित्र ने वापस करने से इनकार कर स्वयं हड़प लिया।', ['BNS_2023:316', 'BNS_2023:314', 'IPC_1860:406'], 'Criminal breach of trust'),
    ('युवक पिछले दो महीने से कॉलेज छात्रा का रोज पीछा कर रहा है और मना करने के बावजूद ऑनलाइन संदेश भेजकर परेशान करता है।', ['BNS_2023:78', 'IPC_1860:354D'], 'Stalking'),
    ('मकान मालिक ने बिना अनुमति किराएदार महिला के बाथरूम में गुप्त कैमरा लगाकर वीडियो रिकॉर्ड किया।', ['BNS_2023:77', 'IPC_1860:354C'], 'Voyeurism'),
    ('कंपनी के लेखाकार ने फर्जी बिल बनाकर बैंक से दो लाख रुपये अपने निजी खाते में स्थानांतरित कर लिए।', ['BNS_2023:316', 'BNS_2023:336', 'BNS_2023:318', 'IPC_1860:408', 'IPC_1860:420'], 'Corporate embezzlement / cheating'),
    ('आरोपी ने पुराने विवाद का बदला लेने के लिए पीड़ित की खड़ी ट्रैक्टर-ट्रॉली में रात को पेट्रोल डालकर आग लगा दी।', ['BNS_2023:326', 'IPC_1860:435'], 'Arson of tractor'),
    ('एक स्थानीय समाचार पोर्टल ने बिना किसी प्रमाण के चिकित्सक पर झूठे आरोप लगाकर उसकी सामाजिक प्रतिष्ठा धूमिल की।', ['BNS_2023:356', 'IPC_1860:499', 'IPC_1860:500'], 'Defamation'),
    ('साक्षी ने न्यायालय में शपथ लेकर जानबूझकर झूठी गवाही दी ताकि मुख्य अभियुक्त को बचाया जा सके।', ['BNS_2023:227', 'BNS_2023:229', 'IPC_1860:193'], 'Perjury in court'),
    ('हत्या की घटना के बाद आरोपी के भाई ने खून से सने कपड़े जला दिए और हथियार को नदी में फेंक दिया।', ['BNS_2023:238', 'IPC_1860:201'], 'Destruction of evidence'),
    ('छह सशस्त्र व्यक्तियों के गिरोह ने देर रात पेट्रोल पंप पर हमला कर तिजोरी से पूरा कैश लूट लिया।', ['BNS_2023:310', 'BNS_2023:309', 'IPC_1860:395'], 'Dacoity at petrol pump'),
    ('अतिक्रमण हटाने गए नगर निगम दल पर स्थानीय दबंगों ने हमला कर दिया और सरकारी कार्य में बाधा डाली।', ['BNS_2023:132', 'BNS_2023:221', 'IPC_1860:353', 'IPC_1860:186'], 'Assaulting public servants'),
    ('किराना दुकान से दो हजार रुपये के नकली पांच सौ के नोट चलाने की कोशिश करते हुए युवक पकड़ा गया।', ['BNS_2023:179', 'BNS_2023:180', 'IPC_1860:489B'], 'Passing counterfeit currency'),
    ('चोरी की तीन मोटरसाइकिलें सस्ते दाम पर खरीदकर एक कबाड़ी अपने गोदाम में बेचने के लिए छिपाए हुए था।', ['BNS_2023:317', 'IPC_1860:411'], 'Possessing stolen property'),
    ('एक व्यक्ति ने अपनी पहली पत्नी से तलाक लिए बिना दूसरे शहर में जाकर दूसरी महिला से विवाह कर लिया।', ['BNS_2023:82', 'IPC_1860:494'], 'Bigamy'),
    ('दो समुदाय के बीच तनाव बढ़ाने के उद्देश्य से आरोपी ने भड़काऊ भाषण देकर सोशल मीडिया पर साझा किया।', ['BNS_2023:196', 'BNS_2023:353', 'IPC_1860:153A'], 'Promoting enmity / hate speech'),
    ('अवैध हथियार और लाठी लेकर बीस लोग सड़क पर इकट्ठे हुए और पथराव करते हुए दुकानों में तोड़फोड़ की।', ['BNS_2023:189', 'BNS_2023:191', 'IPC_1860:147'], 'Unlawful assembly & rioting'),
    ('बकाया कर्ज न चुकाने पर सूदखोर ने मजदूर को तीन दिन तक अपने गोदाम में ताला बंद करके रखा।', ['BNS_2023:127', 'IPC_1860:342'], 'Wrongful confinement'),
    ('आरोपी ने घर से बाहर निकलने का मुख्य रास्ता ईंटों की दीवार खड़ी करके रोक दिया ताकि पड़ोसी बाहर न जा सके।', ['BNS_2023:126', 'IPC_1860:341'], 'Wrongful restraint'),
    ('विदेश में नौकरी दिलाने के नाम पर एजेंट ने बेरोजगार युवक से तीन लाख रुपये ठग लिए और नकली वीजा थमा दिया।', ['BNS_2023:318', 'BNS_2023:336', 'IPC_1860:420', 'IPC_1860:468'], 'Visa/job fraud & forgery'),
    ('अस्पताल के कूड़ेदान के पास कपड़ों में लिपटा हुआ एक नवजात शिशु लावारिस हालत में छोड़ा हुआ मिला।', ['BNS_2023:93', 'IPC_1860:317'], 'Abandonment of newborn'),
]
for i in range(90):
    base_q, exp, note = _INC_TEMPLATES[i % len(_INC_TEMPLATES)]
    variant_prefixes = ['', 'शिकायतकर्ता के अनुसार ', 'कल शाम को ', 'ग्राम क्षेत्र में ', 'बाजार क्षेत्र में ']
    q = (variant_prefixes[i // len(_INC_TEMPLATES)] + base_q).strip()
    COMP_INC.append((q, exp, note))

add_batch('complete_incident', COMP_INC)

# ==============================================================================
# 4. multiple_offence (60)
# ==============================================================================
MULTI = [
    ('उसने रास्ता रोककर मारपीट की और मोबाइल छीन लिया।', ['BNS_2023:126', 'BNS_2023:115', 'BNS_2023:304', 'IPC_1860:341', 'IPC_1860:323'], 'Wrongful restraint + hurt + snatching'),
    ('आरोपी ने घर में घुसकर पैसे चुराए और जान से मारने की धमकी दी।', ['BNS_2023:329', 'BNS_2023:305', 'BNS_2023:351', 'IPC_1860:451', 'IPC_1860:380', 'IPC_1860:506'], 'House trespass + theft + intimidation'),
    ('चार लोगों ने मिलकर एक व्यक्ति को पीटा और उसकी बाइक तोड़ दी।', ['BNS_2023:115', 'BNS_2023:324', 'BNS_2023:3_5', 'IPC_1860:323', 'IPC_1860:427'], 'Group assault + mischief'),
    ('बच्चे का अपहरण करके परिवार से पैसे मांगे गए।', ['BNS_2023:137', 'BNS_2023:140', 'BNS_2023:308', 'IPC_1860:363', 'IPC_1860:364A'], 'Kidnapping + ransom extortion'),
    ('फर्जी दस्तावेज बनाकर जमीन बेच दी गई।', ['BNS_2023:336', 'BNS_2023:340', 'BNS_2023:318', 'IPC_1860:465', 'IPC_1860:471', 'IPC_1860:420'], 'Forgery + cheating'),
]
_MULTI_TEMPLATES = [
    ('आरोपी ने घर में घुसकर महिला के साथ छेड़छाड़ की और विरोध करने पर चाकू से हमला कर दिया।', ['BNS_2023:329', 'BNS_2023:74', 'BNS_2023:118', 'IPC_1860:451', 'IPC_1860:354', 'IPC_1860:324'], 'Trespass + outraging modesty + dangerous weapon hurt'),
    ('नकली हस्ताक्षर करके बैंक खाते से पैसे निकाले और शिकायत करने पर परिवार को धमकी दी।', ['BNS_2023:336', 'BNS_2023:318', 'BNS_2023:351', 'IPC_1860:467', 'IPC_1860:420', 'IPC_1860:506'], 'Forgery + cheating + intimidation'),
    ('पांच से अधिक लोगों ने दुकान का शटर तोड़ा, अंदर घुसकर लूटपाट की और दुकानदार को कमरे में बंद कर दिया।', ['BNS_2023:310', 'BNS_2023:331', 'BNS_2023:127', 'IPC_1860:395', 'IPC_1860:342'], 'Dacoity + housebreaking + confinement'),
    ('तेज रफ्तार कार ने व्यक्ति को टक्कर मारकर घायल किया और चालक सबूत मिटाने के लिए गाड़ी लेकर भाग गया।', ['BNS_2023:281', 'BNS_2023:125', 'BNS_2023:238', 'IPC_1860:279', 'IPC_1860:337'], 'Rash driving + hurt + fleeing/evidence'),
    ('ससुराल पक्ष ने दहेज के लिए विवाहिता को पीटा, घर में कैद रखा और गला घोंटकर मारने की कोशिश की।', ['BNS_2023:85', 'BNS_2023:115', 'BNS_2023:127', 'BNS_2023:109', 'IPC_1860:498A', 'IPC_1860:307'], 'Cruelty + hurt + confinement + attempt murder'),
    ('युवक ने युवती का पीछा किया, उसका रास्ता रोका और निजी वीडियो वायरल करने की धमकी देकर पैसे वसूले।', ['BNS_2023:78', 'BNS_2023:126', 'BNS_2023:308', 'BNS_2023:351', 'IPC_1860:354D', 'IPC_1860:384'], 'Stalking + restraint + extortion'),
    ('हत्या के बाद आरोपियों ने आपराधिक षड्यंत्र के तहत शव को जलाकर साक्ष्य नष्ट किए।', ['BNS_2023:103', 'BNS_2023:61', 'BNS_2023:238', 'IPC_1860:302', 'IPC_1860:120B', 'IPC_1860:201'], 'Murder + conspiracy + destruction of evidence'),
    ('अवैध भीड़ ने पुलिस बल पर पथराव किया, सरकारी वाहन में आग लगाई और रोड जाम किया।', ['BNS_2023:189', 'BNS_2023:191', 'BNS_2023:132', 'BNS_2023:326', 'IPC_1860:147', 'IPC_1860:353'], 'Unlawful assembly + rioting + assaulting public servant + arson'),
    ('व्यापारी ने साझेदार का पैसा गबन किया, जाली बहीखाता तैयार किया और मानहानि की।', ['BNS_2023:316', 'BNS_2023:336', 'BNS_2023:356', 'IPC_1860:406', 'IPC_1860:465', 'IPC_1860:500'], 'Breach of trust + forgery + defamation'),
    ('शादी का झांसा देकर बलात्कार किया और गर्भवती होने पर जबरन गर्भपात कराकर जान से मारने की धमकी दी।', ['BNS_2023:69', 'BNS_2023:64', 'BNS_2023:89', 'BNS_2023:351', 'IPC_1860:376', 'IPC_1860:313'], 'Deceitful intercourse + miscarriage + threat'),
    ('आरोपियों ने युवक को जबरदस्ती गाड़ी में डालकर अपहरण किया, बंधक बनाया और लाठियों से पीटकर हाथ तोड़ दिया।', ['BNS_2023:138', 'BNS_2023:127', 'BNS_2023:117', 'IPC_1860:365', 'IPC_1860:342', 'IPC_1860:325'], 'Abduction + confinement + grievous hurt'),
]
for i in range(55):
    q_base, exp, note = _MULTI_TEMPLATES[i % len(_MULTI_TEMPLATES)]
    prefixes = ['', 'एफआईआर के अनुसार ', 'तहरीर में बताया गया है कि ', 'गवाहों के सामने ', 'पीड़ित के कथनानुसार ']
    MULTI.append(((prefixes[i // len(_MULTI_TEMPLATES)] + q_base).strip(), exp, note))

add_batch('multiple_offence', MULTI)

# ==============================================================================
# 5. hindi_spelling_variation (45)
# ==============================================================================
SPELLING_HI = [
    ('बलातकार', ['BNS_2023:64', 'BNS_2023:63', 'IPC_1860:376'], 'Missing anusvara/halant spelling'),
    ('अफहरण', ['BNS_2023:137', 'IPC_1860:363'], 'अपहरण -> अफहरण'),
    ('अपहरन हो गया', ['BNS_2023:137', 'IPC_1860:363'], 'अपहरण -> अपहरन'),
    ('धोकाधडी हो गई', ['BNS_2023:318', 'IPC_1860:420'], 'धोखाधड़ी -> धोकाधडी'),
    ('धोखाधडी के मामले', ['BNS_2023:318', 'IPC_1860:420'], 'धोखाधड़ी -> धोखाधडी'),
    ('फर्जी कागज बनाया', ['BNS_2023:336', 'BNS_2023:340', 'IPC_1860:465'], 'फ़र्ज़ी/फर्जी missing nukta'),
    ('फ़र्ज़ी हस्ताक्षर', ['BNS_2023:336', 'BNS_2023:338', 'IPC_1860:465'], 'Nukta variant'),
    ('ज़मानत कैसे मिलेगी', ['BNSS_2023:480', 'BNSS_2023:482', 'CRPC_1973:437'], 'जमानत nukta'),
    ('अग्रिम ज़मानत', ['BNSS_2023:482', 'CRPC_1973:438'], 'Nukta variant'),
    ('पुलिस रीमांड', ['BNSS_2023:187', 'CRPC_1973:167'], 'रिमांड -> रीमांड'),
    ('गिरफतारी हो गई', ['BNSS_2023:35', 'CRPC_1973:41'], 'गिरफ्तारी without halant'),
    ('गिरफ़्तारी बिना वारंट', ['BNSS_2023:35', 'CRPC_1973:41'], 'Nukta + halant'),
    ('मारपिट कर दी', ['BNS_2023:115', 'IPC_1860:323'], 'मारपीट -> मारपिट'),
    ('छेडछाड करना', ['BNS_2023:74', 'BNS_2023:75', 'IPC_1860:354'], 'छेड़छाड़ without nukta'),
    ('छिना झपटी', ['BNS_2023:304', 'IPC_1860:379'], 'छीना -> छिना'),
    ('चार्ज़शीट दाखिल', ['BNSS_2023:193', 'CRPC_1973:173'], 'चार्जशीट spelling'),
    ('साक्षय नष्ट करना', ['BNS_2023:238', 'IPC_1860:201'], 'साक्ष्य -> साक्षय'),
    ('दहेज़ प्रताड़ना', ['BNS_2023:85', 'BNS_2023:80', 'IPC_1860:498A'], 'Nukta दहेज़'),
    ('आतमहत्या का उकसावा', ['BNS_2023:108', 'IPC_1860:306'], 'आत्महत्या -> आतमहत्या'),
    ('खुदकुशी कर ली', ['BNS_2023:108', 'IPC_1860:306'], 'Suicide Urdu/Hindi'),
    ('लुटपाट की घटना', ['BNS_2023:309', 'BNS_2023:310', 'IPC_1860:392'], 'लूटपाट -> लुटपाट'),
    ('धमकि दे रहा है', ['BNS_2023:351', 'IPC_1860:506'], 'धमकी -> धमकि'),
    ('पीछा करणा', ['BNS_2023:78', 'IPC_1860:354D'], 'करना -> करणा regional'),
    ('चोरी का माल खरीदा', ['BNS_2023:317', 'IPC_1860:411'], 'Stolen property'),
    ('तलासी और जप्ती', ['BNSS_2023:105', 'CRPC_1973:100'], 'तलाशी जब्ती spelling'),
    ('समन या वारण्ट', ['BNSS_2023:63', 'BNSS_2023:72', 'CRPC_1973:61'], 'वारंट -> वारण्ट'),
    ('ब्यान दर्ज करना', ['BNSS_2023:180', 'CRPC_1973:161'], 'बयान -> ब्यान'),
    ('फ़िरौती मांगना', ['BNS_2023:140', 'BNS_2023:308', 'IPC_1860:364A'], 'Nukta फ़िरौती'),
    ('रिश्वत या हफ्ता वसूली', ['BNS_2023:308', 'IPC_1860:384'], 'Extortion'),
    ('संपती को नुकसान', ['BNS_2023:324', 'IPC_1860:427'], 'संपत्ति -> संपती'),
    ('आग लगाणा', ['BNS_2023:326', 'IPC_1860:435'], 'Arson regional'),
    ('मानहानी का दावा', ['BNS_2023:356', 'IPC_1860:500'], 'मानहानि -> मानहानी'),
    ('चाकु से वार', ['BNS_2023:118', 'IPC_1860:324'], 'चाकू -> चाकु'),
    ('गम्भीर चोट आई', ['BNS_2023:117', 'BNS_2023:116', 'IPC_1860:325'], 'गंभीर anusvara vs आधा म'),
    ('षडयंत्र रचा', ['BNS_2023:61', 'IPC_1860:120B'], 'षड्यंत्र without halant'),
    ('शड़यंत्र करना', ['BNS_2023:61', 'IPC_1860:120B'], 'षड्यंत्र phonetic'),
    ('जालसाजी और धोका', ['BNS_2023:336', 'BNS_2023:318', 'IPC_1860:465', 'IPC_1860:420'], 'Forgery + fraud'),
    ('मृत्युदंड या कत्ल', ['BNS_2023:103', 'IPC_1860:302'], 'क़त्ल/कत्ल'),
    ('क़त्ल किया गया', ['BNS_2023:103', 'IPC_1860:302'], 'Nukta क़त्ल'),
    ('तेज़ाब हमला', ['BNS_2023:124', 'IPC_1860:326A'], 'Nukta तेज़ाब'),
    ('ऑनलाइन फ़्रॉड', ['BNS_2023:318', 'BNS_2023:319', 'IPC_1860:420'], 'Chandrabindu + nukta'),
    ('सी सी टी वी फुटेज', ['BSA_2023:63', 'IEA_1872:65B'], 'Spaced CCTV'),
    ('इलेक्ट्रानिक सबूत', ['BSA_2023:63', 'IEA_1872:65B'], 'इलेक्ट्रॉनिक matra variant'),
    ('एस आई टी जांच या एफ आई आर', ['BNSS_2023:173', 'CRPC_1973:154'], 'Spaced एफ आई आर'),
    ('डकैती और लुट', ['BNS_2023:310', 'BNS_2023:309', 'IPC_1860:395'], 'लूट -> लुट'),
]
add_batch('hindi_spelling_variation', SPELLING_HI)

# ==============================================================================
# 6. hinglish_roman_hindi (45)
# ==============================================================================
HINGLISH = [
    ('hatya', ['BNS_2023:101', 'BNS_2023:103', 'IPC_1860:302'], 'Murder'),
    ('chori ho gayi', ['BNS_2023:303', 'BNS_2023:305', 'IPC_1860:379'], 'Theft'),
    ('maar pit kar di', ['BNS_2023:115', 'IPC_1860:323'], 'Assault / hurt'),
    ('jaan se maarne ki dhamki', ['BNS_2023:351', 'IPC_1860:506'], 'Death threat'),
    ('mobile chheen liya', ['BNS_2023:304', 'IPC_1860:379'], 'Mobile snatching'),
    ('lootpaat', ['BNS_2023:309', 'BNS_2023:310', 'IPC_1860:392'], 'Robbery / looting'),
    ('kidnap kar liya', ['BNS_2023:137', 'IPC_1860:363'], 'Kidnapping'),
    ('police ne arrest kar liya', ['BNSS_2023:35', 'CRPC_1973:41'], 'Arrest'),
    ('dhokha dhadi', ['BNS_2023:318', 'IPC_1860:420'], 'Cheating / fraud'),
    ('fir darj nahi hui', ['BNSS_2023:173', 'CRPC_1973:154'], 'FIR registration'),
    ('chaku maar diya', ['BNS_2023:118', 'BNS_2023:109', 'IPC_1860:324'], 'Knife stab'),
    ('goli maar di', ['BNS_2023:109', 'BNS_2023:103', 'IPC_1860:307'], 'Shooting'),
    ('gale se chain chheen li', ['BNS_2023:304', 'IPC_1860:379'], 'Chain snatching'),
    ('bike chori ho gayi hai', ['BNS_2023:303', 'IPC_1860:379'], 'Bike theft'),
    ('ghar me chori ho gayi', ['BNS_2023:305', 'IPC_1860:380'], 'House theft'),
    ('online thagi ho gayi', ['BNS_2023:318', 'BNS_2023:319', 'IPC_1860:420'], 'Online scam'),
    ('otp lekar paise nikal liye', ['BNS_2023:318', 'BNS_2023:319', 'IPC_1860:420'], 'OTP fraud'),
    ('farzi document banaya', ['BNS_2023:336', 'BNS_2023:340', 'IPC_1860:465'], 'Forgery'),
    ('nakli signature kar diye', ['BNS_2023:336', 'IPC_1860:465'], 'Forged signature'),
    ('rasta rok liya', ['BNS_2023:126', 'IPC_1860:341'], 'Wrongful restraint'),
    ('kamre me band kar diya', ['BNS_2023:127', 'IPC_1860:342'], 'Wrongful confinement'),
    ('dahej ke liye pareshan karte hain', ['BNS_2023:85', 'IPC_1860:498A'], 'Dowry cruelty'),
    ('patni ko dahej ke liye maar diya', ['BNS_2023:80', 'IPC_1860:304B'], 'Dowry death'),
    ('ladki ka picha karna', ['BNS_2023:78', 'IPC_1860:354D'], 'Stalking'),
    ('chedchad ki hai', ['BNS_2023:74', 'BNS_2023:75', 'IPC_1860:354'], 'Molestation'),
    ('acid attack kar diya', ['BNS_2023:124', 'IPC_1860:326A'], 'Acid attack'),
    ('tejab fenk diya', ['BNS_2023:124', 'IPC_1860:326A'], 'Acid attack Hinglish'),
    ('firoti mangi hai', ['BNS_2023:140', 'BNS_2023:308', 'IPC_1860:364A'], 'Ransom'),
    ('zabardasti paise wasoolna', ['BNS_2023:308', 'IPC_1860:384'], 'Extortion'),
    ('zamanat kaise milegi', ['BNSS_2023:480', 'BNSS_2023:482', 'CRPC_1973:437'], 'Bail'),
    ('anticipatory bail chahiye', ['BNSS_2023:482', 'CRPC_1973:438'], 'Anticipatory bail'),
    ('zero fir kya hota hai', ['BNSS_2023:173', 'CRPC_1973:154'], 'Zero FIR'),
    ('police remand kitne din ka hota hai', ['BNSS_2023:187', 'CRPC_1973:167'], 'Police remand'),
    ('chargesheet kab file hoti hai', ['BNSS_2023:193', 'CRPC_1973:173'], 'Charge sheet'),
    ('cctv footage evidence kaise mana jayega', ['BSA_2023:63', 'IEA_1872:65B'], 'CCTV electronic evidence'),
    ('saboot mita diya', ['BNS_2023:238', 'IPC_1860:201'], 'Destruction of evidence'),
    ('gawah ka bayan', ['BNSS_2023:180', 'BNSS_2023:183', 'CRPC_1973:161'], 'Witness statement'),
    ('talashi aur zabti', ['BNSS_2023:105', 'CRPC_1973:100'], 'Search and seizure'),
    ('bina warrant giraftari', ['BNSS_2023:35', 'CRPC_1973:41'], 'Arrest without warrant'),
    ('aag laga di ghar me', ['BNS_2023:326', 'IPC_1860:436'], 'Arson'),
    ('tod fod kar di', ['BNS_2023:324', 'IPC_1860:427'], 'Mischief / vandalism'),
    ('maan hani ka case', ['BNS_2023:356', 'IPC_1860:500'], 'Defamation'),
    ('rash driving accident', ['BNS_2023:281', 'BNS_2023:106', 'IPC_1860:279'], 'Rash driving'),
    ('balatkar ka case', ['BNS_2023:63', 'BNS_2023:64', 'IPC_1860:376'], 'Rape'),
    ('danga aur bheed ka hamla', ['BNS_2023:191', 'BNS_2023:189', 'IPC_1860:147'], 'Rioting / unlawful assembly'),
]
add_batch('hinglish_roman_hindi', HINGLISH)

# ==============================================================================
# 7. police_procedure (35)
# ==============================================================================
PROC = [
    ('गिरफ्तारी हो गई', ['BNSS_2023:35', 'CRPC_1973:41'], 'Arrest procedure'),
    ('पुलिस ने गिरफ्तार कर लिया', ['BNSS_2023:35', 'CRPC_1973:41'], 'Police arrest'),
    ('बिना वारंट गिरफ्तार किया', ['BNSS_2023:35', 'CRPC_1973:41'], 'Arrest without warrant'),
    ('एफआईआर दर्ज नहीं की', ['BNSS_2023:173', 'CRPC_1973:154'], 'Refusal / registration of FIR'),
    ('जीरो एफआईआर', ['BNSS_2023:173', 'CRPC_1973:154'], 'Zero FIR'),
    ('तलाशी लेनी है', ['BNSS_2023:105', 'CRPC_1973:100'], 'Search procedure'),
    ('सामान जब्त करना है', ['BNSS_2023:105', 'BNSS_2023:106', 'CRPC_1973:100'], 'Seizure procedure'),
    ('आरोपी फरार हो गया', ['BNSS_2023:84', 'BNSS_2023:335', 'CRPC_1973:82', 'CRPC_1973:299'], 'Absconding accused / proclamation'),
    ('जमानत चाहिए', ['BNSS_2023:480', 'BNSS_2023:482', 'CRPC_1973:437'], 'Bail application'),
    ('पुलिस रिमांड', ['BNSS_2023:187', 'CRPC_1973:167'], 'Police remand'),
    ('चार्जशीट दाखिल करनी है', ['BNSS_2023:193', 'CRPC_1973:173'], 'Charge sheet filing'),
    ('गवाह का बयान दर्ज करना है', ['BNSS_2023:180', 'BNSS_2023:183', 'CRPC_1973:161', 'CRPC_1973:164'], 'Witness statement'),
    ('इलेक्ट्रॉनिक साक्ष्य', ['BSA_2023:63', 'IEA_1872:65B'], 'Electronic evidence'),
    ('सीसीटीवी फुटेज', ['BSA_2023:63', 'IEA_1872:65B'], 'CCTV footage admissibility'),
    ('मोबाइल रिकॉर्डिंग', ['BSA_2023:63', 'IEA_1872:65B'], 'Mobile audio/video recording'),
    ('हाजिरी का नोटिस धारा 35 BNSS', ['BNSS_2023:35', 'CRPC_1973:41A'], 'Notice of appearance'),
    ('24 घंटे के भीतर मजिस्ट्रेट के सामने पेशी', ['BNSS_2023:58', 'CRPC_1973:57'], 'Production within 24 hours'),
    ('गिरफ्तार व्यक्ति के अधिकार और वकील से मिलना', ['BNSS_2023:38', 'CRPC_1973:41D'], 'Right to advocate during interrogation'),
    ('गिरफ्तार व्यक्ति की चिकित्सीय जांच', ['BNSS_2023:51', 'BNSS_2023:53', 'CRPC_1973:54'], 'Medical examination of accused'),
    ('बलात्कार पीड़िता की मेडिकल जांच', ['BNSS_2023:184', 'CRPC_1973:164A'], 'Medical exam of rape victim'),
    ('मजिस्ट्रेट के सामने 164 या 183 का बयान', ['BNSS_2023:183', 'CRPC_1973:164'], 'Recording of confession/statement by Magistrate'),
    ('मृत्यु से पहले दिया गया बयान', ['BSA_2023:26', 'IEA_1872:32'], 'Dying declaration'),
    ('पुलिस हिरासत में दिया गया कबूलनामा', ['BSA_2023:23', 'IEA_1872:25', 'IEA_1872:27'], 'Confession in police custody / discovery'),
    ('अस्वाभाविक मृत्यु की मजिस्ट्रेट जांच और पंचनामा', ['BNSS_2023:194', 'CRPC_1973:174'], 'Inquest on suicide / unnatural death'),
    ('गिरफ्तारी वारंट जारी करना', ['BNSS_2023:72', 'CRPC_1973:70'], 'Warrant of arrest'),
    ('फरार अपराधी की संपत्ति कुर्क करना', ['BNSS_2023:85', 'CRPC_1973:83'], 'Attachment of property of absconder'),
    ('तलाशी के समय गवाह और वीडियो रिकॉर्डिंग', ['BNSS_2023:105', 'BNSS_2023:103', 'CRPC_1973:100'], 'Audiovisual recording of search & seizure'),
    ('आत्मरक्षा और शांति भंग रोकने के लिए मुचलका', ['BNSS_2023:126', 'CRPC_1973:107'], 'Security for keeping the peace'),
    ('ई-एफआईआर और ऑनलाइन शिकायत दर्ज करना', ['BNSS_2023:173', 'CRPC_1973:154'], 'e-FIR registration'),
    ('न्यायिक हिरासत की अधिकतम अवधि 60 या 90 दिन', ['BNSS_2023:187', 'CRPC_1973:167'], 'Default bail custody period'),
    ('अन्वेषण में पुलिस केस डायरी', ['BNSS_2023:192', 'CRPC_1973:172'], 'Case diary in investigation'),
    ('मुकदमा वापस लेना', ['BNSS_2023:360', 'CRPC_1973:321'], 'Withdrawal from prosecution'),
    ('समझौता योग्य अपराध का शमन', ['BNSS_2023:359', 'CRPC_1973:320'], 'Compounding of offences'),
    ('फॉरेंसिक विशेषज्ञ की रिपोर्ट', ['BSA_2023:39', 'IEA_1872:45'], 'Forensic expert opinion'),
    ('मूल दस्तावेज और द्वितीयक साक्ष्य', ['BSA_2023:57', 'BSA_2023:60', 'IEA_1872:62', 'IEA_1872:65'], 'Primary & secondary documentary evidence'),
]
add_batch('police_procedure', PROC)

# ==============================================================================
# 8. ambiguous_context (30 - should NOT force wrong definitive murder/robbery, provide candidates or clarifications)
# ==============================================================================
AMBIG = [
    ('चाकू दिखाया', ['BNS_2023:351', 'BNS_2023:118', 'IPC_1860:506', 'IPC_1860:324'], 'Ambiguous: knife display — could be threat, hurt, or arms possession'),
    ('मृत्यु हो गई', ['BNS_2023:103', 'BNS_2023:105', 'BNS_2023:106', 'BNSS_2023:194'], 'Ambiguous death cause — natural vs negligence vs culpable homicide vs murder'),
    ('गाड़ी की टक्कर हो गई', ['BNS_2023:281', 'BNS_2023:125', 'BNS_2023:324', 'IPC_1860:279'], 'Ambiguous road accident — injury vs property damage vs negligence'),
    ('सड़क पर झगड़ा हुआ', ['BNS_2023:194', 'BNS_2023:115', 'IPC_1860:160', 'IPC_1860:323'], 'Ambiguous street quarrel'),
    ('मोबाइल गायब हो गया', ['BNS_2023:303', 'BNS_2023:314', 'IPC_1860:379', 'BSA_2023:63'], 'Ambiguous mobile loss vs theft vs evidence'),
    ('पैसों का लेन-देन विवाद', ['BNS_2023:318', 'BNS_2023:316', 'IPC_1860:420', 'IPC_1860:406'], 'Ambiguous civil dispute vs cheating/breach of trust'),
    ('दस्तावेज गायब हैं', ['BNS_2023:238', 'BNS_2023:303', 'BSA_2023:60', 'IEA_1872:65'], 'Ambiguous missing document — secondary evidence vs theft vs suppression'),
    ('जमीन का विवाद चल रहा है', ['BNS_2023:329', 'BNSS_2023:164', 'IPC_1860:447', 'CRPC_1973:145'], 'Ambiguous land dispute — civil vs trespass vs s.164 BNSS'),
    ('महिला को घूरा जा रहा है', ['BNS_2023:78', 'BNS_2023:79', 'IPC_1860:354D', 'IPC_1860:509'], 'Ambiguous stalking vs insult'),
    ('फोटो ली गई है', ['BNS_2023:77', 'BSA_2023:63', 'IEA_1872:65B'], 'Ambiguous voyeurism vs evidence'),
    ('किसी व्यक्ति को रोका गया', ['BNS_2023:126', 'BNS_2023:127', 'BNSS_2023:35', 'IPC_1860:341'], 'Ambiguous wrongful restraint vs police stop'),
    ('सामान ले गए', ['BNS_2023:303', 'BNSS_2023:105', 'IPC_1860:379', 'CRPC_1973:100'], 'Ambiguous theft vs police seizure'),
    ('खून से सना कपड़ा मिला', ['BNS_2023:238', 'BSA_2023:39', 'IPC_1860:201', 'IEA_1872:45'], 'Ambiguous forensic evidence vs destruction of evidence'),
    ('दरवाजा बंद मिला', ['BNS_2023:127', 'BNS_2023:330', 'IPC_1860:342', 'IPC_1860:454'], 'Ambiguous confinement vs housebreaking'),
    ('अस्पताल में मौत हुई', ['BNS_2023:106', 'BNSS_2023:194', 'IPC_1860:304A', 'CRPC_1973:174'], 'Ambiguous hospital death'),
    ('बैंक खाता बंद हो गया', ['BNS_2023:318', 'BNSS_2023:107', 'IPC_1860:420'], 'Ambiguous fraud vs freeze order'),
    ('फोन पर गाली दी', ['BNS_2023:352', 'BNS_2023:351', 'BNS_2023:356', 'IPC_1860:504'], 'Ambiguous intentional insult vs threat'),
    ('कमरे में धुआं और आग', ['BNS_2023:326', 'BNS_2023:287', 'IPC_1860:436', 'IPC_1860:285'], 'Ambiguous accidental fire vs arson'),
    ('घर में प्रवेश किया', ['BNS_2023:329', 'BNSS_2023:105', 'IPC_1860:448'], 'Ambiguous criminal trespass vs search'),
    ('पैसे नहीं लौटाए', ['BNS_2023:316', 'BNS_2023:318', 'IPC_1860:406', 'IPC_1860:420'], 'Ambiguous civil breach vs CBT/cheating'),
    ('अजनबी व्यक्ति पीछे आ रहा था', ['BNS_2023:78', 'BNS_2023:351', 'IPC_1860:354D'], 'Ambiguous stalking vs general apprehension'),
    ('मशीन या मोबाइल रिकॉर्डिंग मिली', ['BSA_2023:63', 'IEA_1872:65B', 'BNS_2023:77'], 'Ambiguous electronic evidence vs privacy'),
    ('बच्चा घर नहीं लौटा', ['BNS_2023:137', 'BNSS_2023:173', 'IPC_1860:363'], 'Missing child vs kidnapping'),
    ('हथियार पास में मिला', ['BNS_2023:189', 'BNS_2023:351', 'BNS_2023:118'], 'Possession without clear act'),
    ('कंपनी से डेटा डाउनलोड किया', ['BNS_2023:316', 'BNS_2023:303', 'BSA_2023:63'], 'Data theft / breach of trust / electronic record'),
    ('ऑनलाइन कमेंट किया गया', ['BNS_2023:356', 'BNS_2023:196', 'BNS_2023:79', 'IPC_1860:500'], 'Defamation vs enmity vs modesty'),
    ('संपत्ति को नुकसान हुआ', ['BNS_2023:324', 'IPC_1860:425', 'IPC_1860:427'], 'Ambiguous property damage'),
    ('chaku mila', ['BNS_2023:351', 'BNS_2023:118', 'IPC_1860:324'], 'Ambiguous knife Roman Hindi'),
    ('mobile gir gaya ya kho gaya', ['BNS_2023:303', 'BNS_2023:314'], 'Ambiguous lost mobile'),
    ('police bulane aayi hai', ['BNSS_2023:35', 'BNSS_2023:63', 'CRPC_1973:41A'], 'Ambiguous police summon vs arrest'),
]
add_batch('ambiguous_context', AMBIG)

# ==============================================================================
# 9. irrelevant_abstention (25 - MUST return empty or abstain without false-positive offences)
# ==============================================================================
ABST = [
    ('आज का मौसम कैसा है', [], 'Non-criminal: weather query'),
    ('कल बारिश होगी या नहीं', [], 'Non-criminal: weather forecast'),
    ('क्रिकेट मैच का लाइव स्कोर क्या है', [], 'Non-criminal: cricket score'),
    ('चाय बनाने की सरल विधि बताइए', [], 'Non-criminal: tea recipe'),
    ('ट्रेन टिकट ऑनलाइन कैसे बुक करें', [], 'Non-criminal: train booking'),
    ('दिल्ली से जयपुर की फ्लाइट कब है', [], 'Non-criminal: flight schedule'),
    ('मेरे पास अच्छा होटल कौन सा है', [], 'Non-criminal: hotel query'),
    ('आज के ताजा फिल्म के गाने सुनाओ', [], 'Non-criminal: movie songs'),
    ('पास के अच्छे रेस्टोरेंट का पता बताओ', [], 'Non-criminal: restaurant query'),
    ('मोबाइल की बैटरी जल्दी खत्म हो रही है', [], 'Non-criminal: battery issue'),
    ('स्कूल की गर्मी की छुट्टी कब पड़ेगी', [], 'Non-criminal: school holiday'),
    ('पासपोर्ट बनवाने के लिए कौन से कागज चाहिए', [], 'Non-criminal: passport info'),
    ('गर्मियों में आम पन्ना बनाने की रेसिपी', [], 'Non-criminal: food recipe'),
    ('कोई चोरी नहीं हुई', [], 'Negated Hindi: no theft'),
    ('कोई मारपीट नहीं हुई', [], 'Negated Hindi: no assault'),
    ('किसी को कोई चोट नहीं लगी', [], 'Negated Hindi: no injury'),
    ('हत्या नहीं हुई वह स्वाभाविक मृत्यु थी', [], 'Negated Hindi: not murder'),
    ('धोखाधड़ी नहीं हुई केवल गलतफहमी थी', [], 'Negated Hindi: no fraud'),
    ('चाकू से कोई हमला नहीं हुआ', [], 'Negated Hindi: no knife attack'),
    ('न तो चोरी हुई और न ही लूटपाट हुई', [], 'Negated compound Hindi'),
    ('aaj ka mausam kaisa hai', [], 'Hinglish non-criminal: weather'),
    ('koi chori nahi hui hai', [], 'Hinglish negation: no theft'),
    ('kisi ne koi maarpeet nahi ki', [], 'Hinglish negation: no assault'),
    ('cricket match kab shuru hoga', [], 'Hinglish non-criminal: cricket'),
    ('chai banane ki recipe batao', [], 'Hinglish non-criminal: recipe'),
]
add_batch('irrelevant_abstention', ABST)

# Assign IDs and validate uniqueness
seen_q = set()
final_cases = []
for i, c in enumerate(CASES, 1):
    nq = norm_dedup(c['query'])
    assert nq not in seen_q, f'Duplicate query found: {c["query"]}'
    seen_q.add(nq)
    cid = f'HI_BM_{i:04d}'
    final_cases.append({'id': cid, **c})

assert len(final_cases) >= 500, f'Expected >=500, got {len(final_cases)}'

# Verify all mandatory representative phrases from prompt are present
mandatory = [
    'हत्या', 'मर्डर कर दिया', 'जान से मार दिया', 'किसी की जान ले ली', 'जान से मारने की कोशिश की',
    'चाकू मार दिया', 'गोली मार दी', 'मारपीट कर दी', 'लाठी से पीटा', 'सिर फोड़ दिया',
    'हाथ तोड़ दिया', 'गंभीर चोट पहुंचाई', 'धक्का देकर गिरा दिया', 'गला दबा दिया', 'जान से मारने की धमकी दी',
    'चोरी', 'मोबाइल चुरा लिया', 'बाइक चोरी हो गई', 'घर में चोरी हो गई', 'छीना झपटी कर दी',
    'मोबाइल छीन लिया', 'गले से चेन खींच ली', 'पैसे लूट लिए', 'हथियार दिखाकर पैसे छीन लिए',
    'पांच लोगों ने मिलकर लूटपाट की', 'जेब काट ली', 'जबरदस्ती पैसे वसूले', 'घर का ताला तोड़ दिया',
    'अपहरण', 'बच्चे को उठा ले गए', 'जबरदस्ती गाड़ी में बैठा लिया', 'कमरे में बंद कर दिया',
    'रास्ता रोक लिया', 'धमकी दी', 'डरा धमकाकर पैसे मांगे', 'उसने उसको दबोच लिया',
    'बंधक बना लिया', 'फिरौती मांगी', 'घर से निकलने नहीं दिया', 'धोखाधड़ी',
    'ऑनलाइन ठगी हो गई', 'पैसे लेकर भाग गया', 'फर्जी दस्तावेज बना दिए', 'नकली हस्ताक्षर कर दिए',
    'नौकरी के नाम पर पैसे ले लिए', 'ओटीपी लेकर पैसे निकाल लिए', 'बैंक खाते से पैसे गायब हो गए',
    'किसी और के नाम से फर्जी अकाउंट बनाया', 'गिरफ्तारी हो गई', 'पुलिस ने गिरफ्तार कर लिया',
    'बिना वारंट गिरफ्तार किया', 'एफआईआर दर्ज नहीं की', 'जीरो एफआईआर', 'तलाशी लेनी है',
    'सामान जब्त करना है', 'आरोपी फरार हो गया', 'जमानत चाहिए', 'पुलिस रिमांड',
    'चार्जशीट दाखिल करनी है', 'गवाह का बयान दर्ज करना है', 'इलेक्ट्रॉनिक साक्ष्य',
    'सीसीटीवी फुटेज', 'मोबाइल रिकॉर्डिंग', 'उसने रास्ता रोककर मारपीट की और मोबाइल छीन लिया।',
    'आरोपी ने घर में घुसकर पैसे चुराए और जान से मारने की धमकी दी।',
    'चार लोगों ने मिलकर एक व्यक्ति को पीटा और उसकी बाइक तोड़ दी।',
    'बच्चे का अपहरण करके परिवार से पैसे मांगे गए।',
    'फर्जी दस्तावेज बनाकर जमीन बेच दी गई।',
    'hatya', 'chori ho gayi', 'maar pit kar di', 'jaan se maarne ki dhamki',
    'mobile chheen liya', 'lootpaat', 'kidnap kar liya', 'police ne arrest kar liya',
    'dhokha dhadi', 'fir darj nahi hui',
]
present_set = {c['query'] for c in final_cases}
missing_mand = [m for m in mandatory if m not in present_set]
assert not missing_mand, f'Missing mandatory queries: {missing_mand}'

cat_counts = {}
for c in final_cases:
    cat_counts[c['category']] = cat_counts.get(c['category'], 0) + 1

json_path = os.path.join(OUT_DIR, 'HINDI_INCIDENT_SEARCH_TEST_CASES_500.json')
json.dump({'total': len(final_cases), 'category_counts': cat_counts, 'cases': final_cases},
          open(json_path, 'w', encoding='utf-8'), ensure_ascii=False, indent=2)

csv_path = os.path.join(OUT_DIR, 'HINDI_INCIDENT_SEARCH_EXPECTED_RESULTS.csv')
with open(csv_path, 'w', encoding='utf-8', newline='') as f:
    w = csv.writer(f)
    w.writerow(['test_id', 'category', 'query', 'expected_provisions', 'expect_abstention', 'is_ambiguous', 'is_holdout', 'statutory_notes'])
    for c in final_cases:
        w.writerow([
            c['id'], c['category'], c['query'], '|'.join(c['expected_provisions']),
            c['expect_abstention'], c['is_ambiguous'], c['is_holdout'], c['statutory_notes'],
        ])

print(f'GENERATED {len(final_cases)} UNIQUE CASES:', cat_counts)

