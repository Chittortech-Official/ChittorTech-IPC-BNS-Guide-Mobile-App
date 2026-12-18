import fs from 'node:fs';
import path from 'node:path';
import * as pdfjsLib from 'pdfjs-dist/legacy/build/pdf.mjs';

const ROOT = path.resolve(process.cwd(), '..', '..', '..');
const PDF_PATH = path.join(ROOT, 'tools', 'legal_pipeline', 'raw', 'a2023-45.pdf');
const OUT_PATH = path.join(ROOT, 'tools', 'legal_pipeline', 'staging', 'bns_2023_pdf_clean_body.txt');

const buf = fs.readFileSync(PDF_PATH);
const doc = await pdfjsLib.getDocument({ data: new Uint8Array(buf), verbosity: 0 }).promise;

// In Gazette of India Extraordinary (a2023-45.pdf):
// Odd pages (body starts ~135..460, right marginal notes >= 465)
// Even pages (left marginal notes <= 135, body starts ~140..470)
// Page headers are at y > 730 (or contain GAZETTE OF INDIA EXTRAORDINARY)
const pagesOut = [];
for (let p = 1; p <= doc.numPages; p++) {
  const page = await doc.getPage(p);
  const content = await page.getTextContent();
  const isOdd = p % 2 === 1;
  const rows = [];
  for (const item of content.items) {
    if (!item.str || item.str.trim().length === 0) continue;
    const x = item.transform[4];
    const y = item.transform[5];
    // Skip Gazette running header/footer area
    if (y > 735 || y < 60) continue;
    // Filter marginal note columns: odd pages right margin (>= 462), even pages left margin (< 110)
    if (isOdd && x >= 462) continue;
    if (!isOdd && x < 110) continue;

    let row = rows.find((r) => Math.abs(r.y - y) <= 2.5);
    if (!row) {
      row = { y, parts: [] };
      rows.push(row);
    }
    row.parts.push({ x, str: item.str });
  }
  rows.sort((a, b) => b.y - a.y);
  const lines = rows.map((r) => {
    r.parts.sort((a, b) => a.x - b.x);
    return r.parts.map((pt) => pt.str).join(' ').replace(/\s+/g, ' ').trim();
  }).filter((l) => l.length > 0 && !l.startsWith('___'));
  pagesOut.push(`=== PAGE ${p} ===\n` + lines.join('\n'));
}

fs.writeFileSync(OUT_PATH, pagesOut.join('\n\n'), 'utf8');
console.log(`Wrote clean BNS body (${doc.numPages} pages) -> ${OUT_PATH}`);

