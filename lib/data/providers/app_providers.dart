import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_strings.dart';
import '../models/bookmark_models.dart';
import '../models/incident_category.dart';
import '../models/legal_section.dart';
import '../models/section_correspondence.dart';
import '../remote/supabase_sync_service.dart';
import '../repositories/bookmark_repository.dart';
import '../repositories/legal_repository.dart';
import '../repositories/preferences_repository.dart';
import '../repositories/situation_repository.dart';

final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);
final converterActFilterProvider = StateProvider<String?>((ref) => null);

final legalRepositoryProvider = Provider<LegalRepository>((ref) => LegalRepository());
final bookmarkRepositoryProvider = Provider<BookmarkRepository>((ref) => BookmarkRepository());
final situationRepositoryProvider = Provider<SituationRepository>((ref) => SituationRepository());
final preferencesRepositoryProvider = Provider<PreferencesRepository>((ref) => PreferencesRepository());
final supabaseSyncServiceProvider = Provider<SupabaseSyncService>((ref) => SupabaseSyncService());

final datasetInfoProvider = FutureProvider<DatasetInfo>((ref) {
  return ref.watch(legalRepositoryProvider).getDatasetInfo();
});

final bookmarksProvider = FutureProvider<List<BookmarkItem>>((ref) {
  return ref.watch(bookmarkRepositoryProvider).getBookmarks();
});

final bookmarkFoldersProvider = FutureProvider<List<BookmarkFolder>>((ref) {
  return ref.watch(bookmarkRepositoryProvider).getFolders();
});

final recentSectionsProvider = FutureProvider<List<LegalSection>>((ref) async {
  final bookmarkRepo = ref.watch(bookmarkRepositoryProvider);
  final legalRepo = ref.watch(legalRepositoryProvider);
  final recents = await bookmarkRepo.getRecentSections(limit: 8);
  return legalRepo.getSectionsByIds(recents.map((e) => e.sectionId).toList());
});

final notableChangesProvider = FutureProvider<List<SectionCorrespondence>>((ref) {
  return ref.watch(legalRepositoryProvider).getAllCorrespondencesWithComparisons();
});

final situationsListProvider = FutureProvider.family<List<IncidentCategory>, String>((ref, query) {
  return ref.watch(situationRepositoryProvider).searchSituations(query);
});

Future<void> loadPersistedPreferences(WidgetRef ref) async {
  final prefs = ref.read(preferencesRepositoryProvider);
  final savedLang = await prefs.getLanguage();
  final savedTheme = await prefs.getThemeMode();
  ref.read(languageProvider.notifier).state = savedLang;
  ref.read(themeModeProvider.notifier).state = savedTheme;
}

Future<void> setAppLanguage(WidgetRef ref, AppLanguage lang) async {
  ref.read(languageProvider.notifier).state = lang;
  await ref.read(preferencesRepositoryProvider).setLanguage(lang);
}

Future<void> setAppThemeMode(WidgetRef ref, ThemeMode mode) async {
  ref.read(themeModeProvider.notifier).state = mode;
  await ref.read(preferencesRepositoryProvider).setThemeMode(mode);
}
