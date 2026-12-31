'use client'

import { useEffect, useLayoutEffect, useRef, useState } from 'react'
import Link from 'next/link'
import {
  ArrowDownToLine,
  ArrowLeft,
  ArrowLeftRight,
  ArrowRight,
  Compass,
  Cpu,
  Globe2,
  Landmark,
  Languages,
  Menu,
  Scale,
  X,
} from 'lucide-react'
import gsap from 'gsap'
import { ScrollTrigger } from 'gsap/ScrollTrigger'
import { useGSAP } from '@gsap/react'
import policy from '../policy.json'
import { IndiaFlag, SiteFooter } from '../demos'
import { Bi, bi, useLanguage } from '../lang-context'
import { MobileNavIcon } from '../mobile-nav-config'
import { PLAY_URL } from '../seo-data'

gsap.registerPlugin(useGSAP, ScrollTrigger)

const IMPACT_STATS = [
  {
    value: 6,
    display: '6',
    tone: 'saffron',
    Icon: Scale,
    labelEn: 'Indian Laws',
    labelHi: 'भारतीय कानून',
    metaEn: 'IPC · BNS · CrPC · BNSS · IEA · BSA',
    metaHi: 'IPC · BNS · CrPC · BNSS · IEA · BSA',
  },
  {
    value: 1294,
    display: '1,294',
    tone: 'navy',
    Icon: ArrowLeftRight,
    labelEn: 'Section Mappings',
    labelHi: 'धारा मिलान',
    metaEn: 'Legacy-to-2023 Code Correspondences',
    metaHi: 'पुराने व नए कानूनों के सत्यापित धारा मिलान',
  },
  {
    value: 2,
    display: '2',
    tone: 'green',
    Icon: Languages,
    labelEn: 'Languages',
    labelHi: 'भाषाएँ',
    metaEn: 'Complete English & Hindi Accessibility',
    metaHi: 'अंग्रेज़ी एवं हिन्दी में पूर्ण उपलब्धता',
  },
]

const JOURNEY_STAGES = [
  {
    num: '01',
    titleEn: 'Our Roots',
    titleHi: 'हमारी जड़ें',
    descEn: 'Inspired by the courage, heritage and enduring spirit of Chittorgarh, Rajasthan.',
    descHi: 'चित्तौड़गढ़, राजस्थान के साहस, विरासत और चिरस्थायी भावना से प्रेरित।',
  },
  {
    num: '02',
    titleEn: 'Our Innovation',
    titleHi: 'हमारा नवाचार',
    descEn: "Thoughtfully engineered by ChittorTech to simplify access to India's statutory legal information.",
    descHi: 'भारत की वैधानिक विधिक जानकारी तक पहुँच को सरल बनाने हेतु चित्तौड़टेक द्वारा विचारशील तकनीक से निर्मित।',
  },
  {
    num: '03',
    titleEn: 'Our Purpose',
    titleHi: 'हमारा उद्देश्य',
    descEn: 'Making legal knowledge easier to explore through bilingual, structured and offline-ready technology.',
    descHi: 'द्विभाषी, सुव्यवस्थित और ऑफ़लाइन-सक्षम तकनीक के माध्यम से विधिक ज्ञान को खोजना और समझना सरल बनाना।',
  },
  {
    num: '04',
    titleEn: 'Our Vision',
    titleHi: 'हमारी दृष्टि',
    descEn: 'Contributing towards a more legally aware, informed and digitally empowered India.',
    descHi: 'एक अधिक विधिक रूप से जागरूक, सूचित और डिजिटल रूप से सशक्त भारत के निर्माण में योगदान देना।',
  },
]

const CORE_PILLARS = [
  {
    num: '01',
    tone: 'saffron',
    Icon: Cpu,
    titleEn: 'Indian Innovation',
    titleHi: 'भारतीय नवाचार',
    descEn: 'Developed in India with a vision to address Indian legal-information needs through technology.',
    descHi: 'तकनीक के माध्यम से भारतीय विधिक जानकारी की आवश्यकताओं को पूरा करने की दृष्टि से भारत में विकसित।',
  },
  {
    num: '02',
    tone: 'navy',
    Icon: Scale,
    titleEn: 'Legal Awareness',
    titleHi: 'विधिक जागरूकता',
    descEn: 'Making statutory information easier to discover, understand and reference.',
    descHi: 'वैधानिक जानकारी को खोजने, समझने और संदर्भित करने के लिए अधिक सरल और सुलभ बनाना।',
  },
  {
    num: '03',
    tone: 'green',
    Icon: Compass,
    titleEn: 'Digital Empowerment',
    titleHi: 'डिजिटल सशक्तिकरण',
    descEn: 'Helping citizens and professionals access legal information through accessible digital tools.',
    descHi: 'नागरिकों और पेशेवरों को सहज डिजिटल साधनों के माध्यम से विधिक जानकारी तक पहुँचने में सहायता करना।',
  },
]

