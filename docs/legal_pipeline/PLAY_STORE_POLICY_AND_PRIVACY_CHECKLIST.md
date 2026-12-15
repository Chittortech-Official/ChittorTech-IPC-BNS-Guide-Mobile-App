# ChittorTech IPC BNS Guide — Google Play Policy & Privacy Checklist

**Application ID:** `com.chittortech.police_legal_assistant`  
**Target Track:** Internal Testing → Closed Testing → Production

---

## 1. Critical Policy Blocker Found During Audit

| Item | Current State | Required Action Before Play Submission |
|---|---|---|
| `PRIVACY_POLICY.md` (and hosted `index.html` if applicable) | Still titled **`ChittorTech Legal Assistant`** | Update title and references to **`ChittorTech IPC BNS Guide`** before publishing or linking in Play Console. Keep existing legal disclaimers intact. |

---

## 2. Google Play Policy Compliance Checklist

### A. Misleading Claims / Government & Police Impersonation Policy
Google Play strictly enforces policies against apps that imply government, law enforcement, or judicial affiliation.
- [x] App display name is **`ChittorTech IPC BNS Guide`** (no "Police" or "Official Government" in the public title).
- [ ] **Store Listing & Screenshots:** Verify that no screenshot, feature graphic, or description claims official government, Ministry of Home Affairs, or police endorsement.
- [ ] **Mandatory Independent Reference Disclaimer:** Include the clear non-affiliation disclaimer in the Store Listing Full Description AND inside the app's About/Settings screen.
- [ ] **Package ID Note:** The existing package ID `com.chittortech.police_legal_assistant` is internal/Play-Console-bound and invisible to most store users, so it is preserved as required. Ensure public store metadata clearly states independent developer status (**ChittorTech**).

### B. Legal Information Accuracy & AI/Misinformation Policy
- [ ] **No fabricated statutory text:** Unavailable IPC texts remain explicitly marked (`Text Unavailable` / `Repealed`), not AI-generated.
- [ ] **Honest verification labels:** Unverified or partial IPC–BNS mappings must not be labeled "Officially Certified" or "100% Verified" in the store listing or UI.

### C. Permissions & Target SDK Compliance
- [ ] Verify `AndroidManifest.xml` does not request unnecessary sensitive permissions (e.g., location, contacts, storage, camera, microphone).
- [ ] Verify `targetSdk` meets current Google Play API level requirements (Android 14 / API 34+ or Android 15 / API 35+ as required at upload time).

---

## 3. Google Play Data Safety Form Guidance

Verify against actual runtime behavior in `lib/` (especially `supabase_sync_service.dart` and `database_helper.dart`) before submitting:
1. **Does your app collect or share any of the required user data types?**
   - If the release build operates purely offline using local SQLite (with no active Supabase telemetry, crashlytics, or analytics SDKs sending user data off-device): select **No** (verify whether Supabase URL/keys are active or unused in the release build first).
2. **Account creation:**
   - App does **not** require account creation or login for core legal reference features.
3. **Data stored locally only (bookmarks, notes, folders, preferences):**
   - Local-only on-device storage that never leaves the device does not count as "collected" under Google Play's Data Safety definition.
4. **Privacy Policy URL:**
   - Mandatory for all apps on Google Play, even offline apps that collect no data. Must load publicly over HTTPS without login walls and must name **`ChittorTech IPC BNS Guide`** and developer contact **`contact@chittortech.in`**.

---

## 4. App Content Declarations in Play Console

Complete these sections under **Policy → App content**:
- **Privacy Policy:** Link to updated hosted Privacy Policy URL.
- **Ads:** Declare **No, my app does not contain ads**.
- **App Access:** Declare **All functionality is available without special access** (no login wall).
- **Content Rating (IARC):** Complete questionnaire accurately (Legal/educational reference; no violence/gore/user-generated public content → expected **Rated for 3+ / Everyone**).
- **Target Audience:** Select **18 and over** (or general adult/professional reference) so the app is not misclassified under Google Play's Families Policy.
- **News / Financial / Health:** Declare **No** (this is a legal reference app, not a news aggregator or health/finance app).
- **Government Apps:** Declare **No** (independent developer app, not a government-owned or government-authorized app).

