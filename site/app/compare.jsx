'use client'

import { useEffect, useMemo, useRef, useState } from 'react'
import { ArrowRight, BookMarked, ChevronLeft, ChevronRight, ExternalLink, Landmark, ScrollText, Search, X } from 'lucide-react'

const PAIRS = [
  { id: 0, oldShort: 'IPC', oldYear: '1860', newShort: 'BNS', newYear: '2023', oldNameEn: 'Indian Penal Code', oldNameHi: 'भारतीय दंड संहिता', newNameEn: 'Bharatiya Nyaya Sanhita', newNameHi: 'भारतीय न्याय संहिता', samples: ['302', '378', '420', '124A'] },
  { id: 1, oldShort: 'CrPC', oldYear: '1973', newShort: 'BNSS', newYear: '2023', oldNameEn: 'Code of Criminal Procedure', oldNameHi: 'दंड प्रक्रिया संहिता', newNameEn: 'Bharatiya Nagarik Suraksha Sanhita', newNameHi: 'भारतीय नागरिक सुरक्षा संहिता', samples: ['154', '41', '125', '438'] },
  { id: 2, oldShort: 'IEA', oldYear: '1872', newShort: 'BSA', newYear: '2023', oldNameEn: 'Indian Evidence Act', oldNameHi: 'भारतीय साक्ष्य अधिनियम', newNameEn: 'Bharatiya Sakshya Adhiniyam', newNameHi: 'भारतीय साक्ष्य अधिनियम', samples: ['65B', '45', '27', '113B'] },
]

// Verified initial preview subset from assets/db/chittortech_legal.db (replaced seamlessly once /mappings.json loads)
const INITIAL_ROWS = [
  [0, '302', 'Punishment for murder', 'हत्या के लिए दण्ड', '103(1)', 'Punishment for murder', 'हत्या के लिए दण्ड', 'one_to_many', 'IPC Section 302 maps primarily to BNS 103(1) for individual murder, while BNS 103(2) introduces a separate sub-section for murder by a group of five or more persons.', 'IPC धारा 302 मुख्यतः BNS 103(1) से संबंधित है, जबकि BNS 103(2) समूह द्वारा हत्या का नया उप-प्रावधान जोड़ता है।'],
  [0, '378', 'Theft', 'चोरी', '303', 'Theft. (Change)', 'चोरी', 'many_to_one', 'NCRB Sankalan (Table1_BNS_to_IPC & Table2_IPC_to_BNS): 303. Theft. (Change) 303(1) <-> 378. Theft.', 'NCRB संकलन (Table1_BNS_to_IPC & Table2_IPC_to_BNS)): 303. चोरी। (परिवर्तन) 303(1) <-> 378. चोरी।'],
  [0, '124A', 'Sedition — Whoever, by words, either spoken or written, or by signs, or by', 'राजद्रोह', '', '', '', 'repealed_or_omitted', 'Sedition under IPC 124A has been repealed/omitted in BNS; BNS Section 152 introduces a distinct provision concerning acts endangering sovereignty, unity and integrity of India.', 'IPC 124A (राजद्रोह) को BNS में निरस्त किया गया है; BNS धारा 152 में भारत की संप्रभुता से संबंधित नया प्रावधान है।'],
  [1, '154', 'Information in cognizable cases', 'संज्ञेय मामलों में इत्तिला', '173', 'Information in cognizable cases.', 'संज्ञेय मामलों में इत्तिला', 'partial', 'BNSS Section 173 corresponds to CrPC 154 and adds Zero FIR, electronic FIR (e-FIR) within 3 days, and preliminary inquiry provisions.', 'BNSS धारा 173, CrPC 154 से संबंधित है और इसमें ज़ीरो FIR व ई-FIR के नए प्रावधान जुड़े हैं।'],
  [2, '65B', 'Admissibility of electronic records', 'इलेक्ट्रॉनिक अभिलेखों की ग्राह्यता', '63', 'Admissibility of electronic records.', 'इलेक्ट्रॉनिक अभिलेखों की ग्राह्यता', 'partial', 'BSA Section 63 corresponds to IEA Section 65B, broadening electronic evidence admissibility and requiring a certificate in the Schedule.', 'BSA धारा 63, IEA धारा 65B के समतुल्य है जिसमें इलेक्ट्रॉनिक अभिलेखों की ग्राह्यता का विस्तार किया गया है।'],
]

