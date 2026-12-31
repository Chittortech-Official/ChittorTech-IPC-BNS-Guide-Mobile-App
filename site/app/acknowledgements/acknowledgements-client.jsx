'use client'

import { useEffect, useLayoutEffect, useRef, useState } from 'react'
import Link from 'next/link'
import {
  ArrowDownToLine,
  ArrowLeft,
  Cpu,
  Globe2,
  Menu,
  X,
} from 'lucide-react'
import gsap from 'gsap'
import { ScrollTrigger } from 'gsap/ScrollTrigger'
import { useGSAP } from '@gsap/react'
import policy from '../policy.json'
import { SiteFooter } from '../demos'
import { Bi, bi, useLanguage } from '../lang-context'
import { MobileNavIcon } from '../mobile-nav-config'
import { PLAY_URL } from '../seo-data'

gsap.registerPlugin(useGSAP, ScrollTrigger)

const SENIOR_OFFICERS = [
  {
    id: 'dharmendra-singh-yadav',
    nameEn: 'Shri Dharmendra Singh Yadav, IPS',
    nameHi: 'श्री धर्मेन्द्र सिंह यादव, आईपीएस (IPS)',
    roleEn: 'Superintendent of Police, Chittorgarh',
    roleHi: 'पुलिस अधीक्षक, चित्तौड़गढ़',
    taglineEn: 'Strength in leadership. Vision in innovation.',
    taglineHi: 'नेतृत्व में दृढ़ता। नवाचार में दूरदर्शिता।',
    parasEn: [
      'ChittorTech expresses its deepest respect and sincere gratitude to Shri Dharmendra Singh Yadav, IPS, for his courageous leadership, decisive approach to policing, and commitment to public welfare.',
      'His uncompromising commitment to law and order, combined with his progressive approach towards technology-driven public services, reflects a remarkable balance of administrative strength and forward-looking leadership.',
      'Having had the privilege of working with him on previous technology initiatives, ChittorTech has experienced firsthand the encouragement and confidence he extends to young innovators working towards the betterment of Chittorgarh.',
      'His vision for a safer, more accessible, and digitally empowered district continues to inspire our efforts.',
      'For ChittorTech, working under his guidance has been both a privilege and a meaningful opportunity to contribute to our hometown.',
    ],
    parasHi: [
      'श्री धर्मेन्द्र सिंह यादव, आईपीएस के निर्भीक नेतृत्व, दृढ़ निर्णय क्षमता, अनुशासन एवं जनहित के प्रति उनकी अटूट प्रतिबद्धता के लिए चित्तौड़टेक हृदय से सम्मान एवं आभार व्यक्त करता है।',
      'कानून-व्यवस्था के प्रति उनकी दृढ़ता तथा तकनीकी नवाचारों के प्रति उनका दूरदर्शी दृष्टिकोण सशक्त और आधुनिक पुलिस नेतृत्व का प्रेरणादायी उदाहरण है।',
      'पूर्व में भी उनके साथ विभिन्न तकनीकी परियोजनाओं पर कार्य करने का अवसर चित्तौड़टेक के लिए अत्यंत गौरवपूर्ण रहा है। स्थानीय युवा नवप्रवर्तकों को उनके द्वारा दिया गया प्रोत्साहन एवं विश्वास हमें अपने गृह जिले के लिए निरंतर बेहतर कार्य करने की प्रेरणा देता है।',
      'एक सुरक्षित, सशक्त एवं डिजिटल रूप से सक्षम चित्तौड़गढ़ की दिशा में उनके प्रयास हमारे लिए विशेष प्रेरणास्रोत हैं।',
      'उनके मार्गदर्शन में कार्य करना हमारे लिए अपने गृह जिले की सेवा करने का अत्यंत गौरवपूर्ण अनुभव रहा है।',
    ],
  },
  {
    id: 'gajendra-singh-jodha',
    nameEn: 'Shri Gajendra Singh Jodha, RPS',
    nameHi: 'श्री गजेन्द्र सिंह जोधा, आरपीएस (RPS)',
    roleEn: 'Additional Superintendent of Police, Chittorgarh',
    roleHi: 'अतिरिक्त पुलिस अधीक्षक, चित्तौड़गढ़',
    taglineEn: 'Humility in character. Excellence in service.',
    taglineHi: 'व्यक्तित्व में विनम्रता। सेवा में उत्कृष्टता।',
    parasEn: [
      'ChittorTech extends its heartfelt appreciation to Shri Gajendra Singh Jodha, RPS, whose humility, approachable personality, administrative experience, and thoughtful leadership leave a lasting impression.',
      'His ability to combine administrative responsibility with genuine sensitivity towards people reflects the true spirit of public service.',
      'In our interactions, his simplicity, constructive guidance, and willingness to encourage young talent have been particularly inspiring.',
      'Chittorgarh is fortunate to have an officer whose leadership brings together professional excellence, compassion, and a deep understanding of public needs.',
      'We remain sincerely grateful for his valuable guidance and encouragement towards meaningful technological innovation.',
    ],
    parasHi: [
      'श्री गजेन्द्र सिंह जोधा, आरपीएस के विनम्र व्यक्तित्व, सहज व्यवहार, प्रशासनिक दक्षता एवं संवेदनशील नेतृत्व के प्रति चित्तौड़टेक हार्दिक सम्मान और आभार व्यक्त करता है।',
      'प्रशासनिक दायित्वों के साथ मानवीय संवेदनशीलता का उनका सुंदर समन्वय लोकसेवा की वास्तविक भावना को प्रतिबिंबित करता है।',
      'उनकी सरलता, सकारात्मक मार्गदर्शन एवं युवा प्रतिभाओं को प्रोत्साहित करने की भावना हमारे लिए विशेष रूप से प्रेरणादायी रही है।',
      'चित्तौड़गढ़ जैसे ऐतिहासिक एवं महत्वपूर्ण जिले को जिस संवेदनशील, अनुभवी और जनहितैषी नेतृत्व की आवश्यकता है, उसकी सुंदर झलक उनके व्यक्तित्व एवं कार्यशैली में दिखाई देती है।',
      'सार्थक तकनीकी नवाचारों की दिशा में उनके सहयोग, विश्वास एवं मार्गदर्शन के लिए हम हृदय से कृतज्ञ हैं।',
    ],
  },
  {
    id: 'kartikeya-verma',
    nameEn: 'Shri Kartikeya Verma, IPS',
    nameHi: 'श्री कार्तिकेय वर्मा, आईपीएस (IPS)',
    roleEn: 'IPS Probationer',
    roleHi: 'प्रशिक्षु आईपीएस अधिकारी',
    taglineEn: 'Fresh perspectives. Meaningful innovation.',
    taglineHi: 'नवीन दृष्टिकोण। सार्थक नवाचार।',
    parasEn: [
      'ChittorTech expresses its special gratitude to Shri Kartikeya Verma, IPS, for his contemporary outlook, innovative thinking, and ability to connect meaningfully with the aspirations of a new generation.',
      "His understanding of Generation Z, emerging technologies, and the changing expectations of society brings a refreshing perspective to modern policing.",
      "His ideas and constructive discussions played an important role in shaping the fundamental vision and purpose behind Nyaya Setu, making legal information simpler, more accessible, and relevant to today's digital generation.",
      'For us, his contribution represents the meaningful intersection of young leadership, technology, and public service.',
      'We remain deeply grateful for his intellectual contribution, valuable time, and encouragement throughout this journey.',
    ],
    parasHi: [
      'श्री कार्तिकेय वर्मा, आईपीएस के आधुनिक दृष्टिकोण, नवोन्मेषी विचारों एवं नई पीढ़ी की आकांक्षाओं को समझने की उनकी विशेष क्षमता के लिए चित्तौड़टेक हृदय से आभार व्यक्त करता है।',
      'Generation Z, उभरती तकनीकों एवं समाज की बदलती अपेक्षाओं के प्रति उनकी समझ आधुनिक पुलिसिंग को एक नवीन दृष्टिकोण प्रदान करती है।',
      'न्याय सेतु की मूल परिकल्पना, इसके उद्देश्य तथा विधिक जानकारी को सरल, सुलभ एवं डिजिटल पीढ़ी के अनुरूप बनाने की दिशा में उनके विचारों और रचनात्मक संवाद का महत्वपूर्ण योगदान रहा है।',
      'हमारे लिए उनका योगदान युवा नेतृत्व, तकनीकी नवाचार और जनसेवा के सार्थक समन्वय का प्रतीक है।',
      'इस यात्रा में उनके वैचारिक योगदान, बहुमूल्य समय एवं प्रोत्साहन के लिए हम विशेष रूप से कृतज्ञ हैं।',
    ],
  },
]

