import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import * as pdfjsLib from 'pdfjs-dist/legacy/build/pdf.mjs';

const ROOT = path.resolve(process.cwd(), '..', '..', '..');
const RAW_DIR = path.join(ROOT, 'tools', 'legal_pipeline', 'raw');
const STAGING_DIR = path.join(ROOT, 'tools', 'legal_pipeline', 'staging');

const TARGETS = [
  { file: 'bnss_2023_gazette_delhipolice.pdf', outTxt: 'bnss_2023_pdf_text.txt' },
  { file: 'crpc_1973_dcourts.pdf', outTxt: 'crpc_1973_pdf_text.txt' },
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

for (const target of TARGETS) {
  const fullPath = path.join(RAW_DIR, target.file);
  const buf = fs.readFileSync(fullPath);
  const sha = crypto.createHash('sha256').update(buf).digest('hex').toUpperCase();
  const doc = await pdfjsLib.getDocument({ data: new Uint8Array(buf), verbosity: 0 }).promise;
  const allPages = [];
  for (let p = 1; p <= doc.numPages; p++) {
    const page = await doc.getPage(p);
    const content = await page.getTextContent();
    const lines = extractLinesFromItems(content.items);
    allPages.push(`=== PAGE ${p} ===\n` + lines.join('\n'));
  }
  const fullText = allPages.join('\n\n');
  fs.writeFileSync(path.join(STAGING_DIR, target.outTxt), fullText, 'utf8');
  console.log(`PDF: ${target.file} | bytes=${buf.length} | pages=${doc.numPages} | chars=${fullText.length} | sha256=${sha}`);
}