const TYPE_LABELS = {
  one_to_one: ['One-to-One', 'एक-से-एक'],
  one_to_many: ['One-to-Many', 'एक-से-अनेक'],
  many_to_one: ['Many-to-One', 'अनेक-से-एक'],
  partial: ['Modified / Partial', 'आंशिक / संशोधित'],
  new_provision: ['New in 2023 Code', 'नया प्रावधान (2023)'],
  repealed_or_omitted: ['No Direct Equivalent', 'सीधा समतुल्य नहीं'],
}

function scoreRow(row, q) {
  const sNum = row[1].toLowerCase()
  const tNum = row[4].toLowerCase()
  if (sNum === q) return 0
  if (tNum === q) return 1
  if (sNum.startsWith(q + '(')) return 2
  if (tNum.startsWith(q + '(')) return 3
  if (sNum.startsWith(q)) return 4
  if (tNum.startsWith(q)) return 5
  if (`${row[2]} ${row[3]} ${row[5]} ${row[6]}`.toLowerCase().includes(q)) return 6
  if (`${row[8]} ${row[9]}`.toLowerCase().includes(q)) return 7
  return 99
}

export function SectionComparison({ t, hi, onLayoutChange }) {
  const [pairIdx, setPairIdx] = useState(0)
  const [query, setQuery] = useState('')
  const [rows, setRows] = useState(INITIAL_ROWS)
  const [loadedFull, setLoadedFull] = useState(false)
  const [loading, setLoading] = useState(false)
  const [loadFailed, setLoadFailed] = useState(false)
  const [page, setPage] = useState(0)
  const [isMobile, setIsMobile] = useState(false)
  const secRef = useRef(null)
  const fetchedRef = useRef(false)

  useEffect(() => {
    if (typeof window === 'undefined' || !window.matchMedia) return
    const mq = window.matchMedia('(max-width: 768px)')
    const sync = () => setIsMobile(mq.matches)
    sync()
    mq.addEventListener('change', sync)
    return () => mq.removeEventListener('change', sync)
  }, [])

  const loadDataset = () => {
    if (fetchedRef.current) return
    fetchedRef.current = true
    setLoading(true)
    fetch('/mappings.json')
      .then((r) => {
        if (!r.ok) throw new Error('HTTP ' + r.status)
        return r.json()
      })
      .then((data) => {
        if (Array.isArray(data) && data.length > 0) {
          setRows(data)
          setLoadedFull(true)
        }
      })
      .catch(() => {
        setLoadFailed(true)
        fetchedRef.current = false
      })
      .finally(() => setLoading(false))
  }

  useEffect(() => {
    const el = secRef.current
    if (!el) return
    if (typeof IntersectionObserver === 'undefined') {
      loadDataset()
      return
    }
    const io = new IntersectionObserver(
      (entries) => {
        if (entries.some((e) => e.isIntersecting)) {
          loadDataset()
          io.disconnect()
        }
      },
      { rootMargin: '250px 0px' }
    )
    io.observe(el)
    return () => io.disconnect()
  }, [])

  const pair = PAIRS[pairIdx]
  const ts = (en, hindi) => (hi ? hindi : en)
  const cleanQuery = query.replace(/^(sec(tion)?|धारा)\s*/i, '').trim().toLowerCase()

  const matches = useMemo(() => {
    if (!cleanQuery) return []
    const byPair = rows.filter((r) => r[0] === pairIdx)
    return byPair
      .map((r) => ({ r, s: scoreRow(r, cleanQuery) }))
      .filter((x) => x.s < 99)
      .sort((a, b) => a.s - b.s)
      .map((x) => x.r)
  }, [rows, pairIdx, cleanQuery])

  const perPage = isMobile ? 1 : 4
  const totalPages = Math.max(1, Math.ceil(matches.length / perPage))
  const safePage = Math.min(page, totalPages - 1)
  const startIdx = safePage * perPage
  const visibleMatches = matches.slice(startIdx, startIdx + perPage)

  useEffect(() => {
    setPage(0)
  }, [isMobile])

  useEffect(() => {
    onLayoutChange?.()
  }, [cleanQuery, pairIdx, visibleMatches.length, safePage, isMobile, loadedFull, onLayoutChange])

  return (
    <section ref={secRef} id="compare" className="compare-section" aria-labelledby="compare-heading">
      <div className="wrap compare-shell">
        <div className="compare-header">
          <div>
            <p className="eyebrow">{t('OLD LAW · NEW LAW', 'पुराना कानून · नया कानून')}</p>
            <h2 id="compare-heading">
              {t('The law has changed.', 'कानून बदल गया है।')}
              <br />
              <em>{t('Find the corresponding legal provision.', 'संबंधित कानूनी प्रावधान खोजें।')}</em>
            </h2>
          </div>

          <div className="compare-tabs" role="tablist" aria-label={ts('Select law comparison pair', 'कानून मिलान चुनें')}>
            {PAIRS.map((p) => (
              <button
                key={p.id}
                type="button"
                role="tab"
                aria-selected={pairIdx === p.id}
                className="compare-tab"
                onClick={() => {
                  setPairIdx(p.id)
                  setPage(0)
                  loadDataset()
                }}
              >
                {p.oldShort} <ArrowRight size={15} strokeWidth={1.6} aria-hidden="true" /> {p.newShort}
              </button>
            ))}
          </div>
        </div>

        <div className="compare-workspace">
          <div className="compare-main">
            <div className="compare-controls">
          <div className="compare-search-row">
            <div className="compare-input-wrap">
              <Search size={18} aria-hidden="true" />
              <input
                type="search"
                className="bi-en"
                value={query}
                maxLength={80}
                onFocus={loadDataset}
                onChange={(e) => {
                  setQuery(e.target.value)
                  setPage(0)
                  loadDataset()
                }}
                aria-label={ts('Search by section number or legal keyword', 'धारा संख्या या कानूनी शब्द से खोजें')}
                placeholder={`Search ${pair.oldShort} / ${pair.newShort} section or keyword (e.g. ${pair.samples[0]}, theft)`}
              />
              <input
                type="search"
                className="bi-hi"
                lang="hi"
                value={query}
                maxLength={80}
                onFocus={loadDataset}
                onChange={(e) => {
                  setQuery(e.target.value)
                  setPage(0)
                  loadDataset()
                }}
                aria-label={ts('Search by section number or legal keyword', 'धारा संख्या या कानूनी शब्द से खोजें')}
                placeholder={`${pair.oldShort} / ${pair.newShort} धारा संख्या या शब्द लिखें (जैसे ${pair.samples[0]}, चोरी)`}
              />
              {query && (
                <button
                  type="button"
                  className="compare-clear"
                  aria-label={ts('Clear search', 'खोज साफ़ करें')}
                  onClick={() => {
                    setQuery('')
                    setPage(0)
                  }}
                >
                  <X size={16} />
                </button>
              )}
            </div>
            <div className="compare-samples">
              <small>{t('Examples:', 'उदाहरण:')}</small>
              {pair.samples.map((s) => (
                <button
                  key={s}
                  type="button"
                  aria-pressed={query.trim().toLowerCase() === s.toLowerCase()}
                  onClick={() => {
                    setQuery(s)
                    setPage(0)
                    loadDataset()
                  }}
                >
                  {pair.oldShort} {s}
                </button>
              ))}
            </div>
          </div>
        </div>

        <div className="compare-status" aria-live="polite">
          {loading && <span>{t('Loading verified correspondence dataset…', 'सत्यापित धारा मिलान डेटा लोड हो रहा है…')}</span>}
          {!loading && loadFailed && (
            <span>{t('Full dataset unavailable right now; showing initial examples.', 'पूरा डेटा अभी लोड नहीं हो सका; प्रारंभिक उदाहरण दिख रहे हैं।')}</span>
          )}
          {!loading && cleanQuery && (
            <span>
              {t(
                `${matches.length} verified correspondence${matches.length === 1 ? '' : 's'} in ${pair.oldShort} ↔ ${pair.newShort}`,
                `${pair.oldShort} ↔ ${pair.newShort} में ${matches.length} सत्यापित मिलान`
              )}
            </span>
          )}
        </div>

        {!cleanQuery ? (
          <div className="compare-idle">
            <strong>{t(`${pair.oldNameEn} → ${pair.newNameEn}`, `${pair.oldNameHi} → ${pair.newNameHi}`)}</strong>
            <p>
              {t(
                `Enter any section number or legal topic above, or choose a quick example to compare verified ${pair.oldShort} and ${pair.newShort} provisions (${loadedFull ? rows.filter((r) => r[0] === pairIdx).length : '1,294'} total verified records).`,
                `सत्यापित ${pair.oldShort} व ${pair.newShort} प्रावधानों की तुलना के लिए ऊपर कोई धारा संख्या या विषय लिखें, या ऊपर दिए उदाहरण चुनें।`
              )}
            </p>
          </div>
        ) : visibleMatches.length === 0 ? (
          <div className="compare-empty" role="status">
            <strong>{t('No verified correspondence found', 'कोई सत्यापित मिलान नहीं मिला')}</strong>
            <p>
              {t(
                `No record matched “${query.trim()}” in ${pair.oldShort} ↔ ${pair.newShort}. Not every legacy provision has a direct new equivalent; check the section number, switch Act pair, or verify with India Code.`,
                `“${query.trim()}” के लिए ${pair.oldShort} ↔ ${pair.newShort} में कोई मिलान नहीं मिला। हर पुरानी धारा का सीधा नया समतुल्य होना आवश्यक नहीं है; धारा संख्या जाँचें या इंडिया कोड देखें।`
              )}
            </p>
          </div>
        ) : (
          <div className="compare-results">
            {visibleMatches.map((r, idx) => {
              const [, sNum, sEn, sHi, tNum, tEn, tHi, mType, expEn, expHi] = r
              const badge = TYPE_LABELS[mType] || [mType, mType]
              return (
                <article className="compare-card" key={`${sNum}-${tNum}-${mType}-${idx}`}>
                  <div className="compare-grid">
                    <div className={`compare-side${!sNum ? ' is-missing' : ''}`}>
                      <small>
                        {pair.oldShort} · {pair.oldYear} · {t(pair.oldNameEn, pair.oldNameHi)}
                      </small>
                      {sNum ? (
                        <>
                          <strong>{t(`Section ${sNum}`, `धारा ${sNum}`)}</strong>
                          <p>{t(sEn, sHi || sEn)}</p>
                        </>
                      ) : (
                        <>
                          <strong>{t('New provision in 2023 Code', '2023 संहिता में नया प्रावधान')}</strong>
                          <p>{t('No direct standalone legacy section.', 'पूर्व संहिता में कोई सीधा एकल समतुल्य नहीं।')}</p>
                        </>
                      )}
                    </div>

                    <div className="compare-mid">
                      <span className={`compare-badge badge-${mType}`}>{t(badge[0], badge[1])}</span>
                      <ArrowRight size={18} strokeWidth={1.5} aria-hidden="true" />
                    </div>

                    <div className={`compare-side${!tNum ? ' is-missing' : ''}`}>
                      <small>
                        {pair.newShort} · {pair.newYear} · {t(pair.newNameEn, pair.newNameHi)}
                      </small>
                      {tNum ? (
                        <>
                          <strong>{t(`Section ${tNum}`, `धारा ${tNum}`)}</strong>
                          <p>{t(tEn, tHi || tEn)}</p>
                        </>
                      ) : (
                        <>
                          <strong>{t('No direct equivalent', 'सीधा समतुल्य नहीं')}</strong>
                          <p>{t('Omitted, repealed, or restructured in the new Act.', 'नए कानून में निरस्त, विलोपित या पुनर्गठित।')}</p>
                        </>
                      )}
                    </div>
                  </div>
                  {(expEn || expHi) && <p className="compare-note">{t(expEn || expHi, expHi || expEn)}</p>}
                </article>
              )
            })}
          </div>
        )}

        {matches.length > perPage && (
          <nav className="compare-pagination" aria-label={ts('Comparison results pagination', 'तुलना परिणाम पृष्ठ')}>
            <button
              type="button"
              className="compare-page-btn"
              disabled={safePage === 0}
              aria-label={ts('Previous result', 'पिछला मिलान')}
              onClick={() => setPage((p) => Math.max(0, p - 1))}
            >
              <ChevronLeft size={17} strokeWidth={1.8} aria-hidden="true" />
              <span className="compare-page-label">{t('Prev', 'पिछला')}</span>
            </button>
            <span className="compare-page-info" aria-live="polite">
              {perPage === 1
                ? t(`${safePage + 1} of ${matches.length}`, `${matches.length} में से ${safePage + 1}`)
                : t(
                    `${startIdx + 1}–${Math.min(startIdx + perPage, matches.length)} of ${matches.length}`,
                    `${matches.length} में से ${startIdx + 1}–${Math.min(startIdx + perPage, matches.length)}`
                  )}
            </span>
            <button
              type="button"
              className="compare-page-btn"
              disabled={safePage >= totalPages - 1}
              aria-label={ts('Next result', 'अगला मिलान')}
              onClick={() => setPage((p) => Math.min(totalPages - 1, p + 1))}
            >
              <span className="compare-page-label">{t('Next', 'अगला')}</span>
              <ChevronRight size={17} strokeWidth={1.8} aria-hidden="true" />
            </button>
          </nav>
        )}

            <small className="caution compare-disclaimer">
              {t(
                'Verified correspondence dataset extracted from Nyaya Setu’s offline reference database (1,294 records). Wording and scope may differ; consult official Gazette / India Code publications before legal reliance.',
                'यह मिलान न्याय सेतु के ऑफ़लाइन संदर्भ डेटाबेस (1,294 रिकॉर्ड) पर आधारित है। शब्द व दायरे अलग हो सकते हैं; कानूनी उपयोग से पहले आधिकारिक राजपत्र / इंडिया कोड अवश्य देखें।'
              )}
            </small>
          </div>
          <div className="compare-art">
            <img
              src="/03_historic_parliament_sansad_bhavan.webp"
              alt={ts(
                'Architectural illustration of Historic Parliament House (Samvidhan Sadan) by ChittorTech AI & Creative Team',
                'चित्तौड़टेक AI एवं रचनात्मक टीम द्वारा ऐतिहासिक संसद भवन (संविधान सदन) का वास्तुकला चित्रण'
              )}
              loading="lazy"
              decoding="async"
              width={1344}
              height={756}
            />
          </div>
        </div>
      </div>
    </section>
  )
}

