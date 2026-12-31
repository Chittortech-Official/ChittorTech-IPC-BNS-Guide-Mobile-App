'use client'

import { useEffect, useRef, useState } from 'react'

const MILESTONES = [
  {
    year: '1860',
    yearHi: '1860',
    shortEn: 'IPC',
    shortHi: 'IPC',
    titleEn: 'Indian Penal Code (IPC)',
    titleHi: 'भारतीय दंड संहिता (IPC)',
    metaEn: 'Act 45 of 1860 · Enacted 6 Oct 1860 · Commenced 1 Jan 1862',
    metaHi: 'अधिनियम 45, 1860 · अधिनियमित 6 अक्तूबर 1860 · लागू 1 जनवरी 1862',
    descEn: 'Established India’s foundational substantive criminal code defining offences and punishments for over sixteen decades.',
    descHi: 'भारत की मूल आपराधिक संहिता, जिसने सोलह दशकों से अधिक समय तक अपराधों और दंड के प्रावधानों को परिभाषित किया।',
    isNew: false,
  },
  {
    year: '1872',
    yearHi: '1872',
    shortEn: 'IEA',
    shortHi: 'IEA',
    titleEn: 'Indian Evidence Act (IEA)',
    titleHi: 'भारतीय साक्ष्य अधिनियम (IEA)',
    metaEn: 'Act 1 of 1872 · Enacted 15 Mar 1872 · Commenced 1 Sep 1872',
    metaHi: 'अधिनियम 1, 1872 · अधिनियमित 15 मार्च 1872 · लागू 1 सितंबर 1872',
    descEn: 'Codified uniform rules of relevancy, admissibility, burden of proof, and examination of witnesses before courts.',
    descHi: 'न्यायालयों में तथ्यों की सुसंगति, ग्राह्यता, प्रमाण का भार और साक्षियों की परीक्षा के एकसमान नियम स्थापित किए।',
    isNew: false,
  },
  {
    year: '1973',
    yearHi: '1973',
    shortEn: 'CrPC',
    shortHi: 'CrPC',
    titleEn: 'Code of Criminal Procedure (CrPC)',
    titleHi: 'दंड प्रक्रिया संहिता (CrPC)',
    metaEn: 'Act 2 of 1974 · Enacted 25 Jan 1974 · Commenced 1 Apr 1974',
    metaHi: 'अधिनियम 2, 1974 · अधिनियमित 25 जनवरी 1974 · लागू 1 अप्रैल 1974',
    descEn: 'Consolidated criminal investigation, arrest safeguards, bail, trial procedure, and appellate mechanisms across India.',
    descHi: 'देश भर में आपराधिक अन्वेषण, गिरफ्तारी सुरक्षा उपाय, जमानत, विचारण और अपील की प्रक्रिया को समेकित किया।',
    isNew: false,
  },
  {
    year: '2023',
    yearHi: '2023',
    shortEn: 'BNS · BNSS · BSA',
    shortHi: 'BNS · BNSS · BSA',
    titleEn: 'Enactment of BNS, BNSS & BSA',
    titleHi: 'BNS, BNSS व BSA का अधिनियमन',
    metaEn: 'Acts 45, 46 & 47 of 2023 · Presidential Assent 25 Dec 2023',
    metaHi: 'अधिनियम 45, 46 व 47 (2023) · राष्ट्रपति स्वीकृति 25 दिसंबर 2023',
    descEn: 'Enacted Bharatiya Nyaya Sanhita, Bharatiya Nagarik Suraksha Sanhita, and Bharatiya Sakshya Adhiniyam to replace IPC, CrPC, and IEA.',
    descHi: 'IPC, CrPC और IEA के स्थान पर भारतीय न्याय संहिता, भारतीय नागरिक सुरक्षा संहिता और भारतीय साक्ष्य अधिनियम अधिनियमित हुए।',
    isNew: true,
  },
  {
    year: '1 Jul 2024',
    yearHi: '1 जुलाई 2024',
    shortEn: 'Commencement',
    shortHi: 'प्रारम्भ तिथि',
    titleEn: 'Commencement of the new criminal laws',
    titleHi: 'नए आपराधिक कानून लागू',
    metaEn: 'MHA Gazette Notification S.O. 850(E) (23 Feb 2024) · Statutory Exceptions Apply',
    metaHi: 'गृह मंत्रालय राजपत्र अधिसूचना S.O. 850(E) (23 फरवरी 2024) · वैधानिक अपवादों के अधीन',
    descEn: 'BNS, BNSS, and BSA came into force on 1 July 2024, subject to statutory exceptions — notably excluding Section 106(2) of BNS at commencement.',
    descHi: '1 जुलाई 2024 से BNS, BNSS और BSA पूरे देश में लागू हुए, वैधानिक अपवादों के अधीन (प्रारंभ में BNS की धारा 106(2) को छोड़कर)।',
    isNew: true,
  },
]