export default function AcknowledgementsClient() {
  const { hi, toggleLanguage } = useLanguage()
  const [menu, setMenu] = useState(false)
  const root = useRef(null)
  const policyRef = useRef(null)
  const burgerRef = useRef(null)
  const drawerCloseRef = useRef(null)

  const t = bi
  const ts = (en, hindi) => (hi ? hindi : en)
  const closeLabel = ts('Close', 'बंद करें')

  useLayoutEffect(() => {
    document.documentElement.dataset.lang = hi ? 'hi' : 'en'
    document.documentElement.lang = hi ? 'hi' : 'en'
    document.title = hi
      ? 'चित्तौड़गढ़ पुलिस का विशेष आभार | न्याय सेतु — चित्तौड़टेक'
      : 'Acknowledgements — Chittorgarh Police | Nyaya Setu by ChittorTech'
  }, [hi])

  useEffect(() => {
    const onResize = () => {
      if (innerWidth > 950) setMenu(false)
    }
    window.addEventListener('resize', onResize)
    return () => window.removeEventListener('resize', onResize)
  }, [])

  useEffect(() => {
    document.body.style.overflow = menu ? 'hidden' : ''
    return () => {
      document.body.style.overflow = ''
    }
  }, [menu])

  useEffect(() => {
    if (menu) drawerCloseRef.current?.focus()
  }, [menu])

  useGSAP(
    () => {
      const mm = gsap.matchMedia()
      mm.add('(prefers-reduced-motion: no-preference)', () => {
        gsap.utils.toArray('.ack-reveal').forEach((el) => {
          gsap.from(el, {
            y: 12,
            duration: 0.5,
            ease: 'power2.out',
            clearProps: 'transform',
            scrollTrigger: { trigger: el, start: 'top 90%', once: true },
          })
        })
        gsap.utils.toArray('.ack-journey-badge').forEach((badge) => {
          gsap.from(badge, {
            scale: 0.92,
            duration: 0.42,
            ease: 'power2.out',
            clearProps: 'transform',
            scrollTrigger: { trigger: badge, start: 'top 92%', once: true },
          })
        })
      })
      return () => mm.revert()
    },
    { scope: root }
  )

  const switchLanguage = (keepMenu = false) => {
    toggleLanguage()
    if (!keepMenu) setMenu(false)
  }

  const openPolicy = () => {
    policyRef.current?.showModal()
    if (policyRef.current) policyRef.current.scrollTop = 0
  }

  const navItems = [
    ['/#home', t('Home', 'होम')],
    ['/#laws', t('Six laws', 'छह कानून')],
    ['/impact', t('Impact', 'प्रभाव')],
    ['/#features', t('Features', 'सुविधाएँ')],
    ['/faq', t('FAQs', 'सवाल-जवाब')],
  ]

  const mobileNav = [
    ['home', '/#home', t('Home', 'होम')],
    ['laws', '/#laws', t('Six Laws', 'छह कानून')],
    ['impact', '/impact', t('National Impact', 'राष्ट्रीय प्रभाव')],
    ['compare', '/#compare', t('Compare Laws', 'कानून मिलान')],
    ['features', '/#features', t('Features', 'सुविधाएँ')],
    ['privacy', '/#privacy', t('Privacy', 'गोपनीयता')],
    ['sources', '/#sources', t('Official Legal Sources', 'आधिकारिक कानूनी स्रोत')],
    ['faq', '/faq', t('FAQs', 'सवाल-जवाब')],
  ]

  const brand = (
    <Link className="brand" href="/" aria-label={ts('ChittorTech — Nyaya Setu Home', 'चित्तौड़टेक — न्याय सेतु मुख्य पृष्ठ')}>
      <span className="logo">
        <img src="/ct-tab-192.png" alt="" width="52" height="52" />
      </span>
      <span>
        {t('ChittorTech', 'चित्तौड़टेक')}
        <small>{t('Nyaya Setu', 'न्याय सेतु')}</small>
      </span>
    </Link>
  )

  return (
    <div
      ref={root}
      id="ack-top"
      onKeyDown={(e) => {
        if (e.key === 'Escape' && menu) {
          setMenu(false)
          burgerRef.current?.focus()
        }
      }}
    >
      <a className="skip" href="#ack-main">
        {t('Skip to acknowledgement content', 'आभार संदेश पर जाएँ')}
      </a>

      <header>
        <div className="wrap bar">
          {brand}
          <nav aria-label={ts('Main navigation', 'मुख्य मेन्यू')} id="navigation">
            {navItems.map(([href, label]) => (
              <Link key={href} href={href}>
                {label}
              </Link>
            ))}
            <Link href="/gallery">{t('Gallery', 'चित्र दीर्घा')}</Link>
            <Link href="/acknowledgements" aria-current="page">
              {t('Gratitude', 'आभार')}
            </Link>
          </nav>
          <div className="actions">
            <button type="button" className="language" onClick={() => switchLanguage(false)}>
              <Globe2 size={18} />
              <Bi en="हिंदी" hi="English" />
            </button>
            <a className="download" href={PLAY_URL} aria-label={ts('Download app', 'ऐप डाउनलोड करें')}>
              <ArrowDownToLine size={17} />
              <span>{t('Download app', 'ऐप डाउनलोड करें')}</span>
            </a>
            <button
              ref={burgerRef}
              type="button"
              className="hamburger"
              aria-expanded={menu}
              aria-controls="mobile-navigation"
              aria-label={menu ? closeLabel : ts('Menu', 'मेन्यू')}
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
        aria-label={ts('Mobile navigation', 'मोबाइल मेन्यू')}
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
        <nav className="mobile-drawer-links" aria-label={ts('Site sections', 'वेबसाइट अनुभाग')}>
          {mobileNav.map(([iconId, href, label]) => (
            <Link key={href} href={href} onClick={() => setMenu(false)}>
              <MobileNavIcon id={iconId} />
              <span>{label}</span>
            </Link>
          ))}
          <Link href="/gallery" onClick={() => setMenu(false)}>
            <MobileNavIcon id="gallery" />
            <span>{t('Gallery', 'चित्र दीर्घा')}</span>
          </Link>
          <Link href="/acknowledgements" aria-current="page" onClick={() => setMenu(false)}>
            <MobileNavIcon id="gratitude" />
            <span>{t('Gratitude', 'आभार')}</span>
          </Link>
        </nav>
        <div className="mobile-drawer-foot">
          <div className="mobile-drawer-actions">
            <button type="button" className="language mobile-lang" onClick={() => switchLanguage(true)}>
              <Globe2 size={18} />
              <Bi en="हिंदी" hi="English" />
            </button>
            <a className="download mobile-dl" href={PLAY_URL} onClick={() => setMenu(false)}>
              <ArrowDownToLine size={17} />
              <span>{t('Get on Google Play', 'Google Play से डाउनलोड करें')}</span>
            </a>
          </div>
          <p className="mobile-drawer-tag">{t('Made in Chittorgarh. Built for India.', 'चित्तौड़गढ़ में निर्मित। भारत को समर्पित।')}</p>
        </div>
      </aside>

      <main id="ack-main" className="ack-page">
        <section className="ack-hero">
          <div className="wrap ack-hero-shell">
            <Link className="gallery-back" href="/">
              <ArrowLeft size={15} strokeWidth={2} aria-hidden="true" />
              <span>{t('Back to Home', 'मुख्य पृष्ठ पर वापस जाएँ')}</span>
            </Link>

            <div className="ack-hero-grid">
              <div className="ack-hero-copy">
                <div className="ack-badge-row">
                  <img
                    width="82"
                    height="82"
                    src="/rajasthan-police.png"
                    alt={ts('Rajasthan Police emblem', 'राजस्थान पुलिस प्रतीक चिह्न')}
                    decoding="async"
                  />
                  <div>
                    <p className="eyebrow">{t('WITH SINCERE GRATITUDE FROM CHITTORTECH', 'चित्तौड़टेक की ओर से सादर आभार')}</p>
                  </div>
                </div>

                <h1>{t('Acknowledging Chittorgarh Police', 'चित्तौड़गढ़ पुलिस के प्रति सादर आभार')}</h1>
                <p className="ack-lead-em">{t('With respect, appreciation, and gratitude.', 'सम्मान, सराहना और कृतज्ञता के साथ।')}</p>

                <p className="ack-para">
                  {t(
                    'ChittorTech extends its sincere gratitude to the leadership, officers, and personnel of Chittorgarh Police for their valuable time, practical insights, and guidance during the development of Nyaya Setu.',
                    'न्याय सेतु के विकास के दौरान चित्तौड़गढ़ पुलिस के नेतृत्व, अधिकारियों और समस्त कर्मियों के प्रति उनके बहुमूल्य समय, व्यावहारिक सुझावों और मार्गदर्शन के लिए चित्तौड़टेक सादर आभार व्यक्त करता है।'
                  )}
                </p>
                <p className="ack-para">
                  {t(
                    'Their perspectives have helped us better understand the practical importance of accessible legal information and the role technology can play in strengthening legal awareness.',
                    'उनके दृष्टिकोण ने हमें सरल एवं सुलभ विधिक जानकारी के व्यावहारिक महत्व तथा विधिक जागरूकता को सुदृढ़ करने में तकनीक की भूमिका को बेहतर ढंग से समझने में सहायता की है।'
                  )}
                </p>
              </div>

              <div className="ack-hero-art">
                <img
                  src="/fort.webp"
                  width={1729}
                  height={910}
                  alt={ts(
                    'Chittorgarh Fort and Vijay Stambh heritage illustration',
                    'चित्तौड़गढ़ दुर्ग एवं विजय स्तंभ का ऐतिहासिक कलात्मक चित्रण'
                  )}
                  decoding="async"
                />
              </div>
            </div>
          </div>
        </section>

        <section className="ack-officers" aria-labelledby="senior-officers-heading">
          <div className="wrap ack-shell">
            <p className="eyebrow">{t('WITH DEEPEST RESPECT AND GRATITUDE', 'गहन सम्मान एवं कृतज्ञता के साथ')}</p>
            <h2 id="senior-officers-heading">
              {t('Leadership that inspires.', 'प्रेरणादायी नेतृत्व।')}{' '}
              <em>{t('Innovation that serves.', 'जनसेवा को समर्पित नवाचार।')}</em>
            </h2>

            <div className="ack-officer-list">
              {SENIOR_OFFICERS.map((officer) => (
                <article key={officer.id} className="ack-officer ack-reveal">
                  <div className="ack-officer-head">
                    <img
                      className="ack-officer-emblem"
                      src="/rajasthan-police.png"
                      width={86}
                      height={86}
                      alt=""
                      decoding="async"
                    />
                    <h3>{t(officer.nameEn, officer.nameHi)}</h3>
                    <p className="ack-officer-role">{t(officer.roleEn, officer.roleHi)}</p>
                    <p className="ack-officer-tagline">{t(officer.taglineEn, officer.taglineHi)}</p>
                  </div>
                  <div className="ack-officer-body">
                    {officer.parasEn.map((paraEn, idx) => (
                      <p key={idx}>{t(paraEn, officer.parasHi[idx])}</p>
                    ))}
                  </div>
                </article>
              ))}
            </div>
          </div>
        </section>

        <section className="ack-journey ack-reveal" aria-labelledby="journey-heading">
          <div className="wrap ack-shell">
            <div className="ack-journey-head">
              <span className="ack-journey-badge" aria-hidden="true">
                <Cpu size={21} strokeWidth={1.8} />
              </span>
              <div>
                <p className="eyebrow">{t('PREVIOUS TECHNOLOGY COLLABORATION', 'पूर्व तकनीकी सहयोग एवं अनुभव')}</p>
                <h2 id="journey-heading">{t('A Shared Journey of Digital Innovation', 'डिजिटल नवाचार की साझा यात्रा')}</h2>
              </div>
            </div>

            <div className="ack-prose">
              <p>
                {t(
                  'Our journey of developing meaningful technology for Chittorgarh extends beyond Nyaya Setu.',
                  'चित्तौड़गढ़ के लिए सार्थक तकनीकी समाधान विकसित करने की हमारी यात्रा न्याय सेतु से भी पहले प्रारम्भ हुई थी।'
                )}
              </p>
              <p>
                {t(
                  'Through our previous work on the Digital Jan Sunwai Portal initiative, ChittorTech had the opportunity to contribute towards making public grievance redressal more accessible through technology.',
                  'डिजिटल जनसुनवाई पोर्टल की पहल पर पूर्व में कार्य करते हुए चित्तौड़टेक को तकनीक के माध्यम से जनसुनवाई एवं शिकायत निवारण प्रक्रिया को अधिक सुलभ बनाने की दिशा में योगदान देने का अवसर प्राप्त हुआ।'
                )}
              </p>
              <p>
                {t(
                  'The experience strengthened our understanding of citizen-centric digital services and reinforced our belief that locally developed technology can contribute meaningfully to public welfare.',
                  'इस अनुभव ने नागरिक-केंद्रित डिजिटल सेवाओं के प्रति हमारी समझ को और अधिक सुदृढ़ किया तथा हमारे इस विश्वास को मजबूत किया कि स्थानीय स्तर पर विकसित तकनीक जनकल्याण में सार्थक योगदान दे सकती है।'
                )}
              </p>
              <p>
                {t(
                  'The guidance and encouragement received during these initiatives continue to inspire our commitment to developing responsible, accessible, and purpose-driven digital solutions.',
                  'इन पहलों के दौरान प्राप्त मार्गदर्शन एवं प्रोत्साहन आज भी हमें जिम्मेदार, सुलभ एवं जनहितकारी डिजिटल समाधान विकसित करने की प्रेरणा देता है।'
                )}
              </p>
            </div>
          </div>
        </section>

        <section className="ack-ranks ack-reveal" aria-labelledby="all-ranks-heading">
          <div className="wrap ack-shell">
            <p className="eyebrow">{t('CHITTORGARH POLICE FORCE', 'चित्तौड़गढ़ पुलिस बल')}</p>
            <h2 id="all-ranks-heading">{t('Our Gratitude Extends to Every Rank', 'प्रत्येक पद व पुलिस कर्मी के प्रति हमारा आभार')}</h2>

            <div className="ack-prose">
              <p>
                {t(
                  'Our sincere appreciation extends to all officers and personnel of Chittorgarh Police, across every rank and responsibility.',
                  'चित्तौड़गढ़ पुलिस के प्रत्येक पद और उत्तरदायित्व से जुड़े समस्त अधिकारियों व कर्मियों के प्रति हम अपनी सच्ची कृतज्ञता व्यक्त करते हैं।'
                )}
              </p>
              <p>
                {t(
                  'From senior leadership to field officers, police station personnel, investigating officers, head constables, constables, and supporting staff, we recognize their dedication, commitment, and service to society.',
                  'वरिष्ठ नेतृत्व से लेकर क्षेत्रीय अधिकारियों, थाना कर्मियों, अन्वेषण अधिकारियों, हेड कांस्टेबल, कांस्टेबल और सहयोगी स्टाफ तक — समाज के प्रति उनके समर्पण, कर्तव्यनिष्ठा और सेवा भाव को हम सादर नमन करते हैं।'
                )}
              </p>
              <p>
                {t(
                  'We are particularly grateful to those who shared their time, experiences, and practical feedback, helping us better understand the everyday challenges of accessing legal information.',
                  'हम उन सभी के प्रति विशेष रूप से आभारी हैं जिन्होंने अपना अमूल्य समय, अनुभव और व्यावहारिक प्रतिक्रिया साझा कर दैनिक कार्यों में विधिक जानकारी की आवश्यकताओं को समझने में हमारी सहायता की।'
                )}
              </p>
              <p className="ack-highlight-line">
                {t('Every perspective matters. Every contribution is valued.', 'प्रत्येक दृष्टिकोण महत्वपूर्ण है। प्रत्येक योगदान अमूल्य है।')}
              </p>
            </div>
          </div>
        </section>

        <section className="ack-closing ack-reveal" aria-labelledby="closing-heading">
          <div className="wrap ack-shell">
            <p className="eyebrow">{t('COMMITMENT & CLOSING NOTE', 'प्रतिबद्धता एवं समापन संदेश')}</p>
            <h2 id="closing-heading">
              {t('Technology with Purpose.', 'उद्देश्यपूर्ण तकनीक।')}{' '}
              <em>{t('Gratitude with Respect.', 'सम्मान सहित आभार।')}</em>
            </h2>

            <div className="ack-prose">
              <p>
                {t(
                  'At ChittorTech, we believe that meaningful technological innovation begins with listening, understanding, and learning from people with practical experience.',
                  'चित्तौड़टेक में हमारा मानना है कि सार्थक तकनीकी नवाचार की शुरुआत व्यावहारिक अनुभव रखने वाले लोगों की बात सुनने, समझने और उनसे सीखने से होती है।'
                )}
              </p>
              <p>
                {t(
                  'Nyaya Setu reflects our commitment to making legal information more accessible, understandable, and convenient for everyone.',
                  'न्याय सेतु सभी नागरिकों, विद्यार्थियों और विधिक क्षेत्र से जुड़े लोगों के लिए कानून की जानकारी को अधिक सुलभ, बोधगम्य और सुविधाजनक बनाने की हमारी प्रतिबद्धता का प्रतीक है।'
                )}
              </p>
            </div>

            <div className="ack-closing-statement">
              <span className="ack-closing-rule" aria-hidden="true" />
              <p className="ack-closing-motto">
                <span>{t('Inspired by leadership.', 'नेतृत्व से प्रेरित।')}</span>
                <span>{t('Built with purpose.', 'उद्देश्य के साथ निर्मित।')}</span>
                <span>{t('Dedicated to the people.', 'जनसेवा को समर्पित।')}</span>
              </p>
              <strong className="ack-closing-team">{t('— Team ChittorTech', '— टीम चित्तौड़टेक')}</strong>
            </div>

            <div className="ack-disclaimer" role="note">
              <p>
                {t(
                  "This acknowledgement expresses ChittorTech's gratitude for valuable time, practical insights, and feedback. Nyaya Setu is an independently developed educational and legal reference resource by ChittorTech. This acknowledgement does not constitute or imply any official partnership, government affiliation, police endorsement, or institutional approval.",
                  'यह आभार केवल बहुमूल्य समय, व्यावहारिक सुझावों और प्रतिक्रिया के लिए चित्तौड़टेक की कृतज्ञता व्यक्त करता है। न्याय सेतु चित्तौड़टेक द्वारा स्वतंत्र रूप से विकसित एक शैक्षिक और विधिक संदर्भ संसाधन है। यह आभार किसी भी प्रकार की आधिकारिक साझेदारी, सरकारी संबद्धता, पुलिस समर्थन या संस्थागत स्वीकृति का संकेत नहीं देता है।'
                )}
              </p>
            </div>
          </div>
        </section>
      </main>

      <SiteFooter t={t} hi={hi} openPolicy={openPolicy} topHref="#ack-top" brandHref="https://chittortech.in/" />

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
              <Bi en="हिंदी" hi="English" />
            </button>
            <button type="button" aria-label={closeLabel} onClick={() => policyRef.current?.close()}>
              <X />
            </button>
          </div>
          <div className="policybody">
            {policy.en.map((text, i) =>
              text.startsWith('## ') ? (
                <h4 key={i}>{t(text.slice(3), policy.hi[i]?.replace(/^## /, '') || text.slice(3))}</h4>
              ) : (
                <p key={i}>{t(text.replace(/^- /, ''), (policy.hi[i] || text).replace(/^- /, ''))}</p>
              )
            )}
          </div>
        </div>
      </dialog>
    </div>
  )
}