const OFFICIAL_SOURCES = [
  {
    nameEn: 'India Code',
    nameHi: 'इंडिया कोड',
    descEn: 'Central Acts and statutory references.',
    descHi: 'केंद्रीय अधिनियम और वैधानिक संदर्भ।',
    url: 'https://www.indiacode.nic.in/',
    host: 'indiacode.nic.in',
    Icon: BookMarked,
  },
  {
    nameEn: 'Gazette of India',
    nameHi: 'भारत का राजपत्र',
    descEn: 'Official notifications and statutory publications.',
    descHi: 'आधिकारिक अधिसूचनाएं और वैधानिक प्रकाशन।',
    url: 'https://egazette.gov.in/',
    host: 'egazette.gov.in',
    Icon: ScrollText,
  },
  {
    nameEn: 'Ministry of Home Affairs',
    nameHi: 'गृह मंत्रालय',
    descEn: 'Official criminal law resources and government publications.',
    descHi: 'आधिकारिक आपराधिक कानून संसाधन और सरकारी प्रकाशन।',
    url: 'https://www.mha.gov.in/',
    host: 'mha.gov.in',
    Icon: Landmark,
  },
]

export function LegalSources({ t }) {
  return (
    <section id="sources" className="sources-section" aria-labelledby="sources-heading">
      <div className="wrap split sources-split">
        <div>
          <p className="eyebrow">{t('AUTHENTIC LEGAL REFERENCES', 'प्रामाणिक कानूनी संदर्भ')}</p>
          <h2 id="sources-heading">
            {t('Know the source.', 'मूल स्रोत जानें।')}
            <br />
            <em>
              {t(
                'Refer to official publications for authoritative legal information.',
                'प्रामाणिक कानूनी जानकारी के लिए आधिकारिक प्रकाशनों का संदर्भ लें।'
              )}
            </em>
          </h2>
        </div>

        <div className="sources-list">
          {OFFICIAL_SOURCES.map(({ nameEn, nameHi, descEn, descHi, url, host, Icon }) => (
            <a key={host} className="source-row" href={url} target="_blank" rel="noopener noreferrer">
              <span className="source-icon" aria-hidden="true">
                <Icon size={21} strokeWidth={1.6} />
              </span>
              <span className="source-body">
                <strong>{t(nameEn, nameHi)}</strong>
                <span>{t(descEn, descHi)}</span>
                <small>{host}</small>
              </span>
              <ExternalLink size={18} strokeWidth={1.6} aria-hidden="true" />
            </a>
          ))}
          <small className="caution sources-disclaimer">
            {t(
              'Nyaya Setu is an independent educational resource by ChittorTech with no government affiliation or endorsement.',
              'न्याय सेतु चित्तौड़टेक का स्वतंत्र शैक्षिक संसाधन है; इसका किसी सरकार या मंत्रालय से कोई संबंध या समर्थन नहीं है।'
            )}
          </small>
        </div>
      </div>
    </section>
  )
}

