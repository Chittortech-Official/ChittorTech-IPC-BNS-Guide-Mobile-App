'use client'

import { Converter, Stats, Finder, Trust, SiteFooter } from './demos'
import { SectionComparison, LegalSources } from './compare'
import { LegalTimeline, AudienceSection } from './phase2'
import { WifiOff } from 'lucide-react'
import policy from './policy.json'
import { PLAY_URL } from './seo-data'
import { useEffect, useLayoutEffect, useRef, useState } from 'react'
import Link from 'next/link'
import { preload } from 'react-dom'
import { Bi, bi, useLanguage } from './lang-context'
import { MobileNavIcon } from './mobile-nav-config'
import { ArrowDownToLine, Menu, Plus, QrCode, ArrowRight, BookOpen, Scale, Search, Columns2, Globe2, Languages, X } from 'lucide-react'
import gsap from 'gsap'
import { ScrollTrigger } from 'gsap/ScrollTrigger'
import { useGSAP } from '@gsap/react'

gsap.registerPlugin(useGSAP, ScrollTrigger)
const play = PLAY_URL
const icons = [Search, Columns2, Languages, BookOpen, WifiOff]

function Bridge() {
  return <svg className="bridge" viewBox="0 0 540 240" fill="none" stroke="currentColor" aria-hidden>
    <defs>
      <clipPath id="bridge-clip"><rect x="0" y="0" width="540" height="240" /></clipPath>
      <linearGradient id="sunlit" x1="0" x2="1" y1="0" y2="0">
        <stop stopColor="#bc6634" stopOpacity="0" /><stop offset=".65" stopColor="#d28a38" /><stop offset="1" stopColor="#f0b04b" />
      </linearGradient>
    </defs>
    <g clipPath="url(#bridge-clip)">
      {Array.from({ length: 8 }, (_, i) => <path className="river" key={i} d={`M-240 ${201 + i * 5} q60 -10 120 0${' t120 0'.repeat(8)}`} opacity={0.68 - i * .065} />)}
      {[0, 180, 360].map(x => <g className="stone" key={x} transform={`translate(${x} 0)`}>
        {Array.from({ length: 5 }, (_, i) => <path key={i} pathLength="1" className="curve" d={`M${8 + i * 3} 202 V170 A${82 - i * 3} ${82 - i * 3} 0 0 1 ${172 - i * 3} 170 V202`} />)}
        {Array.from({ length: 23 }, (_, i) => <path key={i} d={`M${i * 8 + 2} 76 V${168 - Math.sqrt(Math.max(0, 82 ** 2 - (i * 8 - 88) ** 2))}`} opacity=".45" />)}
        <path d="M0 66H180 M0 70H180 M0 76H180 M0 53H180" />
        <path className="arch-light" d="M14 202V170A76 76 0 0 1 166 170V202" stroke="#df902f" strokeWidth="3.5" strokeLinecap="round" pathLength="100" strokeDasharray="31 169" opacity="0" />
      </g>)}
      <path className="deck-light" d="M-160 70h155" stroke="url(#sunlit)" strokeWidth="4" strokeLinecap="round" opacity="0" />
      {[180, 360].map(x => <g key={x} transform={`translate(${x} 0)`}><path d="M-14 66V46H14V66 M-17 46H17L13 42H-13Z M-12 42C-12 30 -5 31 0 22C5 31 12 30 12 42 M0 22V12 M-8 66V46 M8 66V46" /></g>)}
    </g>
  </svg>
}

function PlayButton() {
  return <a className="play" href={play}>
    <svg width="30" height="34" viewBox="0 0 30 34" aria-hidden>
      <path fill="#41bcf5" d="M2 1L18 17 2 33Q0 32 0 30V4Q0 2 2 1" />
      <path fill="#3ed38c" d="M2 1Q3 0 6 2L23 12 18 17Z" />
      <path fill="#ffcd43" d="M23 12L29 15Q31 17 29 19L23 22 18 17Z" />
      <path fill="#ff5357" d="M2 33Q3 34 6 32L23 22 18 17Z" />
    </svg>
    <span><small><Bi en="GET IT ON" hi="यहाँ से पाएँ" /></small>Google Play</span>
  </a>
}

