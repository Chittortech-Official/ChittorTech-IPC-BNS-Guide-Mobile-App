# Official Legal Source Inventory & Verification Report

## 1. Authoritative Government Sources
Only official Government of India repositories are designated as authoritative sources for **ChittorTech Police Legal Assistant**:

| Source ID | Authority | Document / Portal | Official URL | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| `SRC_INDIACODE_BNS_2023` | Legislative Department, Ministry of Law and Justice | The Bharatiya Nyaya Sanhita, 2023 (Act No. 45 of 2023) | `https://www.indiacode.nic.in/bitstream/123456789/20062/1/a2023-45.pdf` | Primary statutory text of BNS, 2023 (358 sections, 20 chapters) |
| `SRC_INDIACODE_IPC_1860` | Legislative Department, Ministry of Law and Justice | The Indian Penal Code, 1860 (Act No. 45 of 1860) | `https://www.indiacode.nic.in/` | Primary statutory text of IPC, 1860 (511 sections, 23 chapters) |
| `SRC_MHA_COMMENCEMENT` | Ministry of Home Affairs (MHA) | Commencement Notification (Effective July 1, 2024) | `https://www.mha.gov.in/` | Commencement date (01-07-2024) & transitional applicability |
| `SRC_NCRB_SANKALAN` | National Crime Records Bureau (NCRB) | Sankalan of New Criminal Laws — Comparative Tables | `https://ncrb.gov.in/` | Official IPC ↔ BNS section correspondence reference |
| `SRC_EGAZETTE_2023` | Department of Publication, Govt. of India | Gazette of India Extraordinary (Act No. 45 of 2023) | `https://egazette.gov.in/` | Official Gazette publication (25 Dec 2023) |

## 2. Commencement & Transitional Applicability
- **Bharatiya Nyaya Sanhita, 2023 (BNS)** came into force on **July 1, 2024**.
- **Transitional Rule**: Offences committed **prior to July 1, 2024** continue to be governed by the **Indian Penal Code, 1860 (IPC)**, subject to applicable statutory savings and judicial interpretation. Officers must verify the date of occurrence before applying IPC or BNS provisions.

## 3. Environment Retrieval Status & Unresolved Data Blockers
- **Automated PDF Retrieval Check (`2026-12-14`)**: Direct HTTP `HEAD` request to `https://www.indiacode.nic.in/bitstream/123456789/20062/1/a2023-45.pdf` timed out from the current build environment.
- **Mitigation & Compliance**:
  1. Per strict non-fabrication rules, **no unverified or AI-invented statutory text** is presented as verified.
  2. The bundled Phase 1 dataset includes **curated, high-frequency police reference provisions** with exact official statutory citations, bilingual (English & Hindi) headings, and explicit `verification_status` (`verified` vs `pending_verification`).
  3. A **documented manual import & automated validation pipeline** (`tools/legal_pipeline/`) is provided so ChittorTech's legal review team can drop the official India Code PDFs / NCRB comparative CSVs into `tools/legal_pipeline/raw/` and run `dart run tools/legal_pipeline/validate_and_build.dart` to expand to all 358 BNS / 511 IPC sections.
  4. Any comparison not yet verified against the full Gazette text is explicitly marked `pending_verification` and renders `"Comparison pending verification."` in the UI.