export function LegalTimeline({ t, hi }) {
  const [selected, setSelected] = useState(4)
  const [visible, setVisible] = useState(false)
  const secRef = useRef(null)

  useEffect(() => {
    const el = secRef.current
    if (!el) return
    if (typeof IntersectionObserver === 'undefined') {
      setVisible(true)
      return
    }
    const io = new IntersectionObserver(
      (entries) => {
        if (entries[0]) setVisible(entries[0].isIntersecting)
      },
      { threshold: 0.12 }
    )
    io.observe(el)
    return () => io.disconnect()
  }, [])

  const active = MILESTONES[selected]

  return (
    <section ref={secRef} id="timeline" className={`timeline-section${visible ? ' is-visible' : ''}`} aria-labelledby="timeline-heading">
      <div className="wrap">
        <div className="timeline-header">
          <div>
            <p className="eyebrow">{t('CHRONOLOGY OF CRIMINAL LAW', 'आपराधिक कानून का कालक्रम')}</p>
            <h2 id="timeline-heading">
              {t('From legacy to', 'पुरानी व्यवस्था से')} <em>{t('a new era.', 'नए युग की ओर।')}</em>
            </h2>
          </div>
          <div className="timeline-art">
            <img
              src="/01_rajasthan_high_court_jodhpur.webp"
              alt={
                hi
                  ? 'चित्तौड़टेक AI एवं रचनात्मक टीम द्वारा राजस्थान उच्च न्यायालय, जोधपुर का वास्तुकला चित्रण'
                  : 'Architectural illustration of Rajasthan High Court, Jodhpur by ChittorTech AI & Creative Team'
              }
              loading="lazy"
              decoding="async"
              width={1344}
              height={756}
            />
          </div>
        </div>

        <div className="timeline-track-wrap">
          <svg className="timeline-svg-h" viewBox="0 0 1000 4" fill="none" aria-hidden="true" preserveAspectRatio="none">
            <line x1="100" y1="2" x2="900" y2="2" stroke="#dcd4c4" strokeWidth="2" />
            <line className="timeline-line-draw" x1="100" y1="2" x2="700" y2="2" stroke="#a34e2d" strokeWidth="2.5" pathLength="100" />
            <line className="timeline-line-gold" x1="700" y1="2" x2="900" y2="2" stroke="#d5943f" strokeWidth="2.8" pathLength="100" />
          </svg>

          <svg className="timeline-svg-v" viewBox="0 0 4 400" fill="none" aria-hidden="true" preserveAspectRatio="none">
            <line x1="2" y1="18" x2="2" y2="382" stroke="#dcd4c4" strokeWidth="2" />
            <line className="timeline-line-draw-v" x1="2" y1="18" x2="2" y2="290" stroke="#a34e2d" strokeWidth="2.5" pathLength="100" />
            <line className="timeline-line-gold-v" x1="2" y1="290" x2="2" y2="382" stroke="#d5943f" strokeWidth="2.8" pathLength="100" />
          </svg>

          <div className="timeline-nodes" role="tablist" aria-label={hi ? 'कानूनी पड़ाव' : 'Legal milestones'}>
            {MILESTONES.map((m, idx) => (
              <button
                key={m.year}
                type="button"
                role="tab"
                aria-selected={selected === idx}
                className={`timeline-node node-${idx}${m.isNew ? ' is-era' : ''}`}
                onClick={() => setSelected(idx)}
              >
                <svg className={`timeline-marker node-${idx}`} width="24" height="24" viewBox="0 0 24 24" fill="none" aria-hidden="true">
                  <circle cx="12" cy="12" r="8.5" fill="#fcf7ed" stroke={m.isNew ? '#d5943f' : '#a34e2d'} strokeWidth="1.9" />
                  <circle cx="12" cy="12" r="3.8" fill={m.isNew ? '#d5943f' : '#102944'} />
                </svg>
                <span className="timeline-node-copy">
                  <span className="timeline-year">{t(m.year, m.yearHi)}</span>
                  <strong className="timeline-name">{t(m.titleEn, m.titleHi)}</strong>
                  <small className="timeline-tag">{t(m.shortEn, m.shortHi)}</small>
                </span>
              </button>
            ))}
          </div>
        </div>

        <div className={`timeline-detail${active.isNew ? ' is-era' : ''}`} role="tabpanel" aria-live="polite">
          <div className="timeline-detail-head">
            <span className="timeline-detail-year">{t(active.year, active.yearHi)}</span>
            <h3>{t(active.titleEn, active.titleHi)}</h3>
            <small>{t(active.metaEn, active.metaHi)}</small>
          </div>
          <p>{t(active.descEn, active.descHi)}</p>
        </div>
      </div>
    </section>
  )
}

function PoliceIcon() {
  return (
    <svg width="32" height="32" viewBox="0 0 32 32" fill="none" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <path d="M16 4L25 7.5V15C25 21.5 21.2 26 16 28.5C10.8 26 7 21.5 7 15V7.5L16 4Z" />
      <path d="M16 11L17.4 13.9L20.6 14.3L18.3 16.5L18.8 19.7L16 18.2L13.2 19.7L13.7 16.5L11.4 14.3L14.6 13.9L16 11Z" />
    </svg>
  )
}