// Verified recognition entries (launch ceremony photos, press coverage, institutional adoption, testimonials)
// can be appended here once independently authenticated.
const VERIFIED_RECOGNITION = []

export default function ImpactClient() {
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
      ? 'राष्ट्रीय प्रभाव एवं पहचान — न्याय सेतु | चित्तौड़टेक'
      : 'National Impact & Recognition — Nyaya Setu by ChittorTech'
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
        gsap.utils.toArray('.impact-reveal').forEach((el) => {
          gsap.from(el, {
            y: 12,
            duration: 0.48,
            ease: 'power2.out',
            clearProps: 'transform',
            scrollTrigger: { trigger: el, start: 'top 90%', once: true },
          })
        })
        root.current?.querySelectorAll('.impact-stat-num').forEach((el) => {
          const target = Number(el.dataset.count)
          if (!Number.isFinite(target)) return
          const state = { v: target }
          ScrollTrigger.create({
            trigger: el,
            start: 'top 92%',
            once: true,
            onEnter() {
              state.v = 0
              gsap.to(state, {
                v: target,
                duration: 1.05,
                ease: 'power2.out',
                onUpdate() {
                  el.textContent = Math.round(state.v).toLocaleString('en-IN')
                },
                onComplete() {
                  el.textContent = target.toLocaleString('en-IN')
                },
              })
            },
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

  const mobileNav = [
    ['home', '/#home', t('Home', 'होम')],
    ['laws', '/#laws', t('Six Laws', 'छह कानून')],
    ['impact', '/impact', t('National Impact', 'राष्ट्रीय प्रभाव'), true],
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
      id="impact-top"
      onKeyDown={(e) => {
        if (e.key === 'Escape' && menu) {
          setMenu(false)
          burgerRef.current?.focus()
        }
      }}
    >
      <a className="skip" href="#impact-main">
        {t('Skip to National Impact content', 'राष्ट्रीय प्रभाव सामग्री पर जाएँ')}
      </a>

      <header>
        <div className="wrap bar">
          {brand}
          <nav aria-label={ts('Main navigation', 'मुख्य मेन्यू')} id="navigation">
            <Link href="/#home">{t('Home', 'होम')}</Link>
            <Link href="/#laws">{t('Six laws', 'छह कानून')}</Link>
            <Link href="/impact" aria-current="page">
              {t('Impact', 'प्रभाव')}
            </Link>
            <Link href="/#features">{t('Features', 'सुविधाएँ')}</Link>
            <Link href="/faq">{t('FAQs', 'सवाल-जवाब')}</Link>
            <Link href="/gallery">{t('Gallery', 'चित्र दीर्घा')}</Link>
            <Link href="/acknowledgements">{t('Gratitude', 'आभार')}</Link>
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
          {mobileNav.map(([iconId, href, label, isActive]) => (
            <Link key={href} href={href} aria-current={isActive ? 'page' : undefined} onClick={() => setMenu(false)}>
              <MobileNavIcon id={iconId} />
              <span>{label}</span>
            </Link>
          ))}
          <Link href="/gallery" onClick={() => setMenu(false)}>
            <MobileNavIcon id="gallery" />
            <span>{t('Gallery', 'चित्र दीर्घा')}</span>
          </Link>
          <Link href="/acknowledgements" onClick={() => setMenu(false)}>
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

      <main id="impact-main" className="impact-page">
        <div className="impact-tricolour-rule" aria-hidden="true" />

        <section className="impact-hero">
          <div className="wrap impact-hero-shell">
            <Link className="gallery-back" href="/">
              <ArrowLeft size={15} strokeWidth={2} aria-hidden="true" />
              <span>{t('Back to Home', 'मुख्य पृष्ठ पर वापस जाएँ')}</span>
            </Link>

            <div className="impact-hero-grid">
              <div className="impact-hero-copy">
                <div className="impact-origin-row">
                  <IndiaFlag className="india-flag impact-flag" width={46} height={31} />
                  <p className="eyebrow">{t('AN INDIAN TECHNOLOGY INITIATIVE', 'एक भारतीय तकनीकी पहल')}</p>
                </div>

                <h1>
                  <span className="impact-line">
                    {t('From the historic city of Chittorgarh.', 'ऐतिहासिक नगरी चित्तौड़गढ़ से।')}
                  </span>
                  <em className="impact-line">
                    {t('Built with purpose. Dedicated to India.', 'उद्देश्यपूर्ण निर्माण। भारत को समर्पित।')}
                  </em>
                  <i className="accent" aria-hidden="true" />
                </h1>

                <p className="impact-subtitle">
                  {t(
                    'From a land celebrated for its courage, sacrifice and enduring heritage emerges a new vision — making legal knowledge more accessible through technology.',
                    'साहस, त्याग और गौरवशाली विरासत के लिए प्रसिद्ध इस भूमि से एक नई दृष्टि का उदय हुआ है — प्रौद्योगिकी के माध्यम से कानूनी ज्ञान को अधिक सुलभ बनाना।'
                  )}
                </p>

                <div className="impact-hero-motto">
                  <span>{t('Born in Chittorgarh. Built for India.', 'चित्तौड़गढ़ में जन्मा। भारत के लिए निर्मित।')}</span>
                </div>
              </div>

              <div className="impact-hero-frame">
                <span className="impact-corner impact-corner-tl" aria-hidden="true" />
                <span className="impact-corner impact-corner-tr" aria-hidden="true" />
                <span className="impact-corner impact-corner-bl" aria-hidden="true" />
                <span className="impact-corner impact-corner-br" aria-hidden="true" />
                <div className="impact-hero-mat">
                  <img
                    src="/fort.webp"
                    width={1729}
                    height={910}
                    alt={ts(
                      'Chittorgarh Fort and Vijay Stambh architectural illustration — ChittorTech heritage artwork',
                      'चित्तौड़गढ़ दुर्ग एवं विजय स्तंभ का ऐतिहासिक वास्तुकला चित्रण — चित्तौड़टेक कलाकृति'
                    )}
                    decoding="async"
                  />
                </div>
                <p className="impact-plate-caption">
                  {t('Chittorgarh Fort & Vijay Stambh · Architectural Heritage Illustration', 'चित्तौड़गढ़ दुर्ग एवं विजय स्तंभ · स्थापत्य विरासत चित्रण')}
                </p>
              </div>
            </div>
          </div>
        </section>

        <section className="impact-chittorgarh impact-reveal" aria-labelledby="chittorgarh-heritage-heading">
          <div className="wrap impact-shell">
            <div className="impact-chittorgarh-editorial">
              <div className="impact-chittorgarh-lead">
                <p className="eyebrow">{t('THE LAND THAT INSPIRES US', 'प्रेरणादायी ऐतिहासिक भूमि')}</p>
                <h2 id="chittorgarh-heritage-heading">
                  {t('Chittorgarh — Where History Inspires the Future.', 'चित्तौड़गढ़ — जहाँ इतिहास भविष्य को प्रेरित करता है।')}
                </h2>

                <blockquote className="impact-chittorgarh-quote">
                  <span>
                    {t(
                      'From the legacy of courage to the future of innovation.',
                      'साहस की विरासत से नवाचार के भविष्य तक।'
                    )}
                  </span>
                </blockquote>

                <div className="impact-chittorgarh-mark">
                  <span className="impact-mark-rule" aria-hidden="true" />
                  <span>
                    {t(
                      'Chittorgarh, Rajasthan · UNESCO Hill Forts Heritage Ecosystem',
                      'चित्तौड़गढ़, राजस्थान · यूनेस्को पहाड़ी दुर्ग विरासत'
                    )}
                  </span>
                </div>
              </div>

              <div className="impact-prose impact-chittorgarh-body">
                <p>
                  {t(
                    'Chittorgarh is more than the birthplace of Nyaya Setu. It is a land whose history embodies courage, resilience, sacrifice and an enduring commitment to honour.',
                    'चित्तौड़गढ़ केवल न्याय सेतु की जन्मभूमि नहीं है। यह एक ऐसी भूमि है, जिसका इतिहास साहस, दृढ़ता, त्याग और स्वाभिमान के प्रति अटूट समर्पण का प्रतीक है।'
                  )}
                </p>
                <p>
                  {t(
                    'From the magnificent Chittorgarh Fort, part of a UNESCO World Heritage Site, to the timeless grandeur of Vijay Stambh, this city continues to inspire generations.',
                    'यूनेस्को विश्व धरोहर स्थल का हिस्सा रहे भव्य चित्तौड़गढ़ दुर्ग से लेकर विजय स्तंभ की कालातीत भव्यता तक, यह नगरी पीढ़ियों को प्रेरित करती आई है।'
                  )}
                </p>
                <p>
                  {t(
                    'Meaningful Indian technology can emerge from historic cities and regional innovation ecosystems — grounded in real public needs, regional clarity, and everyday utility beyond metropolitan hubs.',
                    'सार्थक भारतीय तकनीक केवल महानगरों तक सीमित नहीं है; ऐतिहासिक नगरों और क्षेत्रीय नवाचार केंद्रों से भी जनोपयोगी व भाषाई स्पष्टता से युक्त डिजिटल समाधान जन्म ले सकते हैं।'
                  )}
                </p>
                <p>
                  {t(
                    'Nyaya Setu carries that inspiration into the digital age — transforming the spirit of heritage into a commitment to accessible legal knowledge.',
                    'न्याय सेतु इसी प्रेरणा को डिजिटल युग में आगे बढ़ाते हुए विरासत की भावना को सुलभ कानूनी ज्ञान के प्रति प्रतिबद्धता में परिवर्तित करता है।'
                  )}
                </p>
              </div>
            </div>
          </div>
        </section>

        <section className="impact-stats-band impact-reveal" aria-labelledby="impact-numbers-heading">
          <div className="wrap impact-shell">
            <div className="impact-section-head">
              <p className="eyebrow">{t('IMPACT IN NUMBERS', 'आँकड़ों में पहचान')}</p>
              <h2 id="impact-numbers-heading">
                {t('Structured coverage.', 'सुसंगत विधिक संग्रह।')}{' '}
                <em>{t('Accessible in two languages.', 'दो भाषाओं में सुलभ।')}</em>
              </h2>
            </div>

            <div className="impact-stats-row">
              {IMPACT_STATS.map(({ value, display, tone, Icon, labelEn, labelHi, metaEn, metaHi }) => (
                <article key={labelEn} className={`impact-stat-col is-${tone}`}>
                  <span className="impact-stat-accent" aria-hidden="true" />
                  <div className="impact-stat-top">
                    <span className="impact-stat-ico" aria-hidden="true">
                      <Icon size={20} strokeWidth={1.7} />
                    </span>
                    <strong className="impact-stat-num" data-count={value}>
                      {display}
                    </strong>
                  </div>
                  <h3>{t(labelEn, labelHi)}</h3>
                  <p>{t(metaEn, metaHi)}</p>
                </article>
              ))}
            </div>

            <small className="impact-stats-note">
              {t(
                'Verified product coverage statistics bundled across Nyaya Setu’s six criminal and evidence statutes; not adoption or usage figures.',
                'ये न्याय सेतु में संकलित छह आपराधिक एवं साक्ष्य कानूनों की प्रमाणित सामग्री संख्याएँ हैं, न कि उपयोग या डाउनलोड आँकड़े।'
              )}
            </small>
          </div>
        </section>

        <section className="impact-journey impact-reveal" aria-labelledby="impact-journey-heading">
          <div className="wrap impact-shell">
            <div className="impact-journey-header">
              <div className="impact-journey-intro">
                <p className="eyebrow">{t('OUR EDITORIAL JOURNEY', 'हमारी विकास यात्रा')}</p>
                <h2 id="impact-journey-heading">
                  {t('From a Historic City to a National Vision.', 'एक ऐतिहासिक नगरी से राष्ट्रीय दृष्टि तक।')}
                </h2>
                <p className="impact-journey-lead">
                  {t(
                    'Inspired by the legacy of Chittorgarh, Nyaya Setu brings together heritage, technology and accessible legal knowledge with a vision for a digitally empowered India.',
                    'चित्तौड़गढ़ की विरासत से प्रेरित होकर, न्याय सेतु विरासत, तकनीक और सुलभ विधिक ज्ञान को एक डिजिटल रूप से सशक्त भारत की दृष्टि के साथ जोड़ता है।'
                  )}
                </p>
              </div>

              <figure className="impact-plate-figure impact-journey-visual">
                <div className="impact-plate-frame">
                  <img
                    src="/book.webp"
                    width={1050}
                    height={700}
                    loading="lazy"
                    decoding="async"
                    alt={ts(
                      'Open statutory reference book representing accessible Indian legal knowledge',
                      'सुलभ भारतीय विधिक ज्ञान का प्रतीक खुली हुई संदर्भ पुस्तक'
                    )}
                  />
                </div>
                <figcaption className="impact-plate-caption">
                  {t('Statutory Knowledge · Structured for Digital Access', 'वैधानिक विधिक ज्ञान · डिजिटल पहुँच हेतु संरचित')}
                </figcaption>
              </figure>
            </div>

            <div className="impact-story-grid">
              {JOURNEY_STAGES.map(({ num, titleEn, titleHi, descEn, descHi }) => (
                <article key={num} className="impact-story-stage">
                  <div className="impact-story-top">
                    <span className="impact-story-num">{num}</span>
                    <h3>{t(titleEn, titleHi)}</h3>
                  </div>
                  <p>{t(descEn, descHi)}</p>
                </article>
              ))}
            </div>
          </div>
        </section>

        <section className="impact-vision impact-reveal" aria-labelledby="impact-vision-heading">
          <div className="wrap impact-shell">
            <div className="impact-vision-grid">
              <div className="impact-vision-copy">
                <p className="eyebrow">{t('OUR NATIONAL VISION', 'हमारा राष्ट्रीय दृष्टिकोण')}</p>
                <h2 id="impact-vision-heading">
                  {t(
                    'Legal knowledge should not be a privilege.',
                    'विधिक ज्ञान किसी विशेष वर्ग तक सीमित नहीं होना चाहिए।'
                  )}{' '}
                  <em>{t('It should be accessible to everyone.', 'यह प्रत्येक व्यक्ति के लिए सुलभ होना चाहिए।')}</em>
                </h2>

                <p className="impact-vision-callout">
                  {t(
                    'Technology with purpose. Knowledge without barriers. Innovation for India.',
                    'उद्देश्यपूर्ण तकनीक। बाधारहित ज्ञान। भारत के लिए नवाचार।'
                  )}
                </p>

                <div className="impact-prose">
                  <p>
                    {t(
                      "Nyaya Setu represents ChittorTech's commitment to making India's statutory legal information more accessible through thoughtful technology, bilingual accessibility and intuitive digital experiences.",
                      'न्याय सेतु विचारशील तकनीक, द्विभाषी सुलभता एवं सहज डिजिटल अनुभवों के माध्यम से भारत की वैधानिक विधिक जानकारी को अधिक सुलभ बनाने की चित्तौड़टेक की प्रतिबद्धता का प्रतीक है।'
                    )}
                  </p>
                  <p>
                    {t(
                      'Developed in Chittorgarh, Rajasthan, this initiative carries a vision that extends beyond geographical boundaries — contributing towards a more legally aware and digitally empowered India.',
                      'राजस्थान के चित्तौड़गढ़ में विकसित यह पहल भौगोलिक सीमाओं से परे एक अधिक विधिक रूप से जागरूक एवं डिजिटल रूप से सशक्त भारत के निर्माण में योगदान देने की दृष्टि रखती है।'
                    )}
                  </p>
                </div>
              </div>

              <div className="impact-vision-visuals">
                <figure className="impact-plate-figure">
                  <div className="impact-plate-frame">
                    <img
                      src="/court.webp"
                      width={1705}
                      height={922}
                      loading="lazy"
                      decoding="async"
                      alt={ts(
                        'Supreme Court of India architectural illustration by ChittorTech AI & Creative Team',
                        'चित्तौड़टेक AI एवं रचनात्मक टीम द्वारा भारत के सर्वोच्च न्यायालय का वास्तुकला चित्रण'
                      )}
                    />
                  </div>
                  <figcaption className="impact-plate-caption">
                    {t('Supreme Court of India · Heritage Illustration', 'भारत का सर्वोच्च न्यायालय · कलात्मक चित्रण')}
                  </figcaption>
                </figure>

                <div className="impact-plate-subrow">
                  <figure className="impact-plate-figure">
                    <div className="impact-plate-mini">
                      <img
                        src="/03_historic_parliament_sansad_bhavan.webp"
                        width={1344}
                        height={756}
                        loading="lazy"
                        decoding="async"
                        alt={ts(
                          'Samvidhan Sadan (Historic Parliament of India) architectural illustration',
                          'संविधान सदन (ऐतिहासिक संसद भवन) का वास्तुकला चित्रण'
                        )}
                      />
                    </div>
                    <figcaption className="impact-plate-caption">
                      {t('Samvidhan Sadan', 'संविधान सदन')}
                    </figcaption>
                  </figure>
                  <figure className="impact-plate-figure">
                    <div className="impact-plate-mini">
                      <img
                        src="/heritage/06_constitution_of_india_manuscript.webp"
                        width={1344}
                        height={756}
                        loading="lazy"
                        decoding="async"
                        alt={ts(
                          'Constitution of India illuminated manuscript artistic interpretation',
                          'भारत के संविधान की हस्तलिखित पांडुलिपि का कलात्मक चित्रण'
                        )}
                      />
                    </div>
                    <figcaption className="impact-plate-caption">
                      {t('Constitution Manuscript', 'संविधान पांडुलिपि')}
                    </figcaption>
                  </figure>
                </div>
              </div>
            </div>
          </div>
        </section>

        <section className="impact-pillars impact-reveal" aria-labelledby="impact-pillars-heading">
          <div className="wrap impact-shell">
            <div className="impact-section-head">
              <p className="eyebrow">{t('OUR THREE CORE PILLARS', 'हमारे तीन प्रमुख स्तंभ')}</p>
              <h2 id="impact-pillars-heading">
                {t('Purposeful design.', 'उद्देश्यपूर्ण निर्माण।')}{' '}
                <em>{t('Public utility.', 'जनोपयोगी दृष्टि।')}</em>
              </h2>
            </div>

            <div className="impact-pillars-grid">
              {CORE_PILLARS.map(({ num, tone, Icon, titleEn, titleHi, descEn, descHi }) => (
                <article key={num} className={`impact-pillar is-${tone}`}>
                  <div className="impact-pillar-head">
                    <span className="impact-pillar-num">{num}</span>
                    <span className="impact-pillar-ico" aria-hidden="true">
                      <Icon size={20} strokeWidth={1.7} />
                    </span>
                  </div>
                  <h3>{t(titleEn, titleHi)}</h3>
                  <p>{t(descEn, descHi)}</p>
                </article>
              ))}
            </div>
          </div>
        </section>

        <section className="impact-recognition impact-reveal" id="recognition" aria-labelledby="impact-recognition-heading">
          <div className="wrap impact-shell">
            <div className="impact-recognition-box">
              <figure className="impact-plate-figure">
                <div className="impact-recognition-court">
                  <img
                    src="/01_rajasthan_high_court_jodhpur.webp"
                    width={1344}
                    height={756}
                    loading="lazy"
                    decoding="async"
                    alt={ts(
                      'Rajasthan High Court Jodhpur architectural illustration',
                      'राजस्थान उच्च न्यायालय जोधपुर का वास्तुकला चित्रण'
                    )}
                  />
                </div>
                <figcaption className="impact-plate-caption">
                  {t('Rajasthan High Court, Jodhpur · Judicial Heritage Artwork', 'राजस्थान उच्च न्यायालय, जोधपुर · न्यायिक स्थापत्य चित्रण')}
                </figcaption>
              </figure>

              <div className="impact-recognition-copy">
                <p className="eyebrow">{t('RECOGNITION & FUTURE READINESS', 'मान्यता एवं सत्यापित अभिलेख')}</p>
                <h2 id="impact-recognition-heading">
                  {t('Documented milestones,', 'सुविचारित कदम,')}{' '}
                  <em>{t('published only upon verification.', 'सत्यापन के उपरांत ही प्रकाशन।')}</em>
                </h2>
                <p>
                  {t(
                    'This section is prepared to document launch ceremony photographs, official acknowledgements, institutional adoption notes, verified media features, and authentic testimonials as they are confirmed — maintaining factual accuracy without unverified claims.',
                    'यह अनुभाग शुभारंभ समारोह के छायाचित्र, आधिकारिक आभार, संस्थागत उपयोग, सत्यापित मीडिया उल्लेख और प्रामाणिक अनुभवों को केवल पुष्टि होने पर ही प्रस्तुत करने हेतु तैयार किया गया है — जिससे बिना किसी अपुष्ट दावे के तथ्यात्मक शुचिता बनी रहे।'
                  )}
                </p>

                {VERIFIED_RECOGNITION.length > 0 && (
                  <div className="impact-recognition-list">
                    {VERIFIED_RECOGNITION.map((entry) => (
                      <article key={entry.id} className="impact-recognition-entry">
                        <h3>{t(entry.titleEn, entry.titleHi)}</h3>
                        <p>{t(entry.descEn, entry.descHi)}</p>
                      </article>
                    ))}
                  </div>
                )}
              </div>
            </div>
          </div>
        </section>

        <section className="impact-closing impact-reveal" aria-labelledby="impact-closing-heading">
          <div className="wrap impact-shell">
            <div className="impact-signature-open">
              <div className="impact-signature-flagline" aria-hidden="true">
                <span className="impact-accent-saffron" />
                <IndiaFlag className="india-flag" width={46} height={31} />
                <span className="impact-accent-green" />
              </div>

              <p className="impact-signature-eyebrow">
                {t('FROM CHITTORGARH. FOR INDIA.', 'चित्तौड़गढ़ से। भारत के लिए।')}
              </p>

              <h2 id="impact-closing-heading" className="impact-signature-headline">
                <span className="impact-line">{t('Rooted in Heritage.', 'विरासत से जुड़े।')}</span>
                <span className="impact-line">{t('Driven by Innovation.', 'नवाचार से प्रेरित।')}</span>
                <em className="impact-line">{t('Dedicated to India.', 'भारत को समर्पित।')}</em>
              </h2>

              <p className="impact-signature-pillars">
                {t(
                  'Indian Innovation · Legal Awareness · Digital Empowerment',
                  'भारतीय नवाचार · विधिक जागरूकता · डिजिटल सशक्तिकरण'
                )}
              </p>

              <span className="impact-signature-divider" aria-hidden="true" />

              <p className="impact-signature-made">
                {t('Made in Chittorgarh. Built for India.', 'चित्तौड़गढ़ में निर्मित। भारत के लिए समर्पित।')}
              </p>
              <span className="impact-signature-attr">{t('An initiative by ChittorTech.', 'चित्तौड़टेक की एक पहल।')}</span>

              <div className="impact-closing-actions">
                <a className="tribute-cta" href={PLAY_URL}>
                  <ArrowDownToLine size={16} aria-hidden="true" />
                  <span>{t('Download Nyaya Setu', 'न्याय सेतु डाउनलोड करें')}</span>
                </a>
                <Link className="impact-gratitude-link" href="/acknowledgements">
                  <Landmark size={15} strokeWidth={1.8} aria-hidden="true" />
                  <span>{t('Read Chittorgarh Police Gratitude', 'चित्तौड़गढ़ पुलिस के प्रति आभार देखें')}</span>
                  <ArrowRight size={15} strokeWidth={1.8} aria-hidden="true" />
                </Link>
              </div>
            </div>

            <div className="ack-disclaimer impact-disclaimer" role="note">
              <p>
                {t(
                  'Nyaya Setu is an independent educational and legal-reference platform developed by ChittorTech. It is not a government-owned application and does not claim official endorsement, certification, or affiliation with any government body or law enforcement authority.',
                  'न्याय सेतु चित्तौड़टेक द्वारा स्वतंत्र रूप से विकसित एक शैक्षिक एवं विधिक संदर्भ मंच है। यह कोई सरकारी ऐप नहीं है और किसी भी सरकारी विभाग या पुलिस प्राधिकरण से आधिकारिक समर्थन, प्रमाणन अथवा संबद्धता का दावा नहीं करता है।'
                )}
              </p>
            </div>
          </div>
        </section>
      </main>

      <SiteFooter t={t} hi={hi} openPolicy={openPolicy} topHref="#impact-top" brandHref="https://chittortech.in/" />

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
                <h4 key={i}>{t(text.slice(3), (policy.hi[i] || text).replace(/^## /, ''))}</h4>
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
