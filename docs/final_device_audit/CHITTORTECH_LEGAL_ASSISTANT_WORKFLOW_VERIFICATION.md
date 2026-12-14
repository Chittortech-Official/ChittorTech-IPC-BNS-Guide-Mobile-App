# CHITTORTECH LEGAL ASSISTANT — WORKFLOW VERIFICATION MATRIX
**Device:** Realme RMX3151 (`VWWWLBC6RKNNBQ7P`, Android 13, `360×804 dp`)  
**Package:** `com.chittortech.police_legal_assistant` (`v1.0.0`, Debug build)

---

## 1. End-to-End Real-World User Journeys (Scenarios A–G)

| Scenario | Objective | Starting Screen | Exact Steps Executed on RMX3151 | Taps | Expected Behavior | Observed Behavior | Screenshots | Result |
| :--- | :--- | :--- | :--- | :---: | :--- | :--- | :--- | :---: |
| **A — IPC to BNS** | Find BNS counterpart for `IPC 302` and view comparison | Home (`04`) | 1. Tap search bar → type `IPC 302`<br>2. Inspect inline result (`IPC 302 → BNS 103(1)`)<br>3. Tap card → `SectionDetailScreen`<br>4. Tap `What Actually Changed?` | 3 taps + typing | Inline counterpart shown; detail opens; comparison shows `IPC 302` vs `BNS 103(1)` + pending notice | Worked cleanly. `IPC 302 → BNS 103(1) · 1:N Split` appeared immediately; detail & comparison screens rendered cleanly | `06`, `09`, `10` | **PASS** *(data pending)* |
| **B — BNS to IPC** | Reverse lookup `BNS 103(1)` → `IPC 302` | Home (`04`) | 1. Tap search bar → type `BNS 103`<br>2. Inspect `BNS 103(1)` & `BNS 103(2)`<br>3. Tap `BNS 103(1)` card | 2 taps + typing | Reverse mapping `BNS 103(1) → IPC 302` shown + `BNS 103(2)` `New Provision` | Worked cleanly. `Effective Date: 2024-07-01` and reverse `IPC 302` mapping displayed accurately | `07`, `11` | **PASS** *(data pending)* |
| **C — Situation Finder** | Explore theft-related incident provisions | Home (`04`) | 1. Tap `Situation Finder` tile<br>2. Tap `Theft & Snatching` | 2 taps | Disclaimer banner, `Important Statutory Caution`, `Key Legal Elements`, and `BNS 303(2)` / `BNS 304` / `IPC 379` | Worked cleanly. Caution banner prominently placed above legal elements | `17`, `18` | **PASS** *(curated sample)* |
| **D — Quick Book** | Save section, view in Quick Book, remove | Section Detail (`11`) | 1. Tap Bookmark icon on `BNS 103(1)`<br>2. Open `My Quick Book` from Home<br>3. Verify `BNS 103(1)` listed<br>4. Tap delete icon → confirm `Remove` | 5 taps | Saved locally; persists across screen changes; delete confirmation works | Bookmark saved & displayed in Quick Book (`23`); delete dialog removed temporary record cleanly | `15`, `16`, `23` | **PASS** *(folder/note edit verified in unit tests)* |
| **E — Hindi Usage** | Switch to Hindi and navigate | Home (`04`) | 1. Tap `हि` in Home header<br>2. Inspect Home & Settings in Hindi | 2 taps | Clean Devanagari rendering across titles, tiles, transitional notice, and recents | Devanagari rendered crisply (`05`, `21`, `22`); Settings dataset metadata strings remained in English (`BUG-08`) | `05`, `21`, `22` | **PASS** *(minor `BUG-08`)* |
| **F — Offline Airplane Mode** | Cold-launch and search with zero connectivity | Device (Airplane Mode ON) | 1. Enable Airplane Mode via ADB<br>2. Force-stop & cold-start app<br>3. Search `IPC 302` | 1 tap + typing | App opens without network error; search returns `IPC 302 → BNS 103(1)` | Launched & returned `IPC 302 → BNS 103(1)` instantaneously with Airplane icon active in status bar | `24` | **PASS** |
| **G — First-Time User** | Understand all 4 primary functions without training | Home (`04`) | Visual inspection of `04_home_english.png` | 0 | 4 tools clearly labeled, above the fold, distinct icons, non-truncated | 2×2 grid fits above the fold; `Offline` pill & `Recently Viewed` clear; app icon corners cropped in App Drawer (`BUG-02`) | `02`, `04` | **PASS** *(with `BUG-02`)* |

---

## 2. Feature & Search Verification Summary

| Check | Outcome | Evidence |
| :--- | :---: | :--- |
| Search `IPC 302` (real device) | **PASS** | `06_home_search_ipc302.png` |
| Search `BNS 103` (real device) | **PASS** | `07_home_search_bns103.png` |
| Search invalid `99999` empty state (real device) | **PASS** | `08_home_search_no_results.png` |
| Search `Section 420 IPC` & Hindi `चोरी` | **PASS** *(unit test)* / **NOT TESTED** *(ADB keyboard)* | `offline_database_and_sync_test.dart`, `search_query_parser_test.dart` |
| Converter `All` & `IPC 1860` filter chips (real device) | **PASS** | `12_converter_all.png`, `13_converter_ipc_filter.png` |
| Dedicated `What Actually Changed?` list (real device) | **PASS** | `14_what_actually_changed_list.png` |
| `Quick Book` empty-state `"Browse Sections"` CTA & `Recently Viewed` | **PASS** | `15_quick_book_initial.png`, `16_quick_book_recently_viewed.png` |
| Settings Light/Dark/System & About Application | **PASS** *(Light/Hindi/About)* / **NOT CAPTURED** *(Dark theme visual)* | `19_settings_light.png`, `20_settings_about_and_update.png` |
| OTA Signed Update Download on Device | **NOT TESTED** | No live signed Supabase manifest configured |
| `flutter analyze` | **PASS** *(0 errors, 0 warnings, 26 info)* | `task-685` |
| `flutter test` | **14 PASS / 1 FAIL** | `task-685` (`widget_test.dart:52` splash async timing `BUG-04`) |

