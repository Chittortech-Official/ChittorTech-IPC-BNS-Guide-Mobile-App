import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import * as pdfjsLib from 'pdfjs-dist/legacy/build/pdf.mjs';

const ROOT = path.resolve(process.cwd(), '..', '..', '..');
const RAW_DIR = path.join(ROOT, 'tools', 'legal_pipeline', 'raw');
const STAGING_DIR = path.join(ROOT, 'tools', 'legal_pipeline', 'staging');

const TARGETS = [
  {
    file: 'THE-INDIAN-PENAL-CODE-1860.pdf',
    expectedSha256: 'A413B050AD22F7075E0EA4297FB315A71B44F6FC419CD28BF207548B9A74856D',
    outTxt: 'ipc_1860_pdf_text.txt',
  },
  {
    file: 'a2023-45.pdf',
    expectedSha256: 'C9DA896E7A16C481A46235789F74F545B7A9ED7F3A5C8049D0B1B9252C6731F4',
    outTxt: 'bns_2023_pdf_text.txt',
  },
];

function extractLinesFromItems(items) {
  // Group text items by Y coordinate (within 2.5pt tolerance) and sort top-to-bottom, left-to-right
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
  const buf = fs.readFileSync(fullPath);
  const sha = crypto.createHash('sha256').update(buf).digest('hex').toUpperCase();
  if (sha !== target.expectedSha256) {
    throw new Error(`SHA-256 mismatch for ${target.file}: got ${sha}, expected ${target.expectedSha256}`);
  }

  const doc = await pdfjsLib.getDocument({
    data: new Uint8Array(buf),
    verbosity: 0,
  }).promise;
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

  console.log(`VERIFIED PDF: ${target.file}`);
  console.log(`  Bytes: ${buf.length}`);
  console.log(`  SHA-256: ${sha} (MATCH)`);
  console.log(`  Pages: ${doc.numPages}`);
  console.log(`  Metadata Title: ${info.Title || '(none)'} | Producer: ${info.Producer || '(none)'}`);
  console.log(`  Extracted text chars: ${fullText.length} -> ${target.outTxt}`);
}

for (const t of TARGETS) {
  await processPdf(t);
}

