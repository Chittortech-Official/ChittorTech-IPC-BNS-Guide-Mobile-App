'use client'

import { useEffect, useRef, useState } from 'react'
import {
  ArrowDownToLine,
  ArrowLeft,
  ArrowLeftRight,
  ExternalLink,
  Frame,
  Globe2,
  HelpCircle,
  Home,
  Landmark,
  Layers,
  Menu,
  Plus,
  Scale,
  Search,
  ShieldCheck,
  X,
} from 'lucide-react'
import policy from '../policy.json'
import { SiteFooter } from '../demos'
import { FAQ_ITEMS, PLAY_URL } from '../seo-data'

export default function FaqClient() {
  const [hi, setHi] = useState(false)
  const [menu, setMenu] = useState(false)
  const policyRef = useRef(null)
  const burgerRef = useRef(null)
  const drawerCloseRef = useRef(null)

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
      ? 'अक्सर पूछे गए सवाल | न्याय सेतु — चित्तौड़टेक'
      : 'Frequently Asked Questions | Nyaya Setu by ChittorTech'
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
  ]

  const mobileNav = [
    ['/#home', t('Home', 'होम'), Home],
    ['/#laws', t('Six Laws', 'छह कानून'), Scale],
    ['/#incident', t('Try Search', 'खोजें'), Search],
    ['/#compare', t('Compare Laws', 'कानून मिलान'), ArrowLeftRight],
    ['/#features', t('Features', 'सुविधाएँ'), Layers],
    ['/#privacy', t('Privacy', 'गोपनीयता'), ShieldCheck],
    ['/#sources', t('Official Legal Sources', 'आधिकारिक कानूनी स्रोत'), Landmark],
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

  return (
    <div
      id="faq-top"
      lang={hi ? 'hi' : 'en'}
      onKeyDown={(e) => {
        if (e.key === 'Escape' && menu) {
          setMenu(false)
          burgerRef.current?.focus()
        }
      }}
    >
      <a className="skip" href="#faq-main">
        {t('Skip to FAQ content', 'सवाल-जवाब पर जाएँ')}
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
            <a href="/faq/" aria-current="page">
              {t('FAQs', 'सवाल-जवाब')}
            </a>
            <a href="/gallery">{t('Gallery', 'चित्र दीर्घा')}</a>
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
          <a href="/faq/" aria-current="page" onClick={() => setMenu(false)}>
            <HelpCircle size={18} strokeWidth={1.7} aria-hidden="true" />
            <span>{t('FAQs', 'सवाल-जवाब')}</span>
          </a>
          <a href="/gallery" onClick={() => setMenu(false)}>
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

      <main id="faq-main" className="faq-page">
        <section className="gallery-hero">
          <div className="wrap">
            <div className="gallery-hero-grid">
              <div>
                <a className="gallery-back" href="/">
                  <ArrowLeft size={15} strokeWidth={2} aria-hidden="true" />
                  <span>{t('Back to Home', 'मुख्य पृष्ठ पर वापस जाएँ')}</span>
                </a>
                <p className="eyebrow">{t('COMMON QUESTIONS · HELP & LEGAL OVERVIEW', 'सामान्य प्रश्न · सहायता व विधिक जानकारी')}</p>
                <h1>{t('Frequently Asked Questions', 'अक्सर पूछे जाने वाले सवाल')}</h1>
              </div>
              <div className="gallery-hero-aside">
                <p className="gallery-subtitle">
                  {t(
                    'Everything you need to know about Nyaya Setu, Indian criminal laws, and our independent legal awareness initiative.',
                    'न्याय सेतु, भारतीय आपराधिक कानूनों और हमारी स्वतंत्र विधिक जागरूकता पहल के बारे में आवश्यक जानकारी।'
                  )}
                </p>
                <div className="gallery-notice">
                  <strong>{t('Independent Educational Resource', 'स्वतंत्र शैक्षिक संसाधन')}</strong>
                  <p className="gallery-notice-legal">
                    {t(
                      'Nyaya Setu is an independent educational initiative by ChittorTech. It is not affiliated with, authorized by, or endorsed by the Government of India, Parliament of India, Supreme Court of India, or any judicial institution.',
                      'न्याय सेतु चित्तौड़टेक की एक स्वतंत्र शैक्षिक पहल है। यह भारत सरकार, भारतीय संसद, भारत के सर्वोच्च न्यायालय या किसी भी न्यायिक संस्थान से संबद्ध, अधिकृत या समर्थित नहीं है।'
                    )}
                  </p>
                </div>
              </div>
            </div>
          </div>
        </section>

        <section className="faq-collection" aria-label={t('Questions and answers', 'प्रश्न और उत्तर')}>
          <div className="wrap faq-shell">
            <div className="faq-list">
              {FAQ_ITEMS.map((item, i) => (
                <details key={i}>
                  <summary>
                    <span>{hi ? item.qHi : item.qEn}</span>
                    <Plus size={20} aria-hidden="true" />
                  </summary>
                  <p>{hi ? item.aHi : item.aEn}</p>
                </details>
              ))}
            </div>

            <div className="faq-refs">
              <span>{t('Official Statutory & Institutional References:', 'आधिकारिक वैधानिक एवं संस्थागत संदर्भ:')}</span>
              <a href="https://www.indiacode.nic.in/" target="_blank" rel="noopener noreferrer">
                India Code <ExternalLink size={13} aria-hidden="true" />
              </a>
              <a href="https://www.sci.gov.in/" target="_blank" rel="noopener noreferrer">
                sci.gov.in <ExternalLink size={13} aria-hidden="true" />
              </a>
              <a href="https://sansad.in/" target="_blank" rel="noopener noreferrer">
                sansad.in <ExternalLink size={13} aria-hidden="true" />
              </a>
              <a href="/#compare">{t('Compare Old & New Laws', 'पुराने व नए कानून मिलाएँ')}</a>
              <a href="/gallery">{t('Constitutional Heritage Gallery', 'संवैधानिक विरासत दीर्घा')}</a>
            </div>
          </div>
        </section>
      </main>

      <SiteFooter t={t} openPolicy={openPolicy} topHref="#faq-top" brandHref="https://chittortech.in/" />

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

