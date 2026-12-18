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

function normIeaNum(raw) {
  return raw.replace(/-/g, '').toUpperCase().trim();
}

// 1. Parse ChaptersBSA.html for all 170 BSA full statutory bodies + chapters
const chHtml = fs.readFileSync(path.join(RAW_DIR, 'ChaptersBSA.html'), 'utf8');
const pBlocks = [...chHtml.matchAll(/<p[^>]*>([\s\S]*?)<\/p>/gi)].map((m) => cleanHtml(m[1]));

const bsaBodyByNum = new Map();
const bsaChapterByNum = new Map();
let curChapNum = 'I';
let curChapTitle = 'PRELIMINARY';
let curBsaNum = null;
let curBsaBuf = [];

function flushBsa() {
  if (curBsaNum !== null && curBsaBuf.length > 0) {
    bsaBodyByNum.set(curBsaNum, curBsaBuf.join('\n').trim());
  }
  curBsaNum = null;
  curBsaBuf = [];
}

for (let i = 0; i < pBlocks.length; i++) {
  const line = pBlocks[i];
  if (!line) continue;
  const chapM = /^CHAPTER\s+([IVXLC]+)$/i.exec(line);
  if (chapM) {
    flushBsa();
    curChapNum = chapM[1].toUpperCase();
    const next = (pBlocks[i + 1] || '').trim();
    if (next && !/^\d+\s*\./.test(next) && !/^CHAPTER\s+/i.test(next)) {
      curChapTitle = next;
    }
    continue;
  }
  if (line === 'THE SCHEDULE') {
    flushBsa();
    break;
  }
  const secM = /^(\d{1,3})\s*\.\s*(.*)$/.exec(line);
  if (secM) {
    const n = parseInt(secM[1], 10);
    if (n >= 1 && n <= 170 && !bsaBodyByNum.has(n) && (curBsaNum === null || (n > curBsaNum && n <= curBsaNum + 20))) {
      flushBsa();
      curBsaNum = n;
      bsaChapterByNum.set(n, { num: curChapNum, title: curChapTitle });
      curBsaBuf.push(line.replace(/^(\d{1,3})\s+\./, '$1.'));
      continue;
    }
  }
  if (curBsaNum !== null) {
    curBsaBuf.push(line);
  }
}
flushBsa();

// 2. Parse SectionTableBSA.html (Table 1: BSA->IEA, Table 2: IEA->BSA)
const stHtml = fs.readFileSync(path.join(RAW_DIR, 'SectionTableBSA.html'), 'utf8');
const htmlTables = stHtml.split(/<table/i);

const bsaTitleByNum = new Map();
const ieaTitleByNum = new Map();
const ieaChapterByNum = new Map();
const rawCorrespondences = [];

function parseSectionTable(tableHtml, bsaCol, ieaCol) {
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

    const leftText = tds[bsaCol] || '';
    const rightText = tds[ieaCol] || '';
    if (!leftText && !rightText) continue;
    if (leftText.includes('Bharatiya Sakshya') || rightText.includes('Bharatiya Sakshya')) continue;
    if (leftText.includes('Indian Evidence Act') || rightText.includes('Indian Evidence Act')) continue;

    const cleanIeaSide = rightText.replace(/^[A-Z]\.\s*[–—-]\s*[^0-9]+(?=\d)/, '').trim();
    const cleanBsaSide = leftText.replace(/^[A-Z]\.\s*[–—-]\s*[^0-9]+(?=\d)/, '').trim();

    const bsaM = /^(\d{1,3})\s*(?:\([^)]+\))?(?:\.\s*|\s+)(.*)$/.exec(cleanBsaSide);
    const ieaM = /^(\d{1,3}(?:-?[A-Z]{1,2})?)\s*(?:\([^)]+\))?(?:\.\s*|\s+)(.*)$/.exec(cleanIeaSide);

    const isNew = /\bNew Section\b/i.test(cleanIeaSide) || cleanIeaSide === 'New';
    const isDeleted = /\b(Deleted|Omitted)\b/i.test(cleanBsaSide);
    const hasChange = /\(Change\)/i.test(cleanBsaSide) || /\(Change\)/i.test(cleanIeaSide);

    let bNum = null;
    if (bsaM) {
      const parsedB = parseInt(bsaM[1], 10);
      if (parsedB >= 1 && parsedB <= 170) {
        bNum = parsedB;
        const cleanTitle = bsaM[2].replace(/\(Change\)/gi, '').trim();
        if (!bsaTitleByNum.has(bNum) && cleanTitle.length > 0 && !/^\(\d+\)/.test(cleanBsaSide)) {
          bsaTitleByNum.set(bNum, cleanTitle);
        }
      }
    }

    let cNum = null;
    if (ieaM) {
      const candidate = normIeaNum(ieaM[1]);
      const base = parseInt(candidate.replace(/[A-Z]+$/, ''), 10);
      if (base >= 1 && base <= 167) {
        cNum = candidate;
        const cleanTitle = ieaM[2].replace(/\(Change\)/gi, '').trim();
        if (!ieaTitleByNum.has(cNum) && cleanTitle.length > 0 && !/^\d{1,3}(?:-?[A-Z]{1,2})?\s*\(/.test(cleanIeaSide)) {
          ieaTitleByNum.set(cNum, cleanTitle);
          ieaChapterByNum.set(cNum, { num: chapNum, title: chapTitle });
        }
      }
    }

    if (bNum !== null && cNum !== null) {
      rawCorrespondences.push({
        ieaNum: cNum,
        bsaNum: bNum,
        hasChange,
        typeHint: hasChange ? 'partial' : 'one_to_one',
      });
    } else if (bNum !== null && isNew) {
      rawCorrespondences.push({
        ieaNum: null,
        bsaNum: bNum,
        hasChange: true,
        typeHint: 'new_provision',
      });
    } else if (cNum !== null && isDeleted && !/^\d+[A-Z]?\s*\(/.test(cleanIeaSide)) {
      rawCorrespondences.push({
        ieaNum: cNum,
        bsaNum: null,
        hasChange: true,
        typeHint: 'repealed_or_omitted',
      });
    }
  }
}

