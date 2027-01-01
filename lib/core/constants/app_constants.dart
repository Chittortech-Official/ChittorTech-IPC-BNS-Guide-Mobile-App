/// Application-wide constants for NyayaSetu by ChittorTech.
class AppConstants {
  AppConstants._();

  static const String appName = 'NyayaSetu by ChittorTech';
  static const String developerName = 'ChittorTech';
  static const String appVersion = '1.4.0';
  static const int minSchemaVersion = 1;
  static const String officialLogoAsset = 'assets/branding/chittortech_brand_mark.png';
  static const String brandWordmarkAsset = 'assets/branding/chittortech_logo.png';
  static const String drawerLogoAsset = 'assets/branding/nyaya_setu_drawer_logo.webp';
  static const String legacyLogoAsset = 'assets/branding/chittortech_ipc_bns_guide_logo.png';
  static const String rajasthanPoliceEmblemAsset = 'assets/branding/rajasthan_police_emblem.png';

  // Heritage illustration assets (offline bundled, mobile-optimized WebP)
  static const String courtIllustrationAsset = 'assets/illustrations/court.webp';
  static const String fortIllustrationAsset = 'assets/illustrations/fort.webp';
  static const String bookIllustrationAsset = 'assets/illustrations/book.webp';

  /// Bharatiya Nyaya Sanhita, 2023 commencement date.
  static const String bnsCommencementDate = '2024-07-01';

  /// Bundled SQLite legal reference database asset path.
  static const String bundledLegalDbAsset = 'assets/db/chittortech_legal.db';
  static const String stagingPreviewLegalDbAsset = 'assets/db/chittortech_legal_staging_preview.db';

  /// Explicit opt-in for the Phase 4.4/4.6 staging preview dataset (--dart-define=USE_STAGING_DB=true).
  static const bool useStagingDataset = bool.fromEnvironment('USE_STAGING_DB', defaultValue: false);

  static String get activeLegalDbAsset =>
      useStagingDataset ? stagingPreviewLegalDbAsset : bundledLegalDbAsset;

  /// Isolated local database file names.
  /// Legal reference DB can be atomically replaced during updates;
  /// User local DB is strictly private and never touched by dataset updates.
  static const String legalRefDbFileName = 'chittortech_legal_ref.db';
  static const String stagingPreviewLegalRefDbFileName = 'chittortech_legal_ref_staging_preview.db';
  static const String userLocalDbFileName = 'chittortech_user_local.db';

  static String get activeLegalRefDbFileName =>
      useStagingDataset ? stagingPreviewLegalRefDbFileName : legalRefDbFileName;

  /// Optional Supabase configuration injected via --dart-define at build time.
  /// Never embed service-role keys in the mobile client.
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: '');
  static const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');
  static const String supabaseSchema = 'legal_assistant';
}