function AdvocatesIcon() {
  return (
    <svg width="32" height="32" viewBox="0 0 32 32" fill="none" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <path d="M16 5V26" />
      <path d="M10 26H22" />
      <path d="M7 10H25" />
      <path d="M7 10L4.5 17H9.5L7 10Z" />
      <path d="M25 10L22.5 17H27.5L25 10Z" />
      <path d="M4.5 17C4.5 18.8 5.6 20 7 20C8.4 20 9.5 18.8 9.5 17" />
      <path d="M22.5 17C22.5 18.8 23.6 20 25 20C26.4 20 27.5 18.8 27.5 17" />
    </svg>
  )
}

function StudentsIcon() {
  return (
    <svg width="32" height="32" viewBox="0 0 32 32" fill="none" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <path d="M5 8.5C5 7.7 5.7 7 6.5 7H14C15.1 7 16 7.9 16 9V25C16 24.2 15.1 23.5 14 23.5H6.5C5.7 23.5 5 22.8 5 22V8.5Z" />
      <path d="M27 8.5C27 7.7 26.3 7 25.5 7H18C16.9 7 16 7.9 16 9V25C16 24.2 16.9 23.5 18 23.5H25.5C26.3 23.5 27 22.8 27 22V8.5Z" />
      <path d="M8.5 11.5H13" />
      <path d="M8.5 15.5H13" />
      <path d="M19 11.5H23.5" />
      <path d="M19 15.5H23.5" />
    </svg>
  )
}

function CitizensIcon() {
  return (
    <svg width="32" height="32" viewBox="0 0 32 32" fill="none" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <circle cx="16" cy="10" r="3.5" />
      <path d="M9.5 25V22.5C9.5 19.2 12.4 16.8 16 16.8C19.6 16.8 22.5 19.2 22.5 22.5V25" />
      <circle cx="7.5" cy="13" r="2.3" />
      <path d="M3.5 24.5V22.8C3.5 20.6 5.2 19 7.5 19" />
      <circle cx="24.5" cy="13" r="2.3" />
      <path d="M28.5 24.5V22.8C28.5 20.6 26.8 19 24.5 19" />
    </svg>
  )
}

const AUDIENCE = [
  {
    titleEn: 'Police Officers',
    titleHi: 'पुलिस अधिकारी',
    descEn: 'Quick access to statutory provisions and old-to-new section correspondence.',
    descHi: 'संवैधानिक प्रावधानों और पुरानी से नई धाराओं के मिलान तक त्वरित पहुँच।',
    Icon: PoliceIcon,
  },
  {
    titleEn: 'Legal Professionals',
    titleHi: 'विधिक पेशेवर',
    descEn: 'Explore and compare criminal law provisions.',
    descHi: 'आपराधिक कानून के प्रावधानों को खोजें और उनकी तुलना करें।',
    Icon: AdvocatesIcon,
  },
  {
    titleEn: 'Law Students',
    titleHi: 'विधि विद्यार्थी',
    descEn: 'Study the evolution and structure of Indian criminal laws.',
    descHi: 'भारतीय आपराधिक कानूनों के विकास और संरचना का अध्ययन करें।',
    Icon: StudentsIcon,
  },
  {
    titleEn: 'Citizens',
    titleHi: 'नागरिक',
    descEn: 'Understand and explore legal provisions in Hindi and English.',
    descHi: 'हिंदी और अंग्रेज़ी में कानूनी प्रावधानों को सरलता से समझें।',
    Icon: CitizensIcon,
  },
]

export function AudienceSection({ t }) {
  const [shown, setShown] = useState(false)
  const [inView, setInView] = useState(false)
  const secRef = useRef(null)

  useEffect(() => {
    const el = secRef.current
    if (!el) return
    if (typeof IntersectionObserver === 'undefined') {
      setShown(true)
      setInView(true)
      return
    }
    const io = new IntersectionObserver(
      (entries) => {
        const hit = Boolean(entries[0]?.isIntersecting)
        setInView(hit)
        if (hit) setShown(true)
      },
      { threshold: 0.12 }
    )
    io.observe(el)
    return () => io.disconnect()
  }, [])

  return (
    <section ref={secRef} id="audience" className={`audience-section${shown ? ' is-shown' : ''}${inView ? ' is-visible' : ''}`} aria-labelledby="audience-heading">
      <div className="wrap">
        <p className="eyebrow">{t('DESIGNED FOR EVERYONE', 'सभी के लिए उपयोगी')}</p>
        <h2 id="audience-heading">
          {t('Law,', 'कानून,')} <em>{t('for everyone.', 'सबके लिए।')}</em>
        </h2>

        <div className="audience-grid">
          {AUDIENCE.map(({ titleEn, titleHi, descEn, descHi, Icon }, idx) => (
            <article className="audience-item" style={{ '--idx': idx }} key={titleEn}>
              <div className="audience-icon">
                <Icon />
              </div>
              <h3>{t(titleEn, titleHi)}</h3>
              <p>{t(descEn, descHi)}</p>
            </article>
          ))}
        </div>
      </div>
    </section>
  )
}

