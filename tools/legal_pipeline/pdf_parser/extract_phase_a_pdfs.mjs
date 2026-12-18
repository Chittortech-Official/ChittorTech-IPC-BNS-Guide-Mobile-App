import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import * as pdfjsLib from 'pdfjs-dist/legacy/build/pdf.mjs';

const ROOT = path.resolve(process.cwd(), '..', '..', '..');
const RAW_DIR = path.join(ROOT, 'tools', 'legal_pipeline', 'raw');
const STAGING_DIR = path.join(ROOT, 'tools', 'legal_pipeline', 'staging');

const TARGETS = [
  { file: 'ipc_2018_indiacode.pdf', outTxt: 'ipc_2018_indiacode_text.txt' },
  { file: 'cla_2013_haryana.pdf', outTxt: 'cla_2013_haryana_text.txt' },
  { file: 'ipc_1860_hindi_mp.pdf', outTxt: 'ipc_1860_hindi_mp_text.txt' },
];

function extractLinesFromItems(items) {
  const rows = [];
  for (const item of items) {
    if (!item.str || item.str.length === 0) continue;
    const x = item.transform[4];
    const y = item.transform[5];
    let row = rows.find((r) => Math.abs(r.y - y) <= 2.5);
    if (!row) {
      row = { y, parts: [] };
      rows.push(row);
    }
    row.parts.push({ x, str: item.str, hasEOL: item.hasEOL });
  }
  rows.sort((a, b) => b.y - a.y);
  const lines = [];
  for (const row of rows) {
    row.parts.sort((a, b) => a.x - b.x);
    let line = '';
    let prevEnd = null;
    for (const p of row.parts) {
      if (prevEnd !== null && p.x - prevEnd > 2 && !line.endsWith(' ') && !p.str.startsWith(' ')) {
        line += ' ';
      }
      line += p.str;
      prevEnd = p.x + p.str.length * 3.5;
    }
    const trimmed = line.replace(/\s+/g, ' ').trim();
    if (trimmed.length > 0) lines.push(trimmed);
  }
  return lines;
}

async function processPdf(target) {
  const fullPath = path.join(RAW_DIR, target.file);
  if (!fs.existsSync(fullPath)) {
    console.log(`SKIP (missing): ${target.file}`);
    return;
  }
  const buf = fs.readFileSync(fullPath);
  const sha = crypto.createHash('sha256').update(buf).digest('hex').toUpperCase();
  const doc = await pdfjsLib.getDocument({ data: new Uint8Array(buf), verbosity: 0 }).promise;
  const meta = await doc.getMetadata().catch(() => ({}));
  const info = meta?.info || {};

  const allPages = [];
  for (let p = 1; p <= doc.numPages; p++) {
    const page = await doc.getPage(p);
    const content = await page.getTextContent();
    const lines = extractLinesFromItems(content.items);
    allPages.push(`=== PAGE ${p} ===\n` + lines.join('\n'));
  }

  const fullText = allPages.join('\n\n');
  const outPath = path.join(STAGING_DIR, target.outTxt);
  fs.writeFileSync(outPath, fullText, 'utf8');

  const devanagariCount = (fullText.match(/[\u0900-\u097F]/g) || []).length;
  console.log(`PDF: ${target.file} | bytes=${buf.length} | pages=${doc.numPages} | sha256=${sha}`);
  console.log(`  title=${info.Title || '(none)'} | chars=${fullText.length} | devanagari=${devanagariCount}`);
}

for (const t of TARGETS) {
  await processPdf(t);
}

