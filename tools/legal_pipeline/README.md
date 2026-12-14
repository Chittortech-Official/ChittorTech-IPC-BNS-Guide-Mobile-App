# Legal Data Import & Validation Pipeline

## Official Sources & Manual PDF Import Process
Automated retrieval of `https://www.indiacode.nic.in/bitstream/123456789/20062/1/a2023-45.pdf` timed out from the build environment. Per ChittorTech's strict verification policy, **no statutory text or correspondence is marked `verified` without direct verification against the official Government of India source**.

### Manual Import Workflow
1. Download the official Bare Acts and Comparative Tables from:
   - **Legislative Department (BNS 2023):** `https://legislative.gov.in/acts/bharatiya-nyaya-sanhita-2023`
   - **India Code (IPC 1860 & BNS 2023):** `https://www.indiacode.nic.in/`
   - **NCRB Sankalan Comparative Tables:** `https://ncrb.gov.in/`
   - **MHA Commencement Notifications:** `https://www.mha.gov.in/`
2. Place the downloaded official PDFs/CSVs in `tools/legal_pipeline/raw/` (gitignored).
3. Update `tools/legal_pipeline/data/legal_dataset.json` after legal review and set `verification_status` to `"verified"` with `last_verified_at` ISO timestamp.
4. Run the validation & build script:
   ```powershell
   dart run tools/legal_pipeline/validate_and_build.dart
   ```
   This validates referential integrity, detects duplicates or broken mappings, outputs `docs/VERIFICATION_REPORT.md`, builds `assets/db/chittortech_legal.db`, and regenerates `supabase/seed/seed_legal_data.sql`.

