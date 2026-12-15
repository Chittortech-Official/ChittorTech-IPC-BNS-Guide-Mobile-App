# ChittorTech IPC BNS Guide — Release Blockers & Action Plan

**Application ID:** `com.chittortech.police_legal_assistant`  
**Audit Date:** 2026-12-15  
**Protected Production DB SHA-256:** `835BD429F2E25CF155747303D9677372AB1CBD4296CA7A56D10303BE6557C39F` (Verified Unchanged)

---

## 1. Release Blockers Identified

| # | Blocker | Severity | Current State | Fix Required (Needs User Approval) |
|---|---|---|---|---|
| 1 | **Release Signing Configuration** | **CRITICAL** | `android/app/build.gradle.kts` sets `buildTypes.release { signingConfig = signingConfigs.getByName("debug") }` | Generate a private upload keystore (`upload-keystore.jks`), create `android/key.properties` (excluded from Git), and configure `release` signing in `build.gradle.kts`. |
| 2 | **Outdated Name in Privacy Policy** | **CRITICAL** | `PRIVACY_POLICY.md` still references **`ChittorTech Legal Assistant`** | Update `PRIVACY_POLICY.md` (and hosted `index.html` if needed) to **`ChittorTech IPC BNS Guide`** and ensure it is live on GitHub Pages. |
| 3 | **Production Dataset Choice & Unused Assets** | **HIGH** | `assets/db/chittortech_legal.db` has only 18 preliminary rows; `pubspec.yaml` bundles BOTH production & staging preview DBs plus unused `chittortech_legal_assistant_logo.*` files | Approve **Option 2** (promote the 942-record Phase 4.7 dataset with honest verification/unavailable labels), remove duplicate DB & legacy logo assets from `pubspec.yaml` for release, and ensure no dev preview banner appears in release builds. |

---

## 2. Dataset Decision Options (Summary)

- **Option 1 — Keep 18-row preliminary DB:** Technically easiest, but poor user value and likely negative early tester feedback.
- **Option 2 — Ship 942-record Phase 4.7 dataset with honest indicators (RECOMMENDED):** Provides 574 IPC + 368 BNS records and 921 mappings (833/921 verified against official sources), while clearly labeling `Repealed`, `Text Unavailable`, and `S.O. 850(E)` status without fabricating text or claiming official certification.
- **Option 3 — Delay all releases until 100% manual legal review:** Delays Play Console setup, 14-day closed testing clock, and real-world tester feedback unnecessarily.

---

## 3. Recommended Play Store Release Roadmap

1. **Step 1 — User Approval & Pre-Build Fixes**
   - Approve keystore creation + `build.gradle.kts` release signing setup.
   - Approve updating `PRIVACY_POLICY.md` to `ChittorTech IPC BNS Guide`.
   - Approve **Option 2** (942-record dataset for release + removing duplicate dev DB & legacy logo assets from release bundle).
2. **Step 2 — Build & Verify Signed `.aab`**
   - Run `flutter build appbundle --release`.
   - Verify `.aab` signature, `applicationId` (`com.chittortech.police_legal_assistant`), and download size.
3. **Step 3 — Internal Testing Track (Fastest First Upload)**
   - Upload `.aab` to **Internal Testing** in Google Play Console.
   - Verify Play App Signing enrollment, store listing, Data Safety, IARC rating, and real-device install via Play Store link.
4. **Step 4 — Closed Testing Track (Mandatory for New Personal Accounts)**
   - If using a Personal Play Developer account created after 13 Nov 2023, recruit **at least 12 testers** opted-in continuously for **14 consecutive days** before applying for Production access.
5. **Step 5 — Production Rollout & Iterative Updates**
   - Once Closed Testing passes (or immediately if using an eligible Organization/older account), submit for Production review and continue shipping dataset/UI improvements via Play Store updates (`versionCode` increment).

