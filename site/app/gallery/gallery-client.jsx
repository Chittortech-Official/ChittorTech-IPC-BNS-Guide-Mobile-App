'use client'

import { useCallback, useEffect, useRef, useState } from 'react'
import {
  ArrowDownToLine,
  ArrowLeft,
  ArrowLeftRight,
  ArrowUp,
  ChevronLeft,
  ChevronRight,
  ExternalLink,
  Frame,
  Globe2,
  HelpCircle,
  Home,
  Landmark,
  Layers,
  MapPin,
  Maximize2,
  Menu,
  Scale,
  Search,
  ShieldCheck,
  X,
} from 'lucide-react'
import policy from '../policy.json'
import { Outreach } from '../demos'

const PLAY_URL = 'https://play.google.com/store/apps/details?id=com.chittortech.police_legal_assistant'

const GALLERY_ITEMS = [
  {
    id: 'supreme-court-original',
    src: '/heritage/01_supreme_court_original_gallery.webp',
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
    altEn: 'Hand-etched pen-and-ink and watercolor illustration of the Supreme Court of India facade and central dome',
    altHi: 'भारत के सर्वोच्च न्यायालय के मुख्य गुंबद और स्तंभों का पेन-एंड-इंक और जलरंग कलात्मक चित्रण',
  },
  {
    id: 'supreme-court-perspective',
    src: '/heritage/02_supreme_court_majestic_perspective.webp',
    width: 1344,
    height: 756,
    nameEn: 'Supreme Court of India — Forecourt Perspective',
    nameHi: 'भारत का सर्वोच्च न्यायालय — प्रांगण परिप्रेक्ष्य',
    placeEn: 'New Delhi, NCT of Delhi',
    placeHi: 'नई दिल्ली, राष्ट्रीय राजधानी क्षेत्र दिल्ली',
    datesEn: 'Constitutional Seat Established 26 January 1950 · Indo-British Wing Architecture 1958',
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
    altEn: 'Architectural watercolor illustration of the Supreme Court of India sweeping curved colonnade and courtyard lawns',
    altHi: 'सर्वोच्च न्यायालय के घुमावदार स्तंभों और हरे प्रांगण का वास्तुकला जलरंग चित्रण',
  },
  {
    id: 'constitution-manuscript',
    src: '/heritage/06_constitution_of_india_manuscript.webp',
    width: 1344,
    height: 756,
    isHeroMargin: false,
    nameEn: 'Constitution of India — Original Handwritten Manuscript',
    nameHi: 'भारत का संविधान — मूल हस्तलिखित पांडुलिपि',
    placeEn: 'Parliament Library, New Delhi',
    placeHi: 'संसद पुस्तकालय, नई दिल्ली',
    datesEn: 'Adopted 26 November 1949 · Signed 24 January 1950 · Enforced 26 January 1950',
    datesHi: 'अंगीकृत 26 नवंबर 1949 · हस्ताक्षरित 24 जनवरी 1950 · लागू 26 जनवरी 1950',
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
    altEn: 'Editorial watercolor and ink illustration of the open illuminated handwritten manuscript of the Constitution of India',
    altHi: 'भारत के संविधान की अलंकृत हस्तलिखित पांडुलिपि का कलात्मक जलरंग और स्याही चित्रण',
  },
  {
    id: 'samvidhan-sadan',
    src: '/heritage/03_samvidhan_sadan_gallery.webp',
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
    altEn: 'Etched ink and watercolor artwork of Samvidhan Sadan circular colonnaded historic Parliament House',
    altHi: 'संविधान सदन (ऐतिहासिक संसद भवन) के वृत्ताकार स्तंभों का कलात्मक चित्रण',
  },
  {
    id: 'new-parliament-india',
    src: '/heritage/05_new_parliament_of_india.webp',
    width: 1344,
    height: 756,
    isHeroMargin: false,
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
    altEn: 'Architectural pen-and-ink and watercolor illustration of the New Parliament of India triangular sandstone building',
    altHi: 'भारत के नए त्रिभुजाकार संसद भवन का पेन-एंड-इंक और जलरंग चित्रण',
  },
  {
    id: 'bombay-high-court',
    src: '/heritage/07_bombay_high_court_mumbai.webp',
    width: 1344,
    height: 756,
    isHeroMargin: false,
    nameEn: 'Bombay High Court',
    nameHi: 'बॉम्बे उच्च न्यायालय',
    placeEn: 'Mumbai, Maharashtra',
    placeHi: 'मुंबई, महाराष्ट्र',
    datesEn: 'Established 14 August 1862 · Heritage Gothic Building Completed November 1878',
    datesHi: 'स्थापना 14 अगस्त 1862 · ऐतिहासिक गोथिक भवन पूर्ण नवंबर 1878',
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
    altEn: 'Detailed architectural watercolor of Bombay High Court twin octagonal towers and pointed Gothic arches',
    altHi: 'बॉम्बे उच्च न्यायालय के अष्टकोणीय शिखरों और गोथिक मेहराबों का वास्तुकला चित्रण',
  },
  {
    id: 'allahabad-high-court',
    src: '/heritage/08_allahabad_high_court_prayagraj.webp',
    width: 1344,
    height: 756,
    isHeroMargin: false,
    nameEn: 'Allahabad High Court',
    nameHi: 'इलाहाबाद उच्च न्यायालय',
    placeEn: 'Prayagraj, Uttar Pradesh',
    placeHi: 'प्रयागराज, उत्तर प्रदेश',
    datesEn: 'Established 17 March 1866 (Agra) · Shifted to Allahabad 1869 · Permanent Building 1916',
    datesHi: 'स्थापना 17 मार्च 1866 (आगरा) · 1869 में इलाहाबाद स्थानांतरित · वर्तमान भवन 1916',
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
    altEn: 'Symmetrical watercolor and pen-and-ink illustration of Allahabad High Court central classical portico and dome',
    altHi: 'प्रयागराज स्थित इलाहाबाद उच्च न्यायालय के शास्त्रीय स्तंभों और केंद्रीय गुंबद का चित्रण',
  },
  {
    id: 'rajasthan-high-court',
    src: '/heritage/04_rajasthan_high_court_gallery.webp',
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
    altEn: 'Heritage Jodhpur sandstone watercolor illustration of Rajasthan High Court fluted dome, chhatris, and arched colonnade',
    altHi: 'जोधपुर के राजस्थान उच्च न्यायालय के बलुआ पत्थर गुंबद और छतरियों का जलरंग चित्रण',
  },
]

