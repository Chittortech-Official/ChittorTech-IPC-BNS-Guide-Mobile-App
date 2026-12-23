# IPC Final 574-Record Reconciliation Report

## 1. Reconciliation Summary
- **English SQLite Database (`IPC_1860`):** **574** records
- **Final Hindi Candidate ([`IPC_COMPLETE_HINDI_SECTIONS_001_TO_511_FINAL_CANDIDATE.json`](file:///c:/Users/kushs/OneDrive/Documents/App%20Development/ChittorTech-IPC-BNS-Guide-Mobile-App/docs/hindi-localization/ipc-complete/IPC_COMPLETE_HINDI_SECTIONS_001_TO_511_FINAL_CANDIDATE.json)):** **574** records
- **Duplicate Section IDs:** **0**
- **Missing from Hindi Candidate (`IN_DB_NOT_HI`):** **0** (`[]`)
- **Extra in Hindi Candidate (`IN_HI_NOT_DB`):** **0** (`[]`)

## 2. Resolution of Previously Missing 8 Records
1. **Grouped Repeals (`162`, `163`, `164`, `165`, `165A`):** Expanded into 5 individual repealed records from the grouped repeal notice on `IPC.pdf` page 29 (`161 से 165क तक—भ्रष्टाचार निवारण अधिनियम, 1988 (1988 का 49) की धारा 31 द्वारा निरसित ।`), with `is_repealed_provision: true` and without inventing historical statutory text.
2. **Section `478`:** Recovered from `IPC.pdf` page 91 after updating `build_complete_ipc_dataset.py` to match repealed headings without an em-dash (`478. [व्यापार चिह्न ।] ... निरसित ।`).
3. **Post-2017 Amendments (`376AB`, `376DA`):** Added with `verification_status: "pending_authoritative_hindi_source"` and `legal_text_hi: ""` (no invented text) pending official Gazette / India Code Hindi statutory text.

