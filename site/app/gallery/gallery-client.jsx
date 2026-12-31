'use client'

import { useCallback, useEffect, useRef, useState } from 'react'
import {
  ArrowDownToLine,
  ArrowLeft,
  ArrowLeftRight,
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
import { SiteFooter } from '../demos'
import { GALLERY_ITEMS } from './gallery-items'

const PLAY_URL = 'https://play.google.com/store/apps/details?id=com.chittortech.police_legal_assistant'

export default function GalleryClient() {
  const [hi, setHi] = useState(false)
  const [menu, setMenu] = useState(false)
  const [lightboxIdx, setLightboxIdx] = useState(-1)
  const [closing, setClosing] = useState(false)
  const policyRef = useRef(null)
  const burgerRef = useRef(null)
  const drawerCloseRef = useRef(null)
  const lightboxCloseRef = useRef(null)
  const lastTriggerRef = useRef(null)
  const touchStartRef = useRef(null)
  const closeTimerRef = useRef(null)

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

  const openLightbox = useCallback((idx, trigger) => {
    if (closeTimerRef.current) clearTimeout(closeTimerRef.current)
    lastTriggerRef.current = trigger
    setClosing(false)
    setLightboxIdx(idx)
  }, [])

  const closeLightbox = useCallback(() => {
    if (closing || lightboxIdx < 0) return
    const reduced = typeof window !== 'undefined' && window.matchMedia?.('(prefers-reduced-motion: reduce)').matches
    if (reduced) {
      setLightboxIdx(-1)
      setClosing(false)
      requestAnimationFrame(() => lastTriggerRef.current?.focus())
      return
    }
    setClosing(true)
    closeTimerRef.current = setTimeout(() => {
      setLightboxIdx(-1)
      setClosing(false)
      requestAnimationFrame(() => lastTriggerRef.current?.focus())
    }, 180)
  }, [closing, lightboxIdx])

  useEffect(() => () => {
    if (closeTimerRef.current) clearTimeout(closeTimerRef.current)
  }, [])

  const stepLightbox = useCallback((dir) => {
    setLightboxIdx((cur) => (cur < 0 ? 0 : (cur + dir + GALLERY_ITEMS.length) % GALLERY_ITEMS.length))
  }, [])

  const onLightboxTouchStart = (e) => {
    const touch = e.changedTouches?.[0]
    if (touch) touchStartRef.current = { x: touch.clientX, y: touch.clientY }
  }

  const onLightboxTouchEnd = (e) => {
    const start = touchStartRef.current
    const touch = e.changedTouches?.[0]
    touchStartRef.current = null
    if (!start || !touch) return
    const dx = touch.clientX - start.x
    const dy = touch.clientY - start.y
    if (Math.abs(dx) > 44 && Math.abs(dx) > Math.abs(dy) * 1.2) {
      stepLightbox(dx < 0 ? 1 : -1)
    }
  }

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
    ['/faq/', t('FAQs', 'सवाल-जवाब')],
  ]

  const mobileNav = [
    ['/#home', t('Home', 'होम'), Home],
    ['/#laws', t('Six Laws', 'छह कानून'), Scale],
    ['/#incident', t('Try Search', 'खोजें'), Search],
    ['/#compare', t('Compare Laws', 'कानून मिलान'), ArrowLeftRight],
    ['/#features', t('Features', 'सुविधाएँ'), Layers],
    ['/#privacy', t('Privacy', 'गोपनीयता'), ShieldCheck],
    ['/#sources', t('Official Legal Sources', 'आधिकारिक कानूनी स्रोत'), Landmark],
    ['/faq/', t('FAQs', 'सवाल-जवाब'), HelpCircle],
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
                <div className="gallery-notice">
                  <strong>{t('A Creative Initiative by ChittorTech', 'चित्तौड़टेक की एक रचनात्मक पहल')}</strong>
                  <p>
                    {t(
                      'Meticulously crafted by ChittorTech’s AI & Creative Team, celebrating India’s legal and constitutional heritage through architectural detail, artistic excellence, and modern technology.',
                      'चित्तौड़टेक की AI एवं रचनात्मक टीम द्वारा वास्तुकला की बारीकियों, कलात्मक उत्कृष्टता और आधुनिक तकनीक के माध्यम से भारत की विधिक एवं संवैधानिक विरासत को समर्पित विशेष चित्र संग्रह।'
                    )}
                  </p>
                  <p className="gallery-notice-legal">
                    {t(
                      'Presented for educational and cultural appreciation. Nyaya Setu is an independent initiative, not affiliated with or endorsed by the institutions depicted.',
                      'शैक्षिक एवं सांस्कृतिक उद्देश्य से प्रस्तुत। न्याय सेतु एक स्वतंत्र पहल है, जिसका दर्शाए गए संस्थानों से कोई आधिकारिक संबंध या समर्थन नहीं है।'
                    )}
                  </p>
                </div>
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
                    onClick={(e) => openLightbox(idx, e.currentTarget)}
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

      <SiteFooter t={t} openPolicy={openPolicy} topHref="#gallery-top" brandHref="https://chittortech.in/" />

      {activeItem && (
        <div
          className={`lightbox-backdrop${closing ? ' is-closing' : ''}`}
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
                  <ChevronLeft size={19} />
                </button>
                <button
                  type="button"
                  className="lightbox-nav"
                  aria-label={t('Next artwork', 'अगली कलाकृति')}
                  onClick={() => stepLightbox(1)}
                >
                  <ChevronRight size={19} />
                </button>
                <button ref={lightboxCloseRef} type="button" className="lightbox-close" aria-label={closeLabel} onClick={closeLightbox}>
                  <X size={19} />
                </button>
              </div>
            </div>

            <div className="lightbox-body">
              <div className="lightbox-frame" onTouchStart={onLightboxTouchStart} onTouchEnd={onLightboxTouchEnd}>
                <img
                  key={activeItem.id}
                  src={activeItem.src}
                  alt={hi ? activeItem.altHi : activeItem.altEn}
                  width={activeItem.width}
                  height={activeItem.height}
                />
              </div>

              <div className="lightbox-caption">
                <h3 id="lightbox-title">{hi ? activeItem.nameHi : activeItem.nameEn}</h3>
                <p className="gallery-dates">{hi ? activeItem.datesHi : activeItem.datesEn}</p>
                <p className="lightbox-desc">{hi ? activeItem.introHi : activeItem.introEn}</p>
                <div className="lightbox-meta-foot">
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