// Table 1: col 0 = BSA, col 1 = IEA
if (htmlTables[1]) parseSectionTable(htmlTables[1], 0, 1);
// Table 2: col 0 = IEA, col 1 = BSA
if (htmlTables[2]) parseSectionTable(htmlTables[2], 1, 0);

// 3. Parse IEA 1872 PDF text
const ieaBodyByNum = new Map();
const ieaTextPath = path.join(STAGING_DIR, 'iea_1872_pdf_text.txt');
if (fs.existsSync(ieaTextPath)) {
  const lines = fs.readFileSync(ieaTextPath, 'utf8').split(/\r?\n/);
  let curNum = null;
  let curBuf = [];
  let inBody = false;

  function flushIea() {
    if (curNum !== null && curBuf.length > 0) {
      const text = curBuf.join('\n').trim();
      if (!ieaBodyByNum.has(curNum) || text.length > ieaBodyByNum.get(curNum).length) {
        ieaBodyByNum.set(curNum, text);
      }
    }
    curNum = null;
    curBuf = [];
  }

  for (const raw of lines) {
    const line = raw.trim();
    if (!line || line.startsWith('=== PAGE ')) continue;
    if (!inBody) {
      if (/^1\.\s+Short title/i.test(line)) {
        inBody = true;
      } else {
        continue;
      }
    }
    if (/^THE SCHEDULE$/i.test(line)) {
      flushIea();
      break;
    }
    const secM = /^(?:[\d\*]*[\[\"\'\`\u2018\*]\s*){0,4}(\d{1,3}(?:-?[A-Z]{1,2})?)\s*(?:\.\s*|[—–-]\s*)(.*)$/.exec(line);
    if (secM) {
      const num = normIeaNum(secM[1]);
      const rest = (secM[2] || '').trim();
      const base = parseInt(num.replace(/[A-Z]+$/, ''), 10);
      if (
        base >= 1 &&
        base <= 167 &&
        rest.length > 0 &&
        !/^(Subs\.|Ins\.|Omitted|Rep\.|Am\.|Added|w\.e\.f\.|vide|Act\s+\d)/i.test(rest) &&
        !/^\d+$/.test(rest)
      ) {
        flushIea();
        curNum = num;
        curBuf.push(`${num}. ${rest}`);
        continue;
      }
    }
    if (curNum !== null) {
      curBuf.push(line);
    }
  }
  flushIea();
}

// Build final BSA (1..170) and IEA sections
const bsaSections = [];
for (let n = 1; n <= 170; n++) {
  const chap = bsaChapterByNum.get(n) || { num: 'I', title: 'Bharatiya Sakshya Adhiniyam, 2023' };
  const title = bsaTitleByNum.get(n) || `BSA Section ${n}`;
  const body = bsaBodyByNum.get(n) || '';
  bsaSections.push({
    id: `BSA_2023_${n}`,
    act_code: 'BSA_2023',
    section_number: String(n),
    section_sort_key: makeSortKey(String(n)),
    chapter_number: chap.num,
    chapter_title_en: chap.title,
    section_title_en: title,
    legal_text_en: body.length > 0 ? body : `BSA Section ${n}: ${title}`,
    english_verification_status: body.length > 0 ? 'extracted_official_ncrb_html' : 'title_only_needs_pdf_check',
  });
}

const allIeaKeys = new Set([...ieaTitleByNum.keys()]);
for (let i = 1; i <= 167; i++) allIeaKeys.add(String(i));
const ieaSections = [];
for (const num of allIeaKeys) {
  const chap = ieaChapterByNum.get(num) || { num: 'I', title: 'Indian Evidence Act, 1872' };
  const title = ieaTitleByNum.get(num) || `IEA Section ${num}`;
  const body = ieaBodyByNum.get(num) || '';
  ieaSections.push({
    id: `IEA_1872_${num}`,
    act_code: 'IEA_1872',
    section_number: num,
    section_sort_key: makeSortKey(num),
    chapter_number: chap.num,
    chapter_title_en: chap.title,
    section_title_en: title,
    legal_text_en: body.length > 0 ? body : `IEA Section ${num}: ${title}`,
    english_verification_status: body.length > 0 ? 'extracted_official_pdf_needs_amendment_check' : 'title_only_needs_pdf_check',
  });
}
ieaSections.sort((a, b) => a.section_sort_key.localeCompare(b.section_sort_key));

// Deduplicate correspondences cleanly
const seenPairs = new Set();
const dedupCorrs = [];
for (const rc of rawCorrespondences) {
  const k = `${rc.ieaNum || 'NONE'}->${rc.bsaNum || 'NONE'}`;
  if (seenPairs.has(k)) continue;
  seenPairs.add(k);
  dedupCorrs.push(rc);
}

const ieaCountByNum = new Map();
const bsaCountByNum = new Map();
for (const rc of dedupCorrs) {
  if (rc.ieaNum && rc.bsaNum) {
    ieaCountByNum.set(rc.ieaNum, (ieaCountByNum.get(rc.ieaNum) || 0) + 1);
    bsaCountByNum.set(rc.bsaNum, (bsaCountByNum.get(rc.bsaNum) || 0) + 1);
  }
}

const correspondences = dedupCorrs.map((rc, idx) => {
  let mType = rc.typeHint;
  if (rc.ieaNum && rc.bsaNum) {
    const iCnt = ieaCountByNum.get(rc.ieaNum) || 1;
    const bCnt = bsaCountByNum.get(rc.bsaNum) || 1;
    if (iCnt > 1) mType = 'one_to_many';
    else if (bCnt > 1) mType = 'many_to_one';
    else if (rc.hasChange) mType = 'partial';
    else mType = 'one_to_one';
  }
  return {
    id: `corr_iea_${rc.ieaNum || 'none'}_bsa_${rc.bsaNum || 'none'}_${idx + 1}`,
    source_section_id: rc.ieaNum ? `IEA_1872_${rc.ieaNum}` : null,
    target_section_id: rc.bsaNum ? `BSA_2023_${rc.bsaNum}` : null,
    source_act_code: 'IEA_1872',
    target_act_code: 'BSA_2023',
    mapping_type: mType,
    has_change: rc.hasChange,
  };
});

const out = {
  bsa_sections: bsaSections,
  iea_sections: ieaSections,
  correspondences,
};
fs.writeFileSync(path.join(STAGING_DIR, 'phase_d_iea_bsa_en.json'), JSON.stringify(out, null, 2), 'utf8');

const byType = {};
for (const c of correspondences) byType[c.mapping_type] = (byType[c.mapping_type] || 0) + 1;
console.log('=== PHASE D EXTRACTION SUMMARY ===');
console.log('BSA sections:', bsaSections.length, '| full body:', bsaSections.filter((s) => s.english_verification_status === 'extracted_official_ncrb_html').length);
console.log('IEA sections:', ieaSections.length, '| full body:', ieaSections.filter((s) => s.english_verification_status === 'extracted_official_pdf_needs_amendment_check').length);
console.log('Title-only IEA:', ieaSections.filter((s) => s.english_verification_status === 'title_only_needs_pdf_check').map((s) => s.section_number).join(', '));
console.log('Correspondences:', correspondences.length, '| byType:', byType);
