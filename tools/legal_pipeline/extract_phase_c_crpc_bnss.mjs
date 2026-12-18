import fs from 'node:fs';
import path from 'node:path';

const ROOT = process.cwd();
const RAW_DIR = path.join(ROOT, 'tools', 'legal_pipeline', 'raw');
const STAGING_DIR = path.join(ROOT, 'tools', 'legal_pipeline', 'staging');

function cleanHtml(s) {
  return s
    .replace(/<[^>]+>/g, ' ')
    .replace(/&#160;|&nbsp;/g, ' ')
    .replace(/&#34;|&quot;/g, '"')
    .replace(/&#39;|&rsquo;|&lsquo;/g, "'")
    .replace(/&amp;/g, '&')
    .replace(/&ldquo;|&rdquo;/g, '"')
    .replace(/&ndash;/g, '–')
    .replace(/&mdash;/g, '—')
    .replace(/\s+/g, ' ')
    .trim();
}

function makeSortKey(numStr) {
  const m = /^(\d+)([A-Za-z]*)$/.exec(numStr.trim());
  if (!m) return numStr.padStart(6, '0');
  return m[1].padStart(4, '0') + m[2].toUpperCase();
}

function normCrpcNum(raw) {
  return raw.replace(/-/g, '').toUpperCase().trim();
}

// 1. Parse ChaptersBNSS.html for all 531 BNSS full statutory bodies + chapters
const chHtml = fs.readFileSync(path.join(RAW_DIR, 'ChaptersBNSS.html'), 'utf8');
const pBlocks = [...chHtml.matchAll(/<p[^>]*>([\s\S]*?)<\/p>/gi)].map((m) => cleanHtml(m[1]));

const bnssBodyByNum = new Map();
const bnssChapterByNum = new Map();
let curChapNum = 'I';
let curChapTitle = 'PRELIMINARY';
let curBnssNum = null;
let curBnssBuf = [];

function flushBnss() {
  if (curBnssNum !== null && curBnssBuf.length > 0) {
    bnssBodyByNum.set(curBnssNum, curBnssBuf.join('\n').trim());
  }
  curBnssNum = null;
  curBnssBuf = [];
}

for (let i = 0; i < pBlocks.length; i++) {
  const line = pBlocks[i];
  if (!line) continue;
  const chapM = /^CHAPTER\s+([IVXLC]+)$/i.exec(line);
  if (chapM) {
    flushBnss();
    curChapNum = chapM[1].toUpperCase();
    const next = (pBlocks[i + 1] || '').trim();
    if (next && !/^\d+\s*\./.test(next) && !/^CHAPTER\s+/i.test(next)) {
      curChapTitle = next;
    }
    continue;
  }
  if (line === 'THE FIRST SCHEDULE' || line === 'THE SECOND SCHEDULE') {
    flushBnss();
    break;
  }
  // Handle optional space before dot e.g. "176 . (1)"
  const secM = /^(\d{1,3})\s*\.\s*(.*)$/.exec(line);
  if (secM) {
    const n = parseInt(secM[1], 10);
    if (n >= 1 && n <= 531 && !bnssBodyByNum.has(n) && (curBnssNum === null || (n > curBnssNum && n <= curBnssNum + 20))) {
      flushBnss();
      curBnssNum = n;
      bnssChapterByNum.set(n, { num: curChapNum, title: curChapTitle });
      curBnssBuf.push(line.replace(/^(\d{1,3})\s+\./, '$1.'));
      continue;
    }
  }
  if (curBnssNum !== null) {
    curBnssBuf.push(line);
  }
}
flushBnss();

// 2. Parse SectionTableBNSS.html (Table 1 = BNSS->CrPC, Table 2 = CrPC->BNSS)
const stHtml = fs.readFileSync(path.join(RAW_DIR, 'SectionTableBNSS.html'), 'utf8');
const htmlTables = stHtml.split(/<table/i);

const bnssTitleByNum = new Map();
const crpcTitleByNum = new Map();
const crpcChapterByNum = new Map();
const rawCorrespondences = [];

function parseSectionTable(tableHtml, bnssCol, crpcCol) {
  const trBlocks = [...tableHtml.matchAll(/<tr[\s\S]*?<\/tr>/gi)].map((m) => m[0]);
  let chapNum = 'I';
  let chapTitle = 'PRELIMINARY';

  for (const tr of trBlocks) {
    const tds = [...tr.matchAll(/<td[\s\S]*?<\/td>/gi)].map((m) => cleanHtml(m[0]));
    if (tds.length < 2) continue;

    const chapCell = tds.find((c) => /^CHAPTER[\s\-]+[IVXLC]+/i.test(c));
    if (chapCell) {
      const cm = /^CHAPTER[\s\-]+([IVXLC]+)\s*(.*)$/i.exec(chapCell);
      if (cm) {
        chapNum = cm[1].toUpperCase();
        if (cm[2]) chapTitle = cm[2].trim();
      }
      continue;
    }

    const leftText = tds[bnssCol] || '';
    const rightText = tds[crpcCol] || '';
    if (!leftText && !rightText) continue;
    if (leftText.includes('Bharatiya Nagarik Suraksha') || rightText.includes('Bharatiya Nagarik Suraksha')) continue;
    if (leftText.includes('Code of Criminal Procedure') || rightText.includes('Code of Criminal Procedure')) continue;

    // Strip leading sub-headings like "B.–AID TO THE MAGISTRATES AND THE POLICE 37. ..."
    const cleanCrpcSide = rightText.replace(/^[A-Z]\.\s*[–—-]\s*[^0-9]+(?=\d)/, '').trim();
    const cleanBnssSide = leftText.replace(/^[A-Z]\.\s*[–—-]\s*[^0-9]+(?=\d)/, '').trim();

    const bnssM = /^(\d{1,3})\s*(?:\([^)]+\))?(?:\.\s*|\s+)(.*)$/.exec(cleanBnssSide);
    const crpcM = /^(\d{1,3}(?:-?[A-Z]{1,2})?)\s*(?:\([^)]+\))?(?:\.\s*|\s+)(.*)$/.exec(cleanCrpcSide);

    const isNew = /\bNew\b/i.test(cleanCrpcSide) && !/\bNew Sub-Section\b/i.test(cleanCrpcSide);
    const isDeleted = /\b(Deleted|Omitted)\b/i.test(cleanBnssSide);
    const hasChange = /\(Change\)/i.test(cleanBnssSide) || /\(Change\)/i.test(cleanCrpcSide);

    let bNum = null;
    if (bnssM) {
      const parsedB = parseInt(bnssM[1], 10);
      if (parsedB >= 1 && parsedB <= 531) {
        bNum = parsedB;
        const cleanTitle = bnssM[2].replace(/\(Change\)/gi, '').trim();
        if (!bnssTitleByNum.has(bNum) && cleanTitle.length > 0 && !/^\(\d+\)/.test(cleanBnssSide)) {
          bnssTitleByNum.set(bNum, cleanTitle);
        }
      }
    }

    let cNum = null;
    if (crpcM) {
      const candidate = normCrpcNum(crpcM[1]);
      const base = parseInt(candidate.replace(/[A-Z]+$/, ''), 10);
      if (base >= 1 && base <= 484) {
        cNum = candidate;
        const cleanTitle = crpcM[2].replace(/\(Change\)/gi, '').trim();
        if (!crpcTitleByNum.has(cNum) && cleanTitle.length > 0 && !/^\d{1,3}(?:-?[A-Z]{1,2})?\s*\(/.test(cleanCrpcSide)) {
          crpcTitleByNum.set(cNum, cleanTitle);
          crpcChapterByNum.set(cNum, { num: chapNum, title: chapTitle });
        }
      }
    }

    if (bNum !== null && cNum !== null) {
      rawCorrespondences.push({
        crpcNum: cNum,
        bnssNum: bNum,
        hasChange,
        typeHint: hasChange ? 'partial' : 'one_to_one',
      });
    } else if (bNum !== null && isNew) {
      rawCorrespondences.push({
        crpcNum: null,
        bnssNum: bNum,
        hasChange: true,
        typeHint: 'new_provision',
      });
    } else if (cNum !== null && isDeleted && !/^\d+\([a-z]\)/i.test(cleanCrpcSide)) {
      rawCorrespondences.push({
        crpcNum: cNum,
        bnssNum: null,
        hasChange: true,
        typeHint: 'repealed_or_omitted',
      });
    }
  }
}

// Table 1: col 0 = BNSS, col 1 = CrPC
if (htmlTables[1]) parseSectionTable(htmlTables[1], 0, 1);
// Table 2: col 0 = CrPC, col 1 = BNSS (collects any additional CrPC rows/titles without reversing)
if (htmlTables[2]) parseSectionTable(htmlTables[2], 1, 0);

// 3. Parse consolidated CrPC 1973 PDF text (S3WaaS 261p + dCourts 368p fallback)
function parseCrpcTextFile(filePath, outMap) {
  if (!fs.existsSync(filePath)) return;
  const lines = fs.readFileSync(filePath, 'utf8').split(/\r?\n/);
  let curNum = null;
  let curBuf = [];
  let inBody = false;

  function flush() {
    if (curNum !== null && curBuf.length > 0) {
      const text = curBuf.join('\n').trim();
      const prev = outMap.get(curNum);
      if (!prev || text.length > prev.length) {
        outMap.set(curNum, text);
      }
    }
    curNum = null;
    curBuf = [];
  }

  for (let i = 0; i < lines.length; i++) {
    const line = lines[i].trim();
    if (!line || line.startsWith('=== PAGE ')) continue;
    if (!inBody) {
      if (/^1\.\s+Short title/i.test(line)) {
        inBody = true;
      } else {
        continue;
      }
    }
    if (/^THE FIRST SCHEDULE$/i.test(line)) {
      flush();
      break;
    }
    // Match optional footnote markers like 1[, 2[, ', ", * and hyphenated 105-I
    const secM = /^(?:[\d\*]*[\[\"\'\`]\s*){0,3}(\d{1,3}(?:-?[A-Z]{1,2})?)\s*(?:\.\s*|[—–-]\s*)(.*)$/.exec(line);
    if (secM) {
      const num = normCrpcNum(secM[1]);
      const rest = (secM[2] || '').trim();
      const base = parseInt(num.replace(/[A-Z]+$/, ''), 10);
      if (
        base >= 1 &&
        base <= 484 &&
        rest.length > 0 &&
        !/^(Subs\.|Ins\.|Omitted|Rep\.|Am\.|Added|w\.e\.f\.|vide|Act\s+\d)/i.test(rest) &&
        !/^\d+$/.test(rest)
      ) {
        // Avoid matching sub-clause/year lines like "1973." or "2005."
        if (base <= 484 && !(base > 484)) {
          flush();
          curNum = num;
          curBuf.push(`${num}. ${rest}`);
          // Do not add state amendments (e.g., 439A) not present in Central NCRB table
          continue;
        }
      }
    }
    if (curNum !== null) {
      if (/^STATE AMENDMENT/i.test(line)) {
        flush();
        continue;
      }
      curBuf.push(line);
    }
  }
  flush();
}

const crpcBodyByNum = new Map();
parseCrpcTextFile(path.join(STAGING_DIR, 'crpc_1973_pdf_text.txt'), crpcBodyByNum);
// S3WaaS consolidated PDF overrides/fills amended & missing sections
parseCrpcTextFile(path.join(STAGING_DIR, 'crpc_1973_s3waas_text.txt'), crpcBodyByNum);

// Extract 144A from appended 2005 Amendment Act in S3WaaS text if not in main body
if (!crpcBodyByNum.has('144A') && fs.existsSync(path.join(STAGING_DIR, 'crpc_1973_s3waas_text.txt'))) {
  const s3txt = fs.readFileSync(path.join(STAGING_DIR, 'crpc_1973_s3waas_text.txt'), 'utf8');
  const m144 = /[\u2018']144A\.\s*Power to prohibit[\s\S]*?Indian Penal Code \(45 of 1860\)\./.exec(s3txt);
  if (m144) {
    crpcBodyByNum.set('144A', m144[0].replace(/^[\u2018']/, '').replace(/=== PAGE \d+ ===\n?/g, '').trim());
  }
}

// Build final section lists
const bnssSections = [];
for (let n = 1; n <= 531; n++) {
  const chap = bnssChapterByNum.get(n) || { num: 'I', title: 'Bharatiya Nagarik Suraksha Sanhita, 2023' };
  const title = bnssTitleByNum.get(n) || `BNSS Section ${n}`;
  const body = bnssBodyByNum.get(n) || '';
  bnssSections.push({
    id: `BNSS_2023_${n}`,
    act_code: 'BNSS_2023',
    section_number: String(n),
    section_sort_key: makeSortKey(String(n)),
    chapter_number: chap.num,
    chapter_title_en: chap.title,
    section_title_en: title,
    legal_text_en: body.length > 0 ? body : `BNSS Section ${n}: ${title}`,
    english_verification_status: body.length > 0 ? 'extracted_official_ncrb_html' : 'title_only_needs_pdf_check',
  });
}

// Restrict to authoritative Central CrPC 1973 inventory (535 sections = 484 base + 51 inserted)
const allCrpcKeys = new Set([...crpcTitleByNum.keys()]);
for (const k of crpcBodyByNum.keys()) {
  if (/^\d+$/.test(k)) allCrpcKeys.add(k);
}
const crpcSections = [];
for (const num of allCrpcKeys) {
  const chap = crpcChapterByNum.get(num) || { num: 'I', title: 'Code of Criminal Procedure, 1973' };
  const title = crpcTitleByNum.get(num) || `CrPC Section ${num}`;
  const body = crpcBodyByNum.get(num) || '';
  crpcSections.push({
    id: `CRPC_1973_${num}`,
    act_code: 'CRPC_1973',
    section_number: num,
    section_sort_key: makeSortKey(num),
    chapter_number: chap.num,
    chapter_title_en: chap.title,
    section_title_en: title,
    legal_text_en: body.length > 0 ? body : `CrPC Section ${num}: ${title}`,
    english_verification_status: body.length > 0 ? 'extracted_official_pdf_needs_amendment_check' : 'title_only_needs_pdf_check',
  });
}
crpcSections.sort((a, b) => a.section_sort_key.localeCompare(b.section_sort_key));

// Deduplicate correspondences cleanly
const seenPairs = new Set();
const dedupCorrs = [];
for (const rc of rawCorrespondences) {
  const k = `${rc.crpcNum || 'NONE'}->${rc.bnssNum || 'NONE'}`;
  if (seenPairs.has(k)) continue;
  seenPairs.add(k);
  dedupCorrs.push(rc);
}

const crpcCountByNum = new Map();
const bnssCountByNum = new Map();
for (const rc of dedupCorrs) {
  if (rc.crpcNum && rc.bnssNum) {
    crpcCountByNum.set(rc.crpcNum, (crpcCountByNum.get(rc.crpcNum) || 0) + 1);
    bnssCountByNum.set(rc.bnssNum, (bnssCountByNum.get(rc.bnssNum) || 0) + 1);
  }
}

const correspondences = dedupCorrs.map((rc, idx) => {
  let mType = rc.typeHint;
  if (rc.crpcNum && rc.bnssNum) {
    const cCnt = crpcCountByNum.get(rc.crpcNum) || 1;
    const bCnt = bnssCountByNum.get(rc.bnssNum) || 1;
    if (cCnt > 1) mType = 'one_to_many';
    else if (bCnt > 1) mType = 'many_to_one';
    else if (rc.hasChange) mType = 'partial';
    else mType = 'one_to_one';
  }
  return {
    id: `corr_crpc_${rc.crpcNum || 'none'}_bnss_${rc.bnssNum || 'none'}_${idx + 1}`,
    source_section_id: rc.crpcNum ? `CRPC_1973_${rc.crpcNum}` : null,
    target_section_id: rc.bnssNum ? `BNSS_2023_${rc.bnssNum}` : null,
    source_act_code: 'CRPC_1973',
    target_act_code: 'BNSS_2023',
    mapping_type: mType,
    has_change: rc.hasChange,
  };
});

const out = {
  bnss_sections: bnssSections,
  crpc_sections: crpcSections,
  correspondences,
};
fs.writeFileSync(path.join(STAGING_DIR, 'phase_c_crpc_bnss_en.json'), JSON.stringify(out, null, 2), 'utf8');

const byType = {};
for (const c of correspondences) byType[c.mapping_type] = (byType[c.mapping_type] || 0) + 1;
console.log('=== RECONCILED PHASE C EXTRACTION SUMMARY ===');
console.log('BNSS sections:', bnssSections.length, '| full body:', bnssSections.filter((s) => s.english_verification_status === 'extracted_official_ncrb_html').length);
console.log('CrPC sections:', crpcSections.length, '| full body:', crpcSections.filter((s) => s.english_verification_status === 'extracted_official_pdf_needs_amendment_check').length);
console.log('Title-only CrPC:', crpcSections.filter((s) => s.english_verification_status === 'title_only_needs_pdf_check').map((s) => s.section_number).join(', '));
console.log('Correspondences:', correspondences.length, '| byType:', byType);
