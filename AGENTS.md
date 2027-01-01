# Repository Agent Instructions — ChittorTech Nyaya Setu

Permanent rules for AI assistants and maintainers working inside `ChittorTech-IPC-BNS-Guide-Mobile-App`.

## 1. Repository Boundaries & Invariants

- **Mobile App vs. Website Separation:** Keep Flutter mobile work (`lib/`, `assets/`, `android/`, `ios/`, `test/`, `pubspec.yaml`) isolated from the Next.js website under `site/`. Never modify `site/` during Flutter tasks unless explicitly instructed.
- **Database & Legal Content Integrity:** Never alter `assets/db/chittortech_legal.db` (`SHA-256` must remain intact) or statutory mappings/translations unless a legal-pipeline update is explicitly requested.
- **Application ID & Build Configuration:** Preserve `applicationId = "com.chittortech.police_legal_assistant"` (with debug `.dev` suffix) and the GitHub Actions release signing configuration in `.github/workflows/build_release_aab.yml` and `android/app/build.gradle.kts`.
- **UI Domain Selector Placement:** `LegalDomainSelector` (`Offences | Procedure | Evidence`) belongs exclusively on `ConverterScreen` (`lib/features/converter/converter_screen.dart`) and must **never** be added to `NotableChangesScreen` (`lib/features/comparison/notable_changes_screen.dart`), where `lawDomainProvider` remains passive.

---

## 2. Permanent Release Protocol (Mandatory for All Future Releases)

To eliminate duplicate `versionCode` rejections and hit-and-trial AAB builds/uploads, follow every step below before preparing, triggering, or recommending any production AAB release:

1. **Maintain Protocol Documentation:** Keep these rules enforced in both `AGENTS.md` and `RELEASE_CHECKLIST.md`.
2. **Check Highest Used `versionCode` First:** Before every production release build, verify the highest `versionCode` already used across **all** Google Play Console tracks (Internal, Closed, Open, Production, and discarded/draft bundles).
3. **Ask the Owner When Play Console Access Is Unavailable:** If Google Play Console cannot be queried directly from the current environment, **stop** before bumping or building and ask the project owner to confirm the highest `versionCode` currently used in Play Console.
4. **Assign a Strictly Higher Unused `versionCode`:** Update `pubspec.yaml` (`version: <versionName>+<versionCode>`) to a new, unused integer `versionCode` strictly higher than every previously uploaded bundle. Never reuse a `versionCode` that has already been built and uploaded (even across different commits or tracks).
5. **Verify Effective Android & Signing Configuration:**
   - Confirm `pubspec.yaml` version matches Android's resolved `flutter.versionName` and `flutter.versionCode` (refresh gitignored `android/local.properties` via `flutter build apk --config-only --no-pub` if present locally).
   - Confirm `applicationId` and release `signingConfig` in `android/app/build.gradle.kts`, and confirm `.github/workflows/build_release_aab.yml` decodes `ANDROID_KEYSTORE_BASE64` and `ANDROID_KEY_PROPERTIES`.
6. **Verify `origin/main` Synchronization:** Stage and commit only intended changes, push to `origin/main`, and verify `git rev-list --left-right --count HEAD...origin/main` reports `0\t0` before any CI build runs.
7. **Verify the Generated AAB Before Recommending Upload:** Before recommending a workflow artifact for Play Console upload, confirm:
   - Workflow run `status == completed` and `conclusion == success`
   - Exact `head_sha` matches the intended commit on `origin/main`
   - `Verify AAB signature and generate safe verification report` (`jarsigner -verify`) succeeded
   - Actual `versionCode`, `versionName`, and signature match expectations (using `bundletool dump manifest` / `aapt2` when the AAB is downloaded locally, plus the workflow's `aab_verification_report.txt`).
8. **Never Recommend Older or Duplicate Artifacts:** Never recommend an older, cancelled, failed, or previously used `versionCode` AAB for production upload.
9. **Update Release History:** Record every release build and upload outcome in `RELEASE_CHECKLIST.md` (`versionName`, `versionCode`, Commit SHA, Workflow Run ID, and Play Console upload status).
10. **Stop on Blockers:** If any check fails, is ambiguous, or lacks Play Console `versionCode` confirmation, stop immediately and report the exact blocker instead of proceeding by trial and error.

