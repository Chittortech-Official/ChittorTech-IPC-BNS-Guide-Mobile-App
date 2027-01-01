import '../../core/l10n/app_strings.dart';

/// Bilingual heritage gallery entry bundled strictly from `site/app/gallery/gallery-items.js`.
class HeritageGalleryEntry {
  const HeritageGalleryEntry({
    required this.id,
    required this.assetPath,
    required this.width,
    required this.height,
    required this.nameEn,
    required this.nameHi,
    required this.placeEn,
    required this.placeHi,
    required this.datesEn,
    required this.datesHi,
    required this.introEn,
    required this.introHi,
    required this.significanceEn,
    required this.significanceHi,
    required this.sourceLabelEn,
    required this.sourceLabelHi,
    required this.sourceUrl,
    required this.altEn,
    required this.altHi,
  });

  final String id;
  final String assetPath;
  final int width;
  final int height;
  final String nameEn;
  final String nameHi;
  final String placeEn;
  final String placeHi;
  final String datesEn;
  final String datesHi;
  final String introEn;
  final String introHi;
  final String significanceEn;
  final String significanceHi;
  final String sourceLabelEn;
  final String sourceLabelHi;
  final String sourceUrl;
  final String altEn;
  final String altHi;

  String name(AppLanguage lang) => lang == AppLanguage.hi ? nameHi : nameEn;
  String place(AppLanguage lang) => lang == AppLanguage.hi ? placeHi : placeEn;
  String dates(AppLanguage lang) => lang == AppLanguage.hi ? datesHi : datesEn;
  String intro(AppLanguage lang) => lang == AppLanguage.hi ? introHi : introEn;
  String significance(AppLanguage lang) =>
      lang == AppLanguage.hi ? significanceHi : significanceEn;
  String sourceLabel(AppLanguage lang) =>
      lang == AppLanguage.hi ? sourceLabelHi : sourceLabelEn;
  String semanticAlt(AppLanguage lang) => lang == AppLanguage.hi ? altHi : altEn;
}

