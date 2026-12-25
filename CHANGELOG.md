# Changelog

## [1.3.0+5] - 25-12-2026
- **Six-Act Production Database Integration:** Promoted the validated 2,364-record offline SQLite database (`IPC_1860`: 575 including Section 376DB, `BNS_2023`: 368, `CrPC_1973`: 535, `BNSS_2023`: 531, `IEA_1872`: 185, `BSA_2023`: 170) to production `assets/db/chittortech_legal.db` without requiring `USE_STAGING_DB=true`.
- **Language-Aware Act Visibility:** English mode displays all six Acts and all three converters (`IPC ↔ BNS`, `CrPC ↔ BNSS`, `IEA ↔ BSA`); Hindi mode displays `IPC` and `BNS` with the audited 574-record IPC Hindi dataset and Hindi UI localization.
- **Saved Sections & Quick Save:** Added simplified offline `Saved` bottom navigation tab and one-tap `Save Section` / `Bookmark` actions across search results, Converter, and Section Details.
- **Copy & Share Statutory Text:** Added one-tap Copy (clipboard) and native Android Share actions on `SectionDetailScreen` for statutory text, mappings, classification, and source references.
- **Automatic Upgrade Migration:** Verified size-based statutory DB replacement on upgrade from `1.2.0+4` while preserving `chittortech_user_local.db` (bookmarks, notes, preferences).

## [1.2.0+3] - 18/12/2026
- **Multi-Law Architecture:** Added unified domain support for Criminal Offences (`IPC ↔ BNS`), Criminal Procedure (`CrPC ↔ BNSS`), and Law of Evidence (`IEA ↔ BSA`) in the application layer.
- **Production Dataset Safety:** Retained the verified 942-record IPC–BNS offline SQLite database (`assets/db/chittortech_legal.db`) for production builds; unverified CrPC–BNSS and IEA–BSA staging datasets remain isolated in staging until formal verification completes.
- **UI & Navigation Refinements:**
  - Direction-aware Converter mapping cards (source Act left, destination Act right) while keeping Detail and Comparison screens new-law-first.
  - Compact left-aligned top AppBar (`IPC / BNS`, `CrPC / BNSS`, `IEA / BSA`) with 3-tab bottom navigation (`Converter`, `Changes`, `Situations`).
  - Domain selector and Converter controls scoped exclusively to the Converter screen.
  - Removed Converter Filters button and provision-count row for cleaner card density.
- **Bilingual User Guide:** Added interactive, searchable English/Hindi **How to Use the App** guide in the 4-item hamburger menu (`About the Developer`, `Feedback & Suggestions`, `How to Use the App`, `Settings`).
- **Date Standardization:** Enforced `DD/MM/YYYY` display formatting across the application.

## [1.1.0+2]
- Offline Incident Search (1,126 expressions), Claude-based UI/UX redesign, About Developer, and interactive Feedback & Suggestions.

## [1.0.0+1]
- Initial production release with 942-record offline IPC–BNS SQLite database.

