# Release Checklist & History — ChittorTech Nyaya Setu

Use this checklist for every Android production App Bundle (`.aab`) release (`com.chittortech.police_legal_assistant`). Do not bypass any gate or build/upload through trial and error.

---

## Mandatory Pre-Release Checklist

### Gate 1 — Google Play Console `versionCode` Verification
- [ ] Check **all** Google Play Console tracks (Internal testing, Closed testing, Open testing, Production, and App bundle explorer) for the highest `versionCode` ever uploaded.
- [ ] If Play Console cannot be accessed programmatically, **ask the project owner to confirm the highest used `versionCode`** before editing `pubspec.yaml` or building an AAB.
- [ ] Confirm the target `versionCode` in `pubspec.yaml` (`version: <versionName>+<versionCode>`) is **strictly greater** than every `versionCode` in Play Console and in the Release History below.

### Gate 2 — Version, Signing & App Configuration Verification
- [ ] Confirm `pubspec.yaml` reflects the intended `versionName+versionCode`.
- [ ] Confirm `android/app/build.gradle.kts` reads `versionCode = flutter.versionCode` and `versionName = flutter.versionName`, preserves `applicationId = "com.chittortech.police_legal_assistant"`, and retains the `release` `signingConfigs` block.
- [ ] If checking locally after editing `pubspec.yaml`, run `flutter build apk --config-only --no-pub` and verify gitignored `android/local.properties` reflects the new `flutter.versionName` and `flutter.versionCode`.
- [ ] Confirm `.github/workflows/build_release_aab.yml` is intact and uses `ANDROID_KEYSTORE_BASE64` + `ANDROID_KEY_PROPERTIES`.

### Gate 3 — Regression Tests & Clean Git Synchronization
- [ ] Run focused regression tests and verify zero failures:
  - `flutter test --no-pub test/offline_database_and_sync_test.dart test/search_query_parser_test.dart test/widget_test.dart test/phase2b_ui_refinement_test.dart`
- [ ] Confirm `assets/db/chittortech_legal.db` and `site/` were not accidentally modified (unless explicitly in scope).
- [ ] Confirm `LegalDomainSelector` exists only in `ConverterScreen` and not in `NotableChangesScreen`.
- [ ] Commit only the intended files (never use blind `git add .` with unrelated working-tree changes), push to `origin/main`, and verify `git rev-list --left-right --count HEAD...origin/main` outputs `0\t0`.

### Gate 4 — Generated AAB & Workflow Verification (Before Recommending Upload)
- [ ] Confirm the **Build Signed Release AAB** workflow (`build_release_aab.yml`) completed with `status: completed` and `conclusion: success` against the exact target `head_sha` on `main`.
- [ ] Confirm the `Verify AAB signature and generate safe verification report` step succeeded (`jarsigner -verify`).
- [ ] When inspecting the downloaded `app-release.aab` locally (or reading `aab_verification_report.txt`), confirm:
  - Actual manifest `versionCode` and `versionName` match `pubspec.yaml` (`bundletool dump manifest --bundle=app-release.aab`)
  - Valid release upload certificate signature
  - Source commit SHA matches `origin/main`
- [ ] Confirm you are recommending **only** the newest verified AAB and never an older, cancelled, failed, or duplicate-`versionCode` build.

### Gate 5 — Post-Upload Record Keeping
- [ ] Update the **Release History** table below with the workflow run ID, commit SHA, `versionName`, `versionCode`, and actual Play Console upload status (`Uploaded`, `Rejected`, etc.).
- [ ] If any check fails or remains unconfirmed, **stop and report the blocker** rather than running repeated builds.

---

## Release History (`Build Signed Release AAB` / `build_release_aab.yml`)

| `versionName` | `versionCode` | Commit SHA | Workflow Run | Date (UTC) | CI Result | Play Console Upload Status |
|---|---|---|---|---|---|---|
| `1.4.1` | `7` | `5d10285a04831eb482507c082bd1c1b45a9759f9` | `#16` (`53129429825`) | `2027-01-01` | `success` (`67,744,786` B artifact) | Pending upload — confirm `versionCode 7` is unused in Play Console and verify AAB manifest/signature upon download |
| `1.4.0` | `6` | `b84d86dcccc650dba10438704f0e76b89948d4bf` | `#15` (`53128332883`) | `2027-01-01` | `success` | **Rejected** — `Version code 6 has already been used.` |
| `1.4.0` | `6` | `b84d86dcccc650dba10438704f0e76b89948d4bf` | `#14` (`53128282329`) | `2027-01-01` | `cancelled` (no artifact) | Not uploaded |
| `1.4.0` | `6` | `1112c93a6a31b1b04653966e2e16dcbdcd246d03` | `#13` (`53127229633`) | `2027-01-01` | `success` | Obsolete (`versionCode 6` used; lacked `Changes` screen fix `b84d86d`) |
| `1.4.0` | `6` | `3fc42d4a716b45649ca8f53fc8b3e7bf3b699d08` | `#12` (`52673109597`) | `2026-12-30` | `success` | `versionCode 6` confirmed already used in Play Console |
| `1.3.0` | `5` | `a06b31d1bda6ee9fd40d679bdc1b42311ba26ac2` | `#11` (`52670355386`) | `2026-12-30` | `success` | Unconfirmed in repo (superseded) |
| `1.3.0` | `5` | `e46b94b42114a22313952d6a1bd947a1d1ea6a7e` | `#10` (`51724916295`) | `2026-12-25` | `success` | Unconfirmed in repo (superseded) |
| `1.2.0` | `4` | `e8295e08b3622bc3e5f161deeb45cad614e7aa1b` | `#9` (`51371718361`) | `2026-12-23` | `success` | Unconfirmed in repo (superseded) |
| `1.2.0` | `4` | `e6b1da2f2f86a44a7999e5023ea865f87624483d` | `#8` (`51370753567`) | `2026-12-23` | `success` | Unconfirmed in repo (superseded) |
| `1.2.0` | `3` | `16e41ee48557bba6d5057d50ffa4b0a643f81a92` | `#5` (`50329351514`) | `2026-12-18` | `success` | Unconfirmed in repo (superseded) |
| `1.1.0` | `2` | `aadde9f5405af2d9f4beaeadf3a6a174a81c6c72` | `#2` (`49723758825`) | `2026-12-16` | `success` | Unconfirmed in repo (superseded) |
| `1.0.0` | `1` | `23925fc5ecd80a2cdc482620b3e8151ce5ab347b` | `#1` (`49529273176`) | `2026-12-15` | `success` | Unconfirmed in repo (superseded) |