export default function HomeClient() {
  preload('/court.webp', { as: 'image', fetchPriority: 'high' })
  const { hi, toggleLanguage } = useLanguage()
  const [pair, setPair] = useState(0)
  const [menu, setMenu] = useState(false)
  const [active, setActive] = useState(0)
  const openPolicy = () => { policyRef.current.showModal(); policyRef.current.scrollTop = 0 }
  const [section, setSection] = useState('home')
  const policyRef = useRef(null)
  const switchLanguage = (keepMenu = false) => {
    toggleLanguage()
    if (!keepMenu) setMenu(false)
  }
  useEffect(() => {
    const track = () => {
      const limit = Math.max(120, innerHeight * .28)
      const inGratitude = document.querySelector('.gratitude')?.getBoundingClientRect().top <= limit
      if (inGratitude) { setSection(''); return }
      const current = ['sources', 'privacy', 'features', 'compare', 'incident', 'laws'].find(id => document.getElementById(id)?.getBoundingClientRect().top <= limit)
      setSection(current || 'home')
    }
    const onResize = () => {
      track()
      if (innerWidth > 950) setMenu(false)
    }
    track()
    window.addEventListener('scroll', track, { passive: true })
    window.addEventListener('resize', onResize)
    return () => { window.removeEventListener('scroll', track); window.removeEventListener('resize', onResize) }
  }, [])
  useEffect(() => {
    document.body.style.overflow = menu ? 'hidden' : ''
    return () => { document.body.style.overflow = '' }
  }, [menu])
  const dialog = useRef(null)
  const root = useRef(null)
  const burgerRef = useRef(null)
  const drawerCloseRef = useRef(null)
  const loaded = useRef(false)
  useEffect(() => {
    if (menu) drawerCloseRef.current?.focus()
  }, [menu])
  useEffect(() => {
    const id = requestAnimationFrame(() => ScrollTrigger.refresh())
    return () => cancelAnimationFrame(id)
  }, [active])
  useLayoutEffect(() => {
    document.documentElement.dataset.lang = hi ? 'hi' : 'en'
    document.documentElement.lang = hi ? 'hi' : 'en'
    document.title = hi ? 'न्याय सेतु | चित्तौड़टेक — BNS, BNSS, BSA, IPC, CrPC व IEA गाइड' : 'Nyaya Setu by ChittorTech — IPC, BNS, CrPC, BNSS, IEA & BSA Guide'
    if (loaded.current && !matchMedia('(prefers-reduced-motion: reduce)').matches)
      gsap.fromTo('main,footer', { opacity: .72 }, { opacity: 1, duration: .36, overwrite: true })
    if (loaded.current) ScrollTrigger.refresh()
    loaded.current = true
  }, [hi])
  const refreshScrollTriggers = () => { requestAnimationFrame(() => ScrollTrigger.refresh()) }
  useEffect(() => {
    const els = document.querySelectorAll('.eyebrow, #compare h2, #timeline h2, #audience h2, #features h2, #sources h2, .trust h2')
    if (typeof IntersectionObserver === 'undefined') {
      els.forEach(el => el.classList.add('is-revealed'))
      return
    }
    const io = new IntersectionObserver(entries => {
      entries.forEach(e => {
        if (e.isIntersecting) {
          e.target.classList.add('is-revealed')
          io.unobserve(e.target)
        }
      })
    }, { rootMargin: '80px 0px 80px 0px', threshold: 0 })
    els.forEach(el => {
      if (el.getBoundingClientRect().top <= innerHeight) el.classList.add('is-revealed')
      else io.observe(el)
    })
    return () => io.disconnect()
  }, [hi])
  useGSAP(() => {
    const mm = gsap.matchMedia()
    mm.add('(prefers-reduced-motion: no-preference)', () => {
      gsap.timeline({ defaults: { ease: 'power3.out' } })
        .from('.art', { scale: 1.055, opacity: .2, duration: 1.25 })
        .from('.hero .eyebrow,h1 > span,h1 > em,.intro,.ctas,.soon', { opacity: 0, y: 18, stagger: .075, duration: .63 }, 0)
        .from('.pair', { opacity: 0, y: 12, stagger: .07, duration: .48 }, .37)
      gsap.from('.bar .brand,header nav a,.actions', { y: -9, opacity: 0, duration: .55, stagger: .055, clearProps: 'opacity,transform' })
      gsap.from('.accent', { scaleX: 0, transformOrigin: 'left', duration: 1.1, delay: .5, ease: 'power3.out' })
      gsap.timeline({ scrollTrigger: { trigger: '.gratitude', start: 'top 86%', once: true } })
        .from('.fort', { opacity: 0, duration: 1.1, ease: 'power2.out' })
        .from('.tribute>*', { y: 14, opacity: 0, stagger: .12, duration: .65, ease: 'power2.out' }, .05)
        .from('.honour i', { scaleX: 0, transformOrigin: 'left', duration: .8 }, .2)
      gsap.from('.bottom>*', { y: 12, stagger: .065, duration: .55, scrollTrigger: { trigger: 'footer', start: 'top 96%', once: true } })
      gsap.to('.progress', { scaleX: 1, ease: 'none', scrollTrigger: { scrub: true, start: 0, end: 'max' } })
      gsap.to('.art', { yPercent: 5, ease: 'none', scrollTrigger: { trigger: '.hero', start: 'top top', end: 'bottom top', scrub: true } })
      gsap.utils.toArray('.endcta').forEach(el => gsap.from(el, { opacity: .1, y: 24, duration: .55, scrollTrigger: { trigger: el, start: 'top 98%', once: true } }))
      const flow = gsap.timeline({ paused: true, repeat: -1 })
      flow.set('.arch-light,.deck-light', { opacity: 1 }).to('.arch-light', { attr: { 'stroke-dashoffset': -105 }, startAt: { attr: { 'stroke-dashoffset': 34 } }, opacity: 1, duration: 2.6, stagger: 1.32, ease: 'none' }, 0)
        .to('.deck-light', { x: 710, opacity: 1, duration: 4.95, ease: 'none' }, .31)
      const water = gsap.utils.toArray('.river').map((line, i) => gsap.fromTo(line,
        { x: -30 * i }, { x: 240 - 30 * i, duration: 5 + i * .68, ease: 'none', repeat: -1, paused: true }))
      const bridgeEl = document.querySelector('.bridge')
      let bridgeIO
      if (bridgeEl && typeof IntersectionObserver !== 'undefined') {
        bridgeIO = new IntersectionObserver(entries => {
          const activeBridge = Boolean(entries[0]?.isIntersecting);
          [flow, ...water].forEach(anim => anim.paused(!activeBridge))
        }, { threshold: 0.05 })
        bridgeIO.observe(bridgeEl)
      }
      gsap.from('.book img', { y: 24, opacity: 0, scrollTrigger: { trigger: '.finder', start: 'top 85%', once: true }, duration: .85 })
      gsap.from('.trust article', { y: 15, opacity: 0, stagger: .13, scrollTrigger: { trigger: '.trust', start: 'top 85%', once: true } })
      gsap.from('.honour img', { scale: .86, scrollTrigger: { trigger: '.honour', start: 'top 90%', once: true }, duration: .7 })
      return () => bridgeIO?.disconnect()
    })
    mm.add('(min-width: 951px) and (prefers-reduced-motion: no-preference)', () => {
      gsap.from('.bridge .stone', { y: 16, opacity: 0, stagger: .1, duration: .8, scrollTrigger: { trigger: '.bridge', start: 'top 92%', once: true } })
    })
    mm.add('(max-width: 950px) and (prefers-reduced-motion: no-preference)', () => {
      const bridgeEl = document.querySelector('.bridge')
      if (!bridgeEl) return
      let revealed = false
      const playStones = () => {
        if (revealed) return
        revealed = true
        gsap.fromTo('.bridge .stone', { opacity: 0 }, { opacity: 1, stagger: .08, duration: .55, ease: 'power2.out', clearProps: 'opacity' })
      }
      if (bridgeEl.getBoundingClientRect().top <= innerHeight) {
        playStones()
        return
      }
      if (typeof IntersectionObserver === 'undefined') {
        playStones()
        return
      }
      const io = new IntersectionObserver(entries => {
        if (entries.some(e => e.isIntersecting)) {
          playStones()
          io.disconnect()
        }
      }, { threshold: 0.05 })
      io.observe(bridgeEl)
      return () => io.disconnect()
    })
    return () => mm.revert()
  }, { scope: root })
  useGSAP(() => {
    if (matchMedia('(prefers-reduced-motion: reduce)').matches) return
    gsap.from('.lawname', { y: 12, opacity: 0, stagger: .09, duration: .48, ease: 'power2.out' })
    gsap.from('.join', { scaleX: 0, transformOrigin: 'left', duration: .52 })
  }, { scope: root, dependencies: [pair, hi], revertOnUpdate: true })
  useGSAP(() => {
    if (matchMedia('(prefers-reduced-motion: reduce)').matches) return
    if (menu) {
      const drawerLinks = root.current?.querySelectorAll('.mobile-drawer.open .mobile-drawer-links a')
      if (drawerLinks?.length) gsap.from(drawerLinks, { x: -12, opacity: .2, stagger: .04, duration: .28, clearProps: 'opacity,transform' })
    }
    const pairSvg = root.current?.querySelector('.pair[aria-pressed=true] svg')
    if (pairSvg) gsap.fromTo(pairSvg, { x: -7 }, { x: 0, duration: .5, ease: 'back.out(2)' })
  }, { scope: root, dependencies: [pair, menu], revertOnUpdate: true })
  const t = bi
  const ts = (en, hindi) => hi ? hindi : en
  const close = ts('Close', 'बंद करें')
  const nav = [['#home', 'home', t('Home', 'होम')], ['#laws', 'laws', t('Six laws', 'छह कानून')], ['/impact', null, t('Impact', 'प्रभाव')], ['#features', 'features', t('Features', 'सुविधाएँ')]]
  const mobileNav = [
    ['home', '#home', t('Home', 'होम')],
    ['laws', '#laws', t('Six Laws', 'छह कानून')],
    ['impact', '/impact', t('National Impact', 'राष्ट्रीय प्रभाव')],
    ['compare', '#compare', t('Compare Laws', 'कानून मिलान')],
    ['features', '#features', t('Features', 'सुविधाएँ')],
    ['privacy', '#privacy', t('Privacy', 'गोपनीयता')],
    ['sources', '#sources', t('Official Legal Sources', 'आधिकारिक कानूनी स्रोत')],
  ]
  const brand = <a className="brand" href="https://chittortech.in/" aria-label={ts("ChittorTech", "चित्तौड़टेक")}>
    <span className="logo"><img src="/ct-tab-192.png" alt="" width="52" height="52" /></span>
    <span>{t('ChittorTech', 'चित्तौड़टेक')}<small>{t('Nyaya Setu', 'न्याय सेतु')}</small></span>
  </a>
  const laws = [
    [t('Offences and penalties', 'अपराध और दंड'), 'IPC', 'BNS', t('Indian Penal Code', 'भारतीय दंड संहिता'), t('Bharatiya Nyaya Sanhita', 'भारतीय न्याय संहिता'), '1860'],
    [t('Criminal procedure', 'आपराधिक प्रक्रिया'), 'CrPC', 'BNSS', t('Code of Criminal Procedure', 'दंड प्रक्रिया संहिता'), t('Bharatiya Nagarik Suraksha Sanhita', 'भारतीय नागरिक सुरक्षा संहिता'), '1973'],
    [t('Evidence', 'साक्ष्य'), 'IEA', 'BSA', t('Indian Evidence Act', 'भारतीय साक्ष्य अधिनियम'), t('Bharatiya Sakshya Adhiniyam', 'भारतीय साक्ष्य अधिनियम'), '1872']
  ]
  const current = laws[pair]
  const features = [
    [t('Incident search', 'घटना से खोजें'), t('Find relevant sections', 'संबंधित धाराएँ देखें'), t('Start with an incident', 'घटना से शुरुआत करें'), t('Search by incident to find sections worth reading, even if you don’t know the section number.', 'धारा संख्या याद नहीं है? घटना के आधार पर खोजें और उससे जुड़ी धाराएँ पढ़ें।')],
    [t('Section mapping', 'धारा मिलान'), t('From IPC to BNS', 'IPC से BNS तक'), t('Follow a familiar section', 'परिचित धारा से शुरुआत करें'), t('Start with an IPC section and look up the corresponding BNS provision. Read the wording carefully, as the two provisions may differ.', 'IPC की किसी धारा से शुरुआत करें और BNS में उससे संबंधित प्रावधान देखें। दोनों के शब्दों में अंतर हो सकता है, इसलिए ध्यान से पढ़ें।')],
    [t('Bilingual search', 'दो भाषाओं में खोजें'), t('English & Hindi', 'हिन्दी और अंग्रेज़ी'), t('Read in your language', 'अपनी भाषा में पढ़ें'), t('Search for sections in English or Hindi, then read the provisions in your preferred language.', 'अपनी सुविधा के अनुसार हिन्दी या अंग्रेज़ी में धाराएँ खोजें और पढ़ें।')],
    [t('Six laws', 'छह कानून'), '', t('Read the full provision', 'धारा का पूरा पाठ पढ़ें'), t('Check the Act name and year as you read. For example, the Indian Evidence Act dates to 1872 and the Bharatiya Sakshya Adhiniyam to 2023.', 'पढ़ते समय कानून का नाम और वर्ष देख लें। उदाहरण के लिए, साक्ष्य से जुड़े दोनों कानूनों के हिंदी नाम एक जैसे हैं। इन्हें वर्ष 1872 और 2023 से पहचानें।')],
    [t('Offline access', 'ऑफ़लाइन सुविधा'), '', t('Keep reading anywhere', 'जहाँ चाहें, पढ़ें'), t('The app keeps its library on your device so you can consult it without a connection.', 'ऐप में कानून आपके फ़ोन पर सहेजे जाते हैं। नेटवर्क के बिना भी उन्हें पढ़ें।')]
  ]
  return <div ref={root} id="home" onKeyDown={e => { if (e.key === 'Escape' && menu) { setMenu(false); burgerRef.current?.focus() } }}>
    <a className="skip" href="#main">{t('Skip to content', 'मुख्य सामग्री पर जाएँ')}</a>
    <div className="progress" /><header><div className="wrap bar">
      {brand}
      <nav aria-label={ts("Main navigation", "मुख्य मेन्यू")} id="navigation">{nav.map(([href, id, label]) => id ? <a key={href} aria-current={section === id ? 'location' : undefined} href={href}>{label}</a> : <Link key={href} href={href}>{label}</Link>)}<Link href="/faq">{t('FAQs', 'सवाल-जवाब')}</Link><Link href="/gallery">{t('Gallery', 'चित्र दीर्घा')}</Link><Link href="/acknowledgements">{t('Gratitude', 'आभार')}</Link></nav>
      <div className="actions">
        <button type="button" className="language" onClick={() => switchLanguage(false)}><Globe2 size={18} /><Bi en="हिंदी" hi="English" /></button>
        <a className="download" href={play} aria-label={ts('Download app', 'ऐप डाउनलोड करें')}><ArrowDownToLine size={17} /><span>{t('Download app', 'ऐप डाउनलोड करें')}</span></a>
        <button ref={burgerRef} type="button" className="hamburger" aria-expanded={menu} aria-controls="mobile-navigation" aria-label={menu ? close : ts('Menu', 'मेन्यू')} onClick={() => setMenu(!menu)}>{menu ? <X /> : <Menu />}</button>
      </div>
    </div></header>
    {menu && <div className="mobile-backdrop" aria-hidden="true" onClick={() => { setMenu(false); burgerRef.current?.focus() }} />}
    <aside id="mobile-navigation" className={`mobile-drawer${menu ? ' open' : ''}`} aria-label={ts('Mobile navigation', 'मोबाइल मेन्यू')} hidden={!menu}>
      <div className="mobile-drawer-head">
        {brand}
        <button ref={drawerCloseRef} type="button" className="mobile-drawer-close" aria-label={close} onClick={() => { setMenu(false); burgerRef.current?.focus() }}><X size={22} /></button>
      </div>
      <nav className="mobile-drawer-links" aria-label={ts('Site sections', 'वेबसाइट अनुभाग')}>
        {mobileNav.map(([iconId, href, label]) => href.startsWith('#') ? <a key={href} href={href} aria-current={section === iconId ? 'location' : undefined} onClick={() => setMenu(false)}><MobileNavIcon id={iconId} /><span>{label}</span></a> : <Link key={href} href={href} onClick={() => setMenu(false)}><MobileNavIcon id={iconId} /><span>{label}</span></Link>)}
        <Link href="/faq" onClick={() => setMenu(false)}><MobileNavIcon id="faq" /><span>{t('FAQs', 'सवाल-जवाब')}</span></Link>
        <Link href="/gallery" onClick={() => setMenu(false)}><MobileNavIcon id="gallery" /><span>{t('Gallery', 'चित्र दीर्घा')}</span></Link>
        <Link href="/acknowledgements" onClick={() => setMenu(false)}><MobileNavIcon id="gratitude" /><span>{t('Gratitude', 'आभार')}</span></Link>
      </nav>
      <div className="mobile-drawer-foot">
        <div className="mobile-drawer-actions">
          <button type="button" className="language mobile-lang" onClick={() => switchLanguage(true)}><Globe2 size={18} /><Bi en="हिंदी" hi="English" /></button>
          <a className="download mobile-dl" href={play} onClick={() => setMenu(false)}><ArrowDownToLine size={17} /><span>{t('Get on Google Play', 'Google Play से डाउनलोड करें')}</span></a>
        </div>
        <p className="mobile-drawer-tag">{t('Made in Chittorgarh. Built for India.', 'चित्तौड़गढ़ में निर्मित। भारत को समर्पित।')}</p>
      </div>
    </aside>
    <main id="main">
      <section className="hero"><div className="art" aria-hidden="true" />
        <div className="wrap">
          <p className="eyebrow">{t('ChittorTech • Legal reference', 'चित्तौड़टेक की प्रस्तुति')}</p>
          <h1><span>{t('Nyaya Setu', 'न्याय सेतु')}</span><em>{t('Six laws, one app.', 'छह कानून, एक ऐप।')}</em><i className="accent" aria-hidden="true" /></h1>
          <p className="intro">{t('Search by incident, compare IPC and BNS sections, and read the law in Hindi or English. Free, with no ads.', 'घटना लिखकर संबंधित धाराएँ खोजें। पुरानी और नई धाराओं का मिलान करें और हिंदी या अंग्रेज़ी में पढ़ें।')}</p>
          <div className="ctas"><PlayButton /><button type="button" className="qr" onClick={() => dialog.current?.showModal()}><QrCode size={23} />{t('Scan QR code', 'QR कोड देखें')}</button></div>
          <p className="soon">{t('Free  ·  Ad-free  ·  iOS coming soon', 'निःशुल्क   ·   बिना विज्ञापन   ·   iOS पर जल्द')}</p>
        </div>
      </section>
      <section id="laws" aria-label={ts('Six laws', 'छह कानून')}>
        <div className="band"><div className="wrap pairs">
          {laws.map(([title, left, right], i) => <button type="button" key={left} aria-pressed={pair === i} aria-controls="lawdetail" className="pair" onClick={() => { setPair(i); const r = document.getElementById('laws')?.getBoundingClientRect(); if (r && (r.top < 70 || r.top > innerHeight - 120)) document.getElementById('laws').scrollIntoView({ block: 'start' }) }}><small>{title}</small><b>{left} <ArrowRight size={24} strokeWidth={1.3} /> {right}</b></button>)}
        </div></div>
        <div className="wrap detail" id="lawdetail" aria-live="polite">
          <div className="lawname"><small>{current[1]} · {current[5]}</small>{current[3]}</div>
          <div className="join" aria-hidden="true" />
          <div className="lawname"><small>{current[2]} · 2023</small>{current[4]}</div>
        </div>
        <Converter key={pair} t={t} hi={hi} pair={pair} current={current} />
      </section>
      <Stats t={t} /><Finder hi={hi} t={t} /><SectionComparison t={t} hi={hi} onLayoutChange={refreshScrollTriggers} /><LegalTimeline t={t} hi={hi} /><AudienceSection t={t} />
      <section id="features" className="wrap split">
        <div className="sticky">
          <p className="eyebrow">{t('Features', 'विशेषताएँ')}</p>
          <h2>{t('Search, compare,', 'खोजें, मिलाएँ,')}<br /><em>{t('read.', 'पढ़ें।')}</em></h2>
          <Bridge />
        </div>
        <div className="library">{features.map((f, i) => { const Icon = icons[i]; return <div className="featureRow" key={i}><button type="button" aria-expanded={active === i} aria-controls={'info' + i} onClick={() => setActive(active === i ? -1 : i)}><Icon size={23} /><span>{f[0]}</span><Plus size={19} /></button><div id={'info' + i} hidden={active !== i}><p>{f[3]}</p></div></div> })}</div>
      </section>
      <Trust t={t} open={openPolicy} /><LegalSources t={t} />
      <section className="endcta wrap"><h2>{t('Get Nyaya Setu', 'न्याय सेतु डाउनलोड करें')}</h2><PlayButton /></section>
      <section className="gratitude" aria-labelledby="thanks-title">
        <div className="fort" aria-hidden="true" />
        <div className="wrap">
          <div className="tribute">
            <div className="honour"><img width="84" height="84" loading="lazy" decoding="async" src="/rajasthan-police.png" alt={ts('Rajasthan Police', 'राजस्थान पुलिस')} /><span>{t('With gratitude from ChittorTech', 'चित्तौड़टेक की ओर से')}<i /></span></div>
            <h2 id="thanks-title">{t('Special thanks to', 'चित्तौड़गढ़ पुलिस का')}<br /><em>{t('Chittorgarh Police', 'विशेष आभार')}</em></h2>
            <p>{t('We are grateful to the officers of Chittorgarh Police for the time they gave us and the practical insights they shared as we built Nyaya Setu.', 'न्याय सेतु के निर्माण के दौरान चित्तौड़गढ़ पुलिस के अधिकारियों ने हमें अपना समय दिया, अपने अनुभव साझा किए और हमारा मार्गदर्शन किया।')}</p>
            <p>{t('Your guidance helped us understand how people look up the law in everyday situations. Thank you for helping us make Nyaya Setu more useful.', 'आपके सुझावों से हमें समझने में मदद मिली कि रोज़मर्रा की परिस्थितियों में लोग कानून की जानकारी कैसे खोजते हैं। न्याय सेतु को और उपयोगी बनाने में आपके सहयोग के लिए हृदय से धन्यवाद।')}</p>
            <small className="caution">{t('This acknowledgement reflects gratitude for practical user feedback only and does not imply official police endorsement or affiliation.', 'यह आभार केवल व्यावहारिक सुझावों के लिए है और किसी पुलिस या सरकारी विभाग के आधिकारिक समर्थन का संकेत नहीं है।')}</small>
            <Link className="tribute-cta" href="/acknowledgements">{t('Read Full Acknowledgement →', 'पूरा आभार संदेश पढ़ें →')}</Link>
          </div>
        </div>
      </section>
    </main>
    <SiteFooter t={t} hi={hi} openPolicy={openPolicy} topHref="#home" brandHref="https://chittortech.in/" />
    <dialog ref={policyRef} className="policy" aria-labelledby="policy-title" onClick={e => { if (e.target === policyRef.current) policyRef.current.close() }}>
      <div><div className="policybar"><h3 id="policy-title">{t('Privacy policy', 'गोपनीयता नीति')}</h3><button type="button" onClick={() => switchLanguage(false)}><Bi en="हिंदी" hi="English" /></button><button type="button" aria-label={close} onClick={() => policyRef.current.close()}><X /></button></div>
        <div className="policybody">
          {policy.en.map((text, i) => text.startsWith('## ') ? <h4 key={i}>{t(text.slice(3), (policy.hi[i] || text).replace(/^## /, ''))}</h4> : <p key={i}>{t(text.replace(/^- /, ''), (policy.hi[i] || text).replace(/^- /, ''))}</p>)}
        </div></div>
    </dialog>
    <dialog ref={dialog} aria-labelledby="qr-title" onClick={e => { if (e.target === dialog.current) dialog.current.close() }}>
      <div><button type="button" aria-label={close} onClick={() => dialog.current?.close()}><X /></button>
        <h3 id="qr-title">{t('Get Nyaya Setu', 'न्याय सेतु डाउनलोड करें')}</h3>
        <p>{t('Scan with your Android camera to open Google Play.', 'Google Play खोलने के लिए Android कैमरे से स्कैन करें।')}</p>
        <img src="/qr.svg" loading="lazy" decoding="async" alt={ts('Google Play QR code', 'Google Play QR कोड')} width="220" height="220" />
        <small className="caution qrurl">play.google.com · com.chittortech.police_legal_assistant</small>
        <PlayButton /></div>
    </dialog>
  </div>
}

