'use client'

import { useEffect, useLayoutEffect, useRef, useState } from 'react'
import Link from 'next/link'
import { ArrowDownToLine, ArrowLeft, Globe2, Menu, ShieldCheck, X } from 'lucide-react'
import policy from '../policy.json'
import { SiteFooter } from '../demos'
import { Bi, bi, useLanguage } from '../lang-context'
import { MobileNavIcon } from '../mobile-nav-config'
import { PLAY_URL } from '../seo-data'

function renderInlineLinks(text) {
  const tokens = text.split(/(https:\/\/[^\s]+|contact@chittortech\.in)/g)
  return tokens.map((part, idx) => {
    if (part === 'contact@chittortech.in') {
      return (
        <a key={idx} href="mailto:contact@chittortech.in">
          contact@chittortech.in
        </a>
      )
    }
    if (part.startsWith('https://')) {
      const clean = part.replace(/[.,;)]+$/, '')
      const suffix = part.slice(clean.length)
      return (
        <span key={idx}>
          <a href={clean} target="_blank" rel="noopener noreferrer">
            {clean}
          </a>
          {suffix}
        </span>
      )
    }
    return part
  })
}

export default function PrivacyPolicyClient() {
  const { hi, toggleLanguage } = useLanguage()
  const [menu, setMenu] = useState(false)
  const rootRef = useRef(null)
  const burgerRef = useRef(null)
  const drawerCloseRef = useRef(null)

  const t = bi
  const ts = (en, hindi) => (hi ? hindi : en)
  const closeLabel = ts('Close', 'बंद करें')

  useLayoutEffect(() => {
    document.documentElement.dataset.lang = hi ? 'hi' : 'en'
    document.documentElement.lang = hi ? 'hi' : 'en'
    document.title = hi
      ? 'गोपनीयता नीति | न्याय सेतु — चित्तौड़टेक'
      : 'Privacy Policy | Nyaya Setu by ChittorTech'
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

  const switchLanguage = (keepMenu = false) => {
    toggleLanguage()
    if (!keepMenu) setMenu(false)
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
    ['privacy', '/privacy-policy', t('Privacy Policy', 'गोपनीयता नीति')],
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
      ref={rootRef}
      id="privacy-top"
      onKeyDown={(e) => {
        if (e.key === 'Escape' && menu) {
          setMenu(false)
          burgerRef.current?.focus()
        }
      }}
    >
      <a className="skip" href="#privacy-main">
        {t('Skip to privacy policy', 'गोपनीयता नीति पर जाएँ')}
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
          {mobileNav.map(([iconId, href, label]) => (
            <Link
              key={href}
              href={href}
              aria-current={href === '/privacy-policy' ? 'page' : undefined}
              onClick={() => setMenu(false)}
            >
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

      <main id="privacy-main" className="faq-page">
        <section className="gallery-hero">
          <div className="wrap">
            <div className="gallery-hero-grid">
              <div>
                <Link className="gallery-back" href="/">
                  <ArrowLeft size={15} strokeWidth={2} aria-hidden="true" />
                  <span>{t('Back to Home', 'मुख्य पृष्ठ पर वापस जाएँ')}</span>
                </Link>
                <p className="eyebrow">{t('PRIVACY BY DESIGN · DATA TRANSPARENCY', 'डिज़ाइन से ही गोपनीयता · डेटा पारदर्शिता')}</p>
                <h1>{t('Privacy Policy', 'गोपनीयता नीति')}</h1>
              </div>
              <div className="gallery-hero-aside">
                <p className="gallery-subtitle">
                  {t(
                    'Official privacy policy for NyayaSetu by ChittorTech (Android app & legal reference platform) covering IPC, BNS, CrPC, BNSS, IEA, and BSA.',
                    'न्यायसेतु बाय चित्तौड़टेक (एंड्रॉयड ऐप और विधिक संदर्भ मंच) की आधिकारिक गोपनीयता नीति — IPC, BNS, CrPC, BNSS, IEA और BSA सहित।'
                  )}
                </p>
                <div className="gallery-notice">
                  <strong>
                    <ShieldCheck size={16} style={{ verticalAlign: 'text-bottom', marginRight: 6 }} aria-hidden="true" />
                    {t('Offline-First · No Accounts · No Ads', 'ऑफ़लाइन-प्रथम · न खाता · न विज्ञापन')}
                  </strong>
                  <p className="gallery-notice-legal">
                    {t(
                      'NyayaSetu by ChittorTech is an independent educational resource. Package ID: com.chittortech.police_legal_assistant · Contact: contact@chittortech.in',
                      'न्यायसेतु बाय चित्तौड़टेक एक स्वतंत्र शैक्षिक संसाधन है। पैकेज ID: com.chittortech.police_legal_assistant · संपर्क: contact@chittortech.in'
                    )}
                  </p>
                </div>
              </div>
            </div>
          </div>
        </section>

        <section className="faq-collection" aria-label={ts('Privacy Policy Details', 'गोपनीयता नीति का विवरण')}>
          <div className="wrap ack-shell policybody" style={{ paddingBlock: 8 }}>
            {policy.en.map((enLine, i) => {
              const hiLine = policy.hi[i] || enLine
              if (enLine.startsWith('## ')) {
                return (
                  <h2 key={i} style={{ marginTop: 28, marginBottom: 10 }}>
                    {t(enLine.slice(3), hiLine.replace(/^## /, ''))}
                  </h2>
                )
              }
              return (
                <p key={i}>
                  {t(renderInlineLinks(enLine), renderInlineLinks(hiLine))}
                </p>
              )
            })}
          </div>
        </section>
      </main>

      <SiteFooter
        t={t}
        hi={hi}
        openPolicy={() => rootRef.current?.scrollIntoView({ behavior: 'smooth' })}
        topHref="#privacy-top"
        brandHref="https://chittortech.in/"
      />
    </div>
  )
}

