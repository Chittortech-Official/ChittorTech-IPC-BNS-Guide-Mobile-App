# Build & Run Instructions — ChittorTech Police Legal Assistant (Phase 1)

## 1. Prerequisites
- **Flutter SDK**: 3.50.1 (stable) / Dart 3.14.0+
- **Android**: Android SDK (API 34–36) & JDK 21
- **iOS**: macOS with Xcode 15+ and CocoaPods (iOS builds cannot be compiled on Windows)
- **SQLite CLI**: `sqlite3` (for rebuilding the bundled reference database via the legal data pipeline)

## 2. Rebuild & Validate the Offline Legal Database
```powershell
dart run tools/legal_pipeline/validate_and_build.dart
```
This validates `tools/legal_pipeline/data/legal_dataset.json`, builds `assets/db/chittortech_legal.db`, exports `supabase/seed/seed_legal_data.sql`, and updates `docs/VERIFICATION_REPORT.md`.

## 3. Run Automated Tests
```powershell
flutter pub get
flutter analyze
flutter test -r expanded
```

## 4. Build Android Release APKs / AAB
```powershell
# Per-ABI release APKs (recommended for <15 MB download target)
flutter build apk --release --split-per-abi

# Play Store App Bundle
flutter build appbundle --release
```

### Optional Supabase Read-Only Dataset Sync
The app works 100% offline with zero configuration. To enable optional read-only dataset update checks against Supabase:
```powershell
flutter build apk --release --split-per-abi `
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLIC_ANON_KEY
```
Never pass a Supabase `service_role` key in `--dart-define`.

## 5. Build iOS (macOS only)
```bash
flutter build ios --release --no-codesign
```