export default function GalleryClient() {
  const [hi, setHi] = useState(false)
  const [menu, setMenu] = useState(false)
  const [lightboxIdx, setLightboxIdx] = useState(-1)
  const policyRef = useRef(null)
  const burgerRef = useRef(null)
  const drawerCloseRef = useRef(null)
  const lightboxCloseRef = useRef(null)
  const lastTriggerRef = useRef(null)

  const t = (en, hindi) => (hi ? hindi : en)
  const closeLabel = t('Close', 'बंद करें')

  useEffect(() => {
    try {
      setHi(localStorage.getItem('nyaya-v2-lang') === 'hi')
    } catch {}
  }, [])

  useEffect(() => {
    document.documentElement.lang = hi ? 'hi' : 'en'
    document.title = hi
      ? 'भारतीय विधिक एवं संवैधानिक विरासत दीर्घा — न्याय सेतु | चित्तौड़टेक'
      : 'Indian Legal & Constitutional Heritage Gallery — Nyaya Setu by ChittorTech'
  }, [hi])

  useEffect(() => {
    const onResize = () => {
      if (innerWidth > 950) setMenu(false)
    }
    window.addEventListener('resize', onResize)
    return () => window.removeEventListener('resize', onResize)
  }, [])

  useEffect(() => {
    document.body.style.overflow = menu || lightboxIdx >= 0 ? 'hidden' : ''
    return () => {
      document.body.style.overflow = ''
    }
  }, [menu, lightboxIdx])

  useEffect(() => {
    if (menu) drawerCloseRef.current?.focus()
  }, [menu])

  const closeLightbox = useCallback(() => {
    setLightboxIdx(-1)
    requestAnimationFrame(() => lastTriggerRef.current?.focus())
  }, [])

  const stepLightbox = useCallback((dir) => {
    setLightboxIdx((cur) => (cur < 0 ? 0 : (cur + dir + GALLERY_ITEMS.length) % GALLERY_ITEMS.length))
  }, [])

  useEffect(() => {
    if (lightboxIdx < 0) return
    lightboxCloseRef.current?.focus()
    const onKey = (e) => {
      if (e.key === 'Escape') {
        e.preventDefault()
        closeLightbox()
      } else if (e.key === 'ArrowRight') {
        e.preventDefault()
        stepLightbox(1)
      } else if (e.key === 'ArrowLeft') {
        e.preventDefault()
        stepLightbox(-1)
      }
    }
    window.addEventListener('keydown', onKey)
    return () => window.removeEventListener('keydown', onKey)
  }, [lightboxIdx, closeLightbox, stepLightbox])

  const switchLanguage = (keepMenu = false) => {
    const next = !hi
    setHi(next)
    if (!keepMenu) setMenu(false)
    try {
      localStorage.setItem('nyaya-v2-lang', next ? 'hi' : 'en')
    } catch {}
  }

  const openPolicy = () => {
    policyRef.current?.showModal()
    if (policyRef.current) policyRef.current.scrollTop = 0
  }

  const navItems = [
    ['/#home', t('Home', 'होम')],
    ['/#laws', t('Six laws', 'छह कानून')],
    ['/#incident', t('Try search', 'खोजें')],
    ['/#features', t('Features', 'सुविधाएँ')],
    ['/#faq', t('FAQs', 'सवाल-जवाब')],
  ]

  const mobileNav = [
    ['/#home', t('Home', 'होम'), Home],
    ['/#laws', t('Six Laws', 'छह कानून'), Scale],
    ['/#incident', t('Try Search', 'खोजें'), Search],
    ['/#compare', t('Compare Laws', 'कानून मिलान'), ArrowLeftRight],
    ['/#features', t('Features', 'सुविधाएँ'), Layers],
    ['/#privacy', t('Privacy', 'गोपनीयता'), ShieldCheck],
    ['/#sources', t('Official Legal Sources', 'आधिकारिक कानूनी स्रोत'), Landmark],
    ['/#faq', t('FAQs', 'सवाल-जवाब'), HelpCircle],
  ]

  const brand = (
    <a className="brand" href="/" aria-label={t('ChittorTech — Nyaya Setu Home', 'चित्तौड़टेक — न्याय सेतु मुख्य पृष्ठ')}>
      <span className="logo">
        <img src="/ct-tab-192.png" alt="" width="52" height="52" />
      </span>
      <span>
        {t('ChittorTech', 'चित्तौड़टेक')}
        <small>{t('Nyaya Setu', 'न्याय सेतु')}</small>
      </span>
    </a>
  )

  const activeItem = lightboxIdx >= 0 ? GALLERY_ITEMS[lightboxIdx] : null

  return (
    <div
      id="gallery-top"
      lang={hi ? 'hi' : 'en'}
      onKeyDown={(e) => {
        if (e.key === 'Escape' && menu) {
          setMenu(false)
          burgerRef.current?.focus()
        }
      }}
    >
      <a className="skip" href="#gallery-main">
        {t('Skip to gallery content', 'दीर्घा की मुख्य सामग्री पर जाएँ')}
      </a>

      <header>
        <div className="wrap bar">
          {brand}
          <nav aria-label={t('Main navigation', 'मुख्य मेन्यू')} id="navigation">
            {navItems.map(([href, label]) => (
              <a key={href} href={href}>
                {label}
              </a>
            ))}
            <a href="/gallery" aria-current="page">
              {t('Gallery', 'चित्र दीर्घा')}
            </a>
          </nav>
          <div className="actions">
            <button type="button" className="language" onClick={() => switchLanguage(false)} lang={hi ? 'en' : 'hi'}>
              <Globe2 size={18} />
              {hi ? 'English' : 'हिंदी'}
            </button>
            <a className="download" href={PLAY_URL} aria-label={t('Download app', 'ऐप डाउनलोड करें')}>
              <ArrowDownToLine size={17} />
              <span>{t('Download app', 'ऐप डाउनलोड करें')}</span>
            </a>
            <button
              ref={burgerRef}
              type="button"
              className="hamburger"
              aria-expanded={menu}
              aria-controls="mobile-navigation"
              aria-label={menu ? closeLabel : t('Menu', 'मेन्यू')}
              onClick={() => setMenu(!menu)}
            >
              {menu ? <X /> : <Menu />}
            </button>
          </div>
        </div>
      </header>

      {menu && (
        <div
          className="mobile-backdrop"
          aria-hidden="true"
          onClick={() => {
            setMenu(false)
            burgerRef.current?.focus()
          }}
        />
      )}

      <aside
        id="mobile-navigation"
        className={`mobile-drawer${menu ? ' open' : ''}`}
        aria-label={t('Mobile navigation', 'मोबाइल मेन्यू')}
        hidden={!menu}
      >
        <div className="mobile-drawer-head">
          {brand}
          <button
            ref={drawerCloseRef}
            type="button"
            className="mobile-drawer-close"
            aria-label={closeLabel}
            onClick={() => {
              setMenu(false)
              burgerRef.current?.focus()
            }}
          >
            <X size={22} />
          </button>
        </div>
        <nav className="mobile-drawer-links" aria-label={t('Site sections', 'वेबसाइट अनुभाग')}>
          {mobileNav.map(([href, label, Icon]) => (
            <a key={href} href={href} onClick={() => setMenu(false)}>
              <Icon size={18} strokeWidth={1.7} aria-hidden="true" />
              <span>{label}</span>
            </a>
          ))}
          <a href="/gallery" aria-current="page" onClick={() => setMenu(false)}>
            <Frame size={18} strokeWidth={1.7} aria-hidden="true" />
            <span>{t('Gallery', 'चित्र दीर्घा')}</span>
          </a>
        </nav>
        <div className="mobile-drawer-foot">
          <div className="mobile-drawer-actions">
            <button type="button" className="language mobile-lang" onClick={() => switchLanguage(true)} lang={hi ? 'en' : 'hi'}>
              <Globe2 size={18} />
              {hi ? 'English' : 'हिंदी'}
            </button>
            <a className="download mobile-dl" href={PLAY_URL} onClick={() => setMenu(false)}>
              <ArrowDownToLine size={17} />
              <span>{t('Get on Google Play', 'Google Play से डाउनलोड करें')}</span>
            </a>
          </div>
          <p className="mobile-drawer-tag">{t('Made in Chittorgarh. Built for India.', 'चित्तौड़गढ़ में निर्मित। भारत को समर्पित।')}</p>
        </div>
      </aside>

      <main id="gallery-main" className="gallery-page">
        <section className="gallery-hero">
          <div className="wrap">
            <div className="gallery-hero-grid">
              <div>
                <a className="gallery-back" href="/">
                  <ArrowLeft size={15} strokeWidth={2} aria-hidden="true" />
                  <span>{t('Back to Home', 'मुख्य पृष्ठ पर वापस जाएँ')}</span>
                </a>
                <p className="eyebrow">{t('ARCHITECTURAL & HISTORICAL ARCHIVE', 'वास्तुकला एवं ऐतिहासिक संग्रह')}</p>
                <h1>{t('Indian Legal & Constitutional Heritage', 'भारतीय विधिक एवं संवैधानिक विरासत')}</h1>
              </div>
              <div className="gallery-hero-aside">
                <p className="gallery-subtitle">
                  {t(
                    "An artistic journey through India's institutions of justice, democracy and constitutional legacy.",
                    'भारत के न्याय, लोकतंत्र और संवैधानिक विरासत के संस्थानों की एक कलात्मक यात्रा।'
                  )}
                </p>
                <p className="gallery-notice">
                  {t(
                    'AI-generated artistic interpretations presented for educational and cultural appreciation. Nyaya Setu is an independent initiative by ChittorTech and is not affiliated with or endorsed by the institutions depicted.',
                    'शैक्षिक और सांस्कृतिक सराहना के लिए प्रस्तुत AI-निर्मित कलात्मक चित्रण। न्याय सेतु चित्तौड़टेक की स्वतंत्र पहल है और यह दर्शाए गए किसी भी संस्थान से संबद्ध या समर्थित नहीं है।'
                  )}
                </p>
              </div>
            </div>
          </div>
        </section>

        <section className="gallery-collection" aria-label={t('Artwork collection', 'कलाकृति संग्रह')}>
          <div className="wrap">
            <div className="gallery-grid">
              {GALLERY_ITEMS.map((item, idx) => (
                <article key={item.id} className="gallery-card">
                  <button
                    type="button"
                    className="gallery-thumb"
                    aria-label={t(`Open fullscreen view: ${item.nameEn}`, `पूर्ण स्क्रीन में देखें: ${item.nameHi}`)}
                    onClick={(e) => {
                      lastTriggerRef.current = e.currentTarget
                      setLightboxIdx(idx)
                    }}
                  >
                    <img
                      src={item.src}
                      alt={hi ? item.altHi : item.altEn}
                      width={item.width}
                      height={item.height}
                      loading={idx < 2 ? 'eager' : 'lazy'}
                      decoding="async"
                    />
                    <span className="gallery-expand" aria-hidden="true">
                      <Maximize2 size={16} strokeWidth={1.8} />
                    </span>
                  </button>

                  <div className="gallery-meta">
                    <div className="gallery-kicker">
                      <span>
                        <MapPin size={13} strokeWidth={2} aria-hidden="true" />
                        {hi ? item.placeHi : item.placeEn}
                      </span>
                      <span className="gallery-num">{String(idx + 1).padStart(2, '0')} / 08</span>
                    </div>

                    <h2>{hi ? item.nameHi : item.nameEn}</h2>
                    <p className="gallery-dates">{hi ? item.datesHi : item.datesEn}</p>
                    <p className="gallery-intro">{hi ? item.introHi : item.introEn}</p>

                    <div className="gallery-significance">
                      <strong>{t('Legal & Constitutional Significance', 'विधिक एवं संवैधानिक महत्व')}</strong>
                      <p>{hi ? item.significanceHi : item.significanceEn}</p>
                    </div>

                    <div className="gallery-card-foot">
                      <a href={item.sourceUrl} target="_blank" rel="noopener noreferrer" className="gallery-source">
                        <span>{t('Official Source:', 'आधिकारिक स्रोत:')} {hi ? item.sourceLabelHi : item.sourceLabelEn}</span>
                        <ExternalLink size={14} strokeWidth={1.8} aria-hidden="true" />
                      </a>
                      <small className="gallery-art-note">
                        {t('AI-generated artistic interpretation · Not an official photograph', 'AI-निर्मित कलात्मक चित्रण · आधिकारिक छायाचित्र नहीं')}
                      </small>
                    </div>
                  </div>
                </article>
              ))}
            </div>
          </div>
        </section>
      </main>

      <footer>
        <div className="wrap">
          <Outreach t={t} />
          <div className="bottom">
            {brand}
            <a href="https://chittortech.in/">chittortech.in</a>
            <button type="button" className="privacy" onClick={openPolicy}>
              {t('Privacy policy', 'गोपनीयता नीति')}
            </button>
            <a href={PLAY_URL}>{t('Google Play', 'गूगल प्ले')}</a>
            <a className="top" href="#gallery-top" aria-label={t('Back to top', 'ऊपर जाएँ')}>
              <ArrowUp />
            </a>
          </div>
          <p>
            {t(
              'Independent educational resource by ChittorTech. No government affiliation or endorsement. For general information only. Consult a qualified lawyer for legal advice.',
              'चित्तौड़टेक का स्वतंत्र शैक्षिक संसाधन। कोई सरकारी संबद्धता या समर्थन नहीं है। केवल सामान्य जानकारी के लिए। कानूनी सलाह के लिए योग्य वकील से संपर्क करें।'
            )}
          </p>
        </div>
      </footer>

      {activeItem && (
        <div
          className="lightbox-backdrop"
          role="dialog"
          aria-modal="true"
          aria-labelledby="lightbox-title"
          onClick={(e) => {
            if (e.target === e.currentTarget) closeLightbox()
          }}
        >
          <div className="lightbox-shell">
            <div className="lightbox-bar">
              <span className="lightbox-count">
                {t(`${lightboxIdx + 1} of ${GALLERY_ITEMS.length}`, `${GALLERY_ITEMS.length} में से ${lightboxIdx + 1}`)} · {hi ? activeItem.placeHi : activeItem.placeEn}
              </span>
              <div className="lightbox-actions">
                <button
                  type="button"
                  className="lightbox-nav"
                  aria-label={t('Previous artwork', 'पिछली कलाकृति')}
                  onClick={() => stepLightbox(-1)}
                >
                  <ChevronLeft size={20} />
                </button>
                <button
                  type="button"
                  className="lightbox-nav"
                  aria-label={t('Next artwork', 'अगली कलाकृति')}
                  onClick={() => stepLightbox(1)}
                >
                  <ChevronRight size={20} />
                </button>
                <button ref={lightboxCloseRef} type="button" className="lightbox-close" aria-label={closeLabel} onClick={closeLightbox}>
                  <X size={20} />
                </button>
              </div>
            </div>

            <div className="lightbox-frame">
              <img src={activeItem.src} alt={hi ? activeItem.altHi : activeItem.altEn} width={activeItem.width} height={activeItem.height} />
            </div>

            <div className="lightbox-caption">
              <h3 id="lightbox-title">{hi ? activeItem.nameHi : activeItem.nameEn}</h3>
              <p className="gallery-dates">{hi ? activeItem.datesHi : activeItem.datesEn}</p>
              <p>{hi ? activeItem.significanceHi : activeItem.significanceEn}</p>
              <div className="gallery-card-foot">
                <a href={activeItem.sourceUrl} target="_blank" rel="noopener noreferrer" className="gallery-source">
                  <span>{t('Official Source:', 'आधिकारिक स्रोत:')} {hi ? activeItem.sourceLabelHi : activeItem.sourceLabelEn}</span>
                  <ExternalLink size={14} strokeWidth={1.8} aria-hidden="true" />
                </a>
                <small className="gallery-art-note">
                  {t('AI-generated artistic interpretation · Not an official photograph', 'AI-निर्मित कलात्मक चित्रण · आधिकारिक छायाचित्र नहीं')}
                </small>
              </div>
            </div>
          </div>
        </div>
      )}

      <dialog
        ref={policyRef}
        className="policy"
        aria-labelledby="policy-title"
        onClick={(e) => {
          if (e.target === policyRef.current) policyRef.current.close()
        }}
      >
        <div>
          <div className="policybar">
            <h3 id="policy-title">{t('Privacy policy', 'गोपनीयता नीति')}</h3>
            <button type="button" onClick={() => switchLanguage(false)}>
              {hi ? 'English' : 'हिंदी'}
            </button>
            <button type="button" aria-label={closeLabel} onClick={() => policyRef.current?.close()}>
              <X />
            </button>
          </div>
          <div className="policybody">
            {policy[hi ? 'hi' : 'en'].map((text, i) =>
              text.startsWith('## ') ? <h4 key={i}>{text.slice(3)}</h4> : <p key={i}>{text.replace(/^- /, '')}</p>
            )}
          </div>
        </div>
      </dialog>
    </div>
  )
}
