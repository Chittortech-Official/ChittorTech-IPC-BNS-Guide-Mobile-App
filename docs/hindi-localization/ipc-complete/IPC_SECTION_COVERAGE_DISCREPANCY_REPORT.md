# IPC Section Coverage & Discrepancy Report

## 1. Summary Counts
- **English SQLite Database (`IPC_1860`):** **574** records
- **Extracted Hindi JSON (`IPC_COMPLETE_HINDI_SECTIONS_001_TO_511.json`):** **566** records
- **In Hindi JSON but NOT in English DB:** **0**
- **In English DB but NOT in Hindi JSON:** **8** (`162`, `163`, `164`, `165`, `165A`, `376AB`, `376DA`, `478`)

## 2. Root Cause of Each Discrepancy
1. **Grouped Repeal (`162`, `163`, `164`, `165`, `165A` — 5 sections):**
   - `IPC.pdf` (page 29) prints Sections 161–165A as a single grouped repeal entry: `161 से 165क तक—भ्रष्टाचार निवारण अधिनियम, 1988 (1988 का 49) की धारा 31 द्वारा निरसित ।`.
   - The English DB stores 6 individual rows (`161` through `165A`), whereas the PDF has 1 grouped block under `161`.
2. **Post-2017 Amendments (`376AB`, `376DA` — 2 sections):**
   - `IPC.pdf` was created in **February 2017**, prior to the Criminal Law (Amendment) Act, 2018. Therefore, Sections `376AB` and `376DA` do not exist in `IPC.pdf` and were not invented.
3. **Repealed Section `478` (1 section):**
   - `IPC.pdf` (page 91) prints `478. [व्यापार चिह्न ।] व्यापार और पण्य चिह्न अधिनियम, 1958 (1958 का 43) की धारा 135 और अनुसूची द्वारा (25-11-1959 से) निरसित ।` without an em-dash (`—`), so the section-header regex skipped it.

