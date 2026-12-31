'use client'

import { useEffect, useLayoutEffect, useRef, useState } from 'react'
import Link from 'next/link'
import {
  ArrowDownToLine,
  ArrowLeft,
  ExternalLink,
  Globe2,
  Menu,
  Plus,
  X,
} from 'lucide-react'
import policy from '../policy.json'
import { SiteFooter } from '../demos'
import { Bi, bi, useLanguage } from '../lang-context'
import { MobileNavIcon } from '../mobile-nav-config'
import { FAQ_ITEMS, PLAY_URL } from '../seo-data'

export default function FaqClient() {
  const { hi, toggleLanguage } = useLanguage()
  const [menu, setMenu] = useState(false)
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
  ]

  const mobileNav = [
    ['home', '/#home', t('Home', 'होम')],
    ['laws', '/#laws', t('Six Laws', 'छह कानून')],
    ['impact', '/impact', t('National Impact', 'राष्ट्रीय प्रभाव')],
    ['compare', '/#compare', t('Compare Laws', 'कानून मिलान')],
    ['features', '/#features', t('Features', 'सुविधाएँ')],
    ['privacy', '/#privacy', t('Privacy', 'गोपनीयता')],
    ['sources', '/#sources', t('Official Legal Sources', 'आधिकारिक कानूनी स्रोत')],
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
      id="faq-top"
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
          <nav aria-label={ts('Main navigation', 'मुख्य मेन्यू')} id="navigation">
            {navItems.map(([href, label]) => (
              <Link key={href} href={href}>
                {label}
              </Link>
            ))}
            <Link href="/faq" aria-current="page">
              {t('FAQs', 'सवाल-जवाब')}
            </Link>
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
            <Link key={href} href={href} onClick={() => setMenu(false)}>
              <MobileNavIcon id={iconId} />
              <span>{label}</span>
            </Link>
          ))}
          <Link href="/faq" aria-current="page" onClick={() => setMenu(false)}>
            <MobileNavIcon id="faq" />
            <span>{t('FAQs', 'सवाल-जवाब')}</span>
          </Link>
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

      <main id="faq-main" className="faq-page">
        <section className="gallery-hero">
          <div className="wrap">
            <div className="gallery-hero-grid">
              <div>
                <Link className="gallery-back" href="/">
                  <ArrowLeft size={15} strokeWidth={2} aria-hidden="true" />
                  <span>{t('Back to Home', 'मुख्य पृष्ठ पर वापस जाएँ')}</span>
                </Link>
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

        <section className="faq-collection" aria-label={ts('Questions and answers', 'प्रश्न और उत्तर')}>
          <div className="wrap faq-shell">
            <div className="faq-list">
              {FAQ_ITEMS.map((item, i) => (
                <details key={i}>
                  <summary>
                    <span>{t(item.qEn, item.qHi)}</span>
                    <Plus size={20} aria-hidden="true" />
                  </summary>
                  <p>{t(item.aEn, item.aHi)}</p>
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
              <Link href="/#compare">{t('Compare Old & New Laws', 'पुराने व नए कानून मिलाएँ')}</Link>
              <Link href="/gallery">{t('Constitutional Heritage Gallery', 'संवैधानिक विरासत दीर्घा')}</Link>
            </div>
          </div>
        </section>
      </main>

      <SiteFooter t={t} hi={hi} openPolicy={openPolicy} topHref="#faq-top" brandHref="https://chittortech.in/" />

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