/// All eight heritage artworks in the exact order published on `nyayasetu.chittortech.in/gallery`.
const List<HeritageGalleryEntry> heritageGalleryEntries = [
  HeritageGalleryEntry(
    id: 'supreme-court-original',
    assetPath: 'assets/gallery/01_supreme_court_original_gallery.webp',
    width: 1344,
    height: 756,
    nameEn: 'Supreme Court of India — Original Illustration',
    nameHi: 'भारत का सर्वोच्च न्यायालय — मूल चित्रण',
    placeEn: 'New Delhi, NCT of Delhi',
    placeHi: 'नई दिल्ली, राष्ट्रीय राजधानी क्षेत्र दिल्ली',
    datesEn: 'Inaugurated 28 January 1950 · Present Tilak Marg Campus 1958',
    datesHi: 'उद्घाटन 28 जनवरी 1950 · वर्तमान तिलक मार्ग परिसर 1958',
    introEn:
        'Established upon the commencement of the Constitution, the Supreme Court initially sat in the Chamber of Princes of Parliament House before moving in 1958 to its Indo-British sandstone complex designed by Ganesh Bhikaji Deolalikar.',
    introHi:
        'संविधान लागू होने पर स्थापित सर्वोच्च न्यायालय ने 1958 में गणेश भीकाजी देवलालीकर द्वारा डिज़ाइन किए गए वर्तमान तिलक मार्ग परिसर में स्थानांतरित होने से पूर्व पुराने संसद भवन के चैंबर ऑफ प्रिंसेस में कार्य प्रारंभ किया।',
    significanceEn:
        'Apex constitutional court of the Republic of India under Articles 124–147, guardian of fundamental rights (Article 32) and final interpreter of Union, State, and criminal laws.',
    significanceHi:
        'संविधान के अनुच्छेद 124–147 के अंतर्गत भारत का सर्वोच्च संवैधानिक न्यायालय, मौलिक अधिकारों (अनुच्छेद 32) का संरक्षक तथा केंद्रीय, राज्य और आपराधिक कानूनों का अंतिम व्याख्याता।',
    sourceLabelEn: 'Supreme Court of India',
    sourceLabelHi: 'भारत का सर्वोच्च न्यायालय',
    sourceUrl: 'https://www.sci.gov.in/',
    altEn:
        'Hand-etched pen-and-ink and watercolor architectural illustration of the Supreme Court of India facade and central dome by ChittorTech AI & Creative Team',
    altHi:
        'चित्तौड़टेक AI एवं रचनात्मक टीम द्वारा भारत के सर्वोच्च न्यायालय के मुख्य गुंबद और स्तंभों का पेन-एंड-इंक और जलरंग कलात्मक चित्रण',
  ),
  HeritageGalleryEntry(
    id: 'supreme-court-perspective',
    assetPath: 'assets/gallery/02_supreme_court_majestic_perspective.webp',
    width: 1344,
    height: 756,
    nameEn: 'Supreme Court of India — Forecourt Perspective',
    nameHi: 'भारत का सर्वोच्च न्यायालय — प्रांगण परिप्रेक्ष्य',
    placeEn: 'New Delhi, NCT of Delhi',
    placeHi: 'नई दिल्ली, राष्ट्रीय राजधानी क्षेत्र दिल्ली',
    datesEn:
        'Constitutional Seat Established 26 January 1950 · Indo-British Wing Architecture 1958',
    datesHi: 'संवैधानिक स्थापना 26 जनवरी 1950 · प्रांगण व स्तंभ वास्तुकला 1958',
    introEn:
        'A sweeping forecourt perspective emphasizing the semi-circular Dholpur red and cream sandstone colonnade, twin chhatri pavilions, and soaring central dome overlooking formal ceremonial lawns.',
    introHi:
        'धौलपुर के लाल और क्रीम बलुआ पत्थर से निर्मित अर्ध-वृत्ताकार स्तंभ-दीर्घा, जुड़वाँ छतरियों और केंद्रीय गुंबद को दर्शाता प्रांगण का व्यापक वास्तुकला परिप्रेक्ष्य।',
    significanceEn:
        'Under Article 141 of the Constitution, law declared by the Supreme Court is binding on all courts across the territory of India, ensuring nationwide uniformity in statutory and criminal jurisprudence.',
    significanceHi:
        'संविधान के अनुच्छेद 141 के तहत सर्वोच्च न्यायालय द्वारा घोषित विधि भारत के समस्त न्यायालयों पर बाध्यकारी है, जो पूरे देश में दंड व वैधानिक न्यायशास्त्र की एकरूपता सुनिश्चित करती है।',
    sourceLabelEn: 'Supreme Court of India',
    sourceLabelHi: 'भारत का सर्वोच्च न्यायालय',
    sourceUrl: 'https://www.sci.gov.in/',
    altEn:
        'Architectural watercolor illustration of the Supreme Court of India curved colonnade and forecourt lawns by ChittorTech AI & Creative Team',
    altHi:
        'चित्तौड़टेक AI एवं रचनात्मक टीम द्वारा सर्वोच्च न्यायालय के घुमावदार स्तंभों और हरे प्रांगण का वास्तुकला जलरंग चित्रण',
  ),
  HeritageGalleryEntry(
    id: 'constitution-manuscript',
    assetPath: 'assets/gallery/06_constitution_of_india_manuscript.webp',
    width: 1344,
    height: 756,
    nameEn: 'Constitution of India — Original Handwritten Manuscript',
    nameHi: 'भारत का संविधान — मूल हस्तलिखित पांडुलिपि',
    placeEn: 'Parliament Library, New Delhi',
    placeHi: 'संसद पुस्तकालय, नई दिल्ली',
    datesEn:
        'Adopted 26 November 1949 · Signed 24 January 1950 · Enforced 26 January 1950',
    datesHi:
        'अंगीकृत 26 नवंबर 1949 · हस्ताक्षरित 24 जनवरी 1950 · लागू 26 जनवरी 1950',
    introEn:
        'The original handwritten Constitution of India was calligraphed in flowing italic nib script by Prem Behari Narain Raizada and illuminated across its chapters by artists of Kala Bhavana, Santiniketan led by Nandalal Bose, including Beohar Rammanohar Sinha.',
    introHi:
        'भारत के मूल संविधान को प्रेम बिहारी नारायण रायज़ादा ने हस्तलिखित कैलीग्राफी में अंकित किया तथा शांतिनिकेतन के कला भवन के नंदलाल बोस व उनके सहयोगियों (बेओहर राममनोहर सिन्हा सहित) ने इसके अध्यायों को अलंकृत किया।',
    significanceEn:
        'The supreme law of India and living charter of parliamentary democracy, fundamental rights, separation of powers, and due process, preserved in an inert-gas conservation case in New Delhi.',
    significanceHi:
        'भारत का सर्वोच्च विधान और संसदीय लोकतंत्र, मौलिक अधिकारों, शक्तियों के पृथक्करण व विधि-सम्मत प्रक्रिया का आधार स्तंभ, जो नई दिल्ली में विशेष संरक्षण पात्र में सुरक्षित है।',
    sourceLabelEn: 'India Code — Constitutional Portal',
    sourceLabelHi: 'इंडिया कोड — संवैधानिक पोर्टल',
    sourceUrl: 'https://www.indiacode.nic.in/',
    altEn:
        'Editorial watercolor and ink illustration of the open illuminated handwritten manuscript of the Constitution of India by ChittorTech AI & Creative Team',
    altHi:
        'चित्तौड़टेक AI एवं रचनात्मक टीम द्वारा भारत के संविधान की अलंकृत हस्तलिखित पांडुलिपि का कलात्मक जलरंग और स्याही चित्रण',
  ),
  HeritageGalleryEntry(
    id: 'samvidhan-sadan',
    assetPath: 'assets/gallery/03_samvidhan_sadan_gallery.webp',
    width: 1344,
    height: 756,
    nameEn: 'Historic Parliament of India — Samvidhan Sadan',
    nameHi: 'ऐतिहासिक भारतीय संसद — संविधान सदन',
    placeEn: 'New Delhi, NCT of Delhi',
    placeHi: 'नई दिल्ली, राष्ट्रीय राजधानी क्षेत्र दिल्ली',
    datesEn: 'Inaugurated January 1927 · Constituent Assembly Sessions 1946–1950',
    datesHi: 'उद्घाटन जनवरी 1927 · संविधान सभा सत्र 1946–1950',
    introEn:
        'Designed by Edwin Lutyens and Herbert Baker with an iconic circular sandstone veranda supported by 144 fluted columns, this landmark housed India’s Constituent Assembly and served as Parliament until 2023, when it was named Samvidhan Sadan.',
    introHi:
        'एडविन लुटियंस और हर्बर्ट बेकर द्वारा परिकल्पित 144 स्तंभों वाले वृत्ताकार बलुआ पत्थर भवन में भारत की संविधान सभा की ऐतिहासिक बैठकें हुईं; 2023 से इसे “संविधान सदन” नाम दिया गया।',
    significanceEn:
        'Birthplace of the Constitution of India and cradle of seven decades of parliamentary legislation, including the Code of Criminal Procedure, 1973 and landmark statutory reforms.',
    significanceHi:
        'भारत के संविधान की जन्मस्थली और सात दशकों के संसदीय विधान का केंद्र, जहाँ दंड प्रक्रिया संहिता 1973 सहित अनेक ऐतिहासिक कानून पारित हुए।',
    sourceLabelEn: 'Parliament of India — Digital Sansad',
    sourceLabelHi: 'भारतीय संसद — डिजिटल संसद',
    sourceUrl: 'https://sansad.in/',
    altEn:
        'Etched ink and watercolor illustration of Samvidhan Sadan circular colonnaded historic Parliament House of India by ChittorTech AI & Creative Team',
    altHi:
        'चित्तौड़टेक AI एवं रचनात्मक टीम द्वारा संविधान सदन (ऐतिहासिक संसद भवन) के वृत्ताकार स्तंभों का कलात्मक चित्रण',
  ),
  HeritageGalleryEntry(
    id: 'new-parliament-india',
    assetPath: 'assets/gallery/05_new_parliament_of_india.webp',
    width: 1344,
    height: 756,
    nameEn: 'New Parliament of India (Sansad Bhavan)',
    nameHi: 'नया संसद भवन, भारत',
    placeEn: 'New Delhi, NCT of Delhi',
    placeHi: 'नई दिल्ली, राष्ट्रीय राजधानी क्षेत्र दिल्ली',
    datesEn: 'Inaugurated 28 May 2023 · Central Vista Civic Complex',
    datesHi: 'उद्घाटन 28 मई 2023 · सेंट्रल विस्टा परिसर',
    introEn:
        'Designed by architect Bimal Patel as a triangular Dholpur sandstone edifice featuring geometric stone jaali screens, expanded Lok Sabha and Rajya Sabha chambers, and a central Constitutional Hall.',
    introHi:
        'वास्तुकार बिमल पटेल द्वारा डिज़ाइन किया गया धौलपुर बलुआ पत्थर का त्रिभुजाकार संसद भवन, जिसमें विस्तृत लोकसभा व राज्यसभा कक्ष, पारंपरिक जाली शिल्प और संविधान कक्ष स्थित हैं।',
    significanceEn:
        'Legislative seat where Parliament enacted India’s 2023 criminal law reform triad — Bharatiya Nyaya Sanhita (BNS), Bharatiya Nagarik Suraksha Sanhita (BNSS), and Bharatiya Sakshya Adhiniyam (BSA).',
    significanceHi:
        'वह विधायी पीठ जहाँ संसद ने भारत के 2023 के तीनों नए आपराधिक कानून — भारतीय न्याय संहिता (BNS), भारतीय नागरिक सुरक्षा संहिता (BNSS) व भारतीय साक्ष्य अधिनियम (BSA) — पारित किए।',
    sourceLabelEn: 'Parliament of India — Digital Sansad',
    sourceLabelHi: 'भारतीय संसद — डिजिटल संसद',
    sourceUrl: 'https://sansad.in/',
    altEn:
        'Architectural pen-and-ink and watercolor illustration of the New Parliament of India triangular sandstone building by ChittorTech AI & Creative Team',
    altHi:
        'चित्तौड़टेक AI एवं रचनात्मक टीम द्वारा भारत के नए त्रिभुजाकार संसद भवन का पेन-एंड-इंक और जलरंग चित्रण',
  ),
  HeritageGalleryEntry(
    id: 'bombay-high-court',
    assetPath: 'assets/gallery/07_bombay_high_court_mumbai.webp',
    width: 1344,
    height: 756,
    nameEn: 'Bombay High Court',
    nameHi: 'बॉम्बे उच्च न्यायालय',
    placeEn: 'Mumbai, Maharashtra',
    placeHi: 'मुंबई, महाराष्ट्र',
    datesEn:
        'Established 14 August 1862 · Heritage Gothic Building Completed November 1878',
    datesHi:
        'स्थापना 14 अगस्त 1862 · ऐतिहासिक गोथिक भवन पूर्ण नवंबर 1878',
    introEn:
        'Chartered under the Indian High Courts Act, 1861 by Letters Patent issued in 1862, the Bombay High Court’s Venetian and Early English Gothic Revival edifice overlooking Oval Maidan was designed by Col. J. A. Fuller.',
    introHi:
        'भारतीय उच्च न्यायालय अधिनियम, 1861 के तहत 1862 के लेटर्स पेटेंट द्वारा स्थापित बॉम्बे उच्च न्यायालय का गोथिक रिवाइवल भवन कर्नल जे. ए. फुलर द्वारा डिज़ाइन किया गया।',
    significanceEn:
        'One of India’s oldest chartered High Courts, exercising jurisdiction across Maharashtra, Goa, and the Union Territory of Dadra & Nagar Haveli and Daman & Diu, with enduring commercial and constitutional jurisprudence.',
    significanceHi:
        'भारत के प्राचीनतम चार्टर्ड उच्च न्यायालयों में से एक, जिसका अधिकार क्षेत्र महाराष्ट्र, गोवा और दादरा एवं नगर हवेली तथा दमन एवं दीव तक विस्तृत है।',
    sourceLabelEn: 'High Court of Bombay',
    sourceLabelHi: 'बॉम्बे उच्च न्यायालय',
    sourceUrl: 'https://bombayhighcourt.gov.in/',
    altEn:
        'Detailed architectural watercolor illustration of Bombay High Court twin octagonal towers and Gothic arches by ChittorTech AI & Creative Team',
    altHi:
        'चित्तौड़टेक AI एवं रचनात्मक टीम द्वारा बॉम्बे उच्च न्यायालय के अष्टकोणीय शिखरों और गोथिक मेहराबों का वास्तुकला चित्रण',
  ),
  HeritageGalleryEntry(
    id: 'allahabad-high-court',
    assetPath: 'assets/gallery/08_allahabad_high_court_prayagraj.webp',
    width: 1344,
    height: 756,
    nameEn: 'Allahabad High Court',
    nameHi: 'इलाहाबाद उच्च न्यायालय',
    placeEn: 'Prayagraj, Uttar Pradesh',
    placeHi: 'प्रयागराज, उत्तर प्रदेश',
    datesEn:
        'Established 17 March 1866 (Agra) · Shifted to Allahabad 1869 · Permanent Building 1916',
    datesHi:
        'स्थापना 17 मार्च 1866 (आगरा) · 1869 में इलाहाबाद स्थानांतरित · वर्तमान भवन 1916',
    introEn:
        'Constituted as the High Court of Judicature for the North-Western Provinces in 1866 before relocating to Prayagraj in 1869, its symmetrical buff-stone colonnaded headquarters opened in November 1916.',
    introHi:
        '1866 में उत्तर-पश्चिमी प्रांतों के उच्च न्यायालय के रूप में गठित और 1869 में प्रयागराज स्थानांतरित इस न्यायालय का भव्य शास्त्रीय पत्थर-स्तंभित भवन नवंबर 1916 में प्रारंभ हुआ।',
    significanceEn:
        'Principal court of record for India’s most populous state (Article 214), historically recognized for landmark constitutional, writ (Article 226), and criminal appellate rulings alongside its Lucknow Bench.',
    significanceHi:
        'उत्तर प्रदेश का प्रमुख अभिलेख न्यायालय (अनुच्छेद 214), जो अपनी लखनऊ खंडपीठ सहित ऐतिहासिक संवैधानिक, रिट (अनुच्छेद 226) और आपराधिक अपीलीय निर्णयों के लिए प्रसिद्ध है।',
    sourceLabelEn: 'High Court of Judicature at Allahabad',
    sourceLabelHi: 'इलाहाबाद उच्च न्यायालय',
    sourceUrl: 'https://www.allahabadhighcourt.in/',
    altEn:
        'Symmetrical watercolor and pen-and-ink illustration of Allahabad High Court central classical portico and dome by ChittorTech AI & Creative Team',
    altHi:
        'चित्तौड़टेक AI एवं रचनात्मक टीम द्वारा प्रयागराज स्थित इलाहाबाद उच्च न्यायालय के शास्त्रीय स्तंभों और केंद्रीय गुंबद का चित्रण',
  ),
  HeritageGalleryEntry(
    id: 'rajasthan-high-court',
    assetPath: 'assets/gallery/04_rajasthan_high_court_gallery.webp',
    width: 1344,
    height: 756,
    nameEn: 'Rajasthan High Court',
    nameHi: 'राजस्थान उच्च न्यायालय',
    placeEn: 'Jodhpur, Rajasthan',
    placeHi: 'जोधपुर, राजस्थान',
    datesEn: 'Established 29 August 1949 · Jhalamand Heritage Campus 2019',
    datesHi: 'स्थापना 29 अगस्त 1949 · झालामंड विरासत परिसर 2019',
    introEn:
        'Established under the Rajasthan High Court Ordinance, 1949 with its principal seat at Jodhpur and a Bench at Jaipur, its Jhalamand complex blends traditional Marwar sandstone jharokhas, fluted Rajput domes, and modern courtrooms.',
    introHi:
        'राजस्थान उच्च न्यायालय अध्यादेश, 1949 के अंतर्गत जोधपुर मुख्य पीठ और जयपुर खंडपीठ के साथ स्थापित, जिसका झालामंड परिसर मारवाड़ के बलुआ पत्थर के झरोखों और आधुनिक न्यायिक कक्षों का संगम है।',
    significanceEn:
        'Constitutional guardian of justice for the State of Rajasthan under Articles 214–231, overseeing trial courts and exercising supervisory and writ jurisdiction across the state.',
    significanceHi:
        'संविधान के अनुच्छेद 214–231 के अंतर्गत राजस्थान राज्य के न्याय का संवैधानिक प्रहरी, जो जिला व अधीनस्थ न्यायालयों के पर्यवेक्षण और रिट अधिकारिता का निर्वहन करता है।',
    sourceLabelEn: 'High Court of Judicature for Rajasthan',
    sourceLabelHi: 'राजस्थान उच्च न्यायालय',
    sourceUrl: 'https://hcraj.nic.in/',
    altEn:
        'Heritage Jodhpur sandstone watercolor illustration of Rajasthan High Court fluted dome, chhatris, and arched colonnade by ChittorTech AI & Creative Team',
    altHi:
        'चित्तौड़टेक AI एवं रचनात्मक टीम द्वारा जोधपुर के राजस्थान उच्च न्यायालय के बलुआ पत्थर गुंबद और छतरियों का जलरंग चित्रण',
  ),
];

