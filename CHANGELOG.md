# Changelog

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

