# ChittorTech Police Legal Assistant — Phase 1 Architecture

## 1. Overview
**ChittorTech Police Legal Assistant** is a lightweight, offline-first Flutter application (Android & iOS) designed for Indian police personnel to look up and compare criminal-law provisions across the transition from the **Indian Penal Code, 1860 (IPC)** to the **Bharatiya Nyaya Sanhita, 2023 (BNS)** (effective **July 1, 2024**).

Phase 1 delivers **exactly four core features**:
1. **IPC ↔ BNS Converter** — Bidirectional search by section number, legal term, or Hindi/English keywords, supporting `one_to_one`, `one_to_many`, `many_to_one`, `partial`, `no_direct_equivalent`, and `new_provision` mappings.
2. **What Actually Changed?** — Structured comparison of previous vs. new provisions (wording, punishment, exceptions, scope, completeness, official sources). Unverified comparisons explicitly display `"Comparison pending verification."`
3. **My Police Station Quick Book** — 100% local bookmarks, custom folders, personal notes, pinned items, recently viewed sections, search, and undoable removal. Never uploaded to Supabase.
4. **Real-Life Situation Finder** — Deterministic, curated incident-type reference (Theft, Assault, Criminal Intimidation, Property Damage, Cheating, Criminal Trespass, etc.) with plain-language descriptions, key legal elements to review, potentially relevant provisions, official references, and statutory cautions.

## 2. Clean Modular Layering
```
lib/
├── main.dart                     # Entry point, ProviderScope, DB initialization
├── app.dart                      # MaterialApp.router, ThemeMode, Locale (EN/HI)
├── core/
│   ├── constants/                # Commencement dates, transitional applicability notes
│   ├── l10n/                     # English & Hindi UI localization strings
│   ├── router/                   # GoRouter declarative routes & smooth transitions
│   ├── theme/                    # ChittorTech ChatGPT-inspired minimal design system
│   └── utils/                    # Debouncer, search query parser, text highlighter
├── data/
│   ├── local/                    # Bundled SQLite asset loader, atomic DB updater, local user DB
│   ├── models/                   # Immutable Dart data models with null safety
│   ├── remote/                   # Optional read-only Supabase manifest/update checker
│   └── repositories/             # LegalRepository, BookmarkRepository, SituationRepository
├── features/
│   ├── home/                     # Search-first home screen, quick access, recent & saved
│   ├── converter/                # IPC <-> BNS converter & section detail view
│   ├── comparison/               # "What Actually Changed?" segmented/side-by-side view
│   ├── quick_book/               # Bookmarks, folders, notes, pins, recent history
│   ├── situation_finder/         # Curated incident categories & situation detail
│   └── settings/                 # Language, theme, dataset version, optional update check
└── shared/
    └── widgets/                  # Reusable offline badge, search bar, mapping chips, empty states
```

## 3. Offline-First & Dual-Database Strategy
To guarantee **instant startup in airplane mode** and **zero risk of losing user notes during dataset updates**, local storage uses two separate SQLite databases:
1. **`chittortech_legal_ref.db`** (Read-only legal reference database):
   - Pre-bundled in `assets/db/chittortech_legal.db` and copied to app documents on first launch.
   - Contains `legal_sources`, `legal_acts`, `legal_sections`, `section_correspondences`, `legal_comparisons`, `incident_categories`, `incident_section_references`, and `dataset_metadata`.
   - Updated atomically via staged download → SHA-256 checksum verification → schema compatibility check → backup current → swap → rollback on failure.
2. **`chittortech_user_local.db`** (100% private local user database):
   - Contains `bookmark_folders`, `bookmarks` (with personal notes & pin status), `recent_sections`, and `recent_searches`.
   - Never overwritten by legal dataset updates and never synced to Supabase.

## 4. Extensibility for Phase 2 (CrPC ↔ BNSS & IEA ↔ BSA)
All tables use `act_code` (`IPC_1860`, `BNS_2023`, `CRPC_1973`, `BNSS_2023`, `IEA_1872`, `BSA_2023`) and `is_active_in_phase1` flags. Adding CrPC ↔ BNSS or Evidence Act ↔ BSA requires only data ingestion—zero schema restructuring.

