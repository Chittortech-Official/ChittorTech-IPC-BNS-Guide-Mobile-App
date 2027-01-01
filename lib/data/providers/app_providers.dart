import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/legal_domain.dart';
import '../../core/l10n/app_strings.dart';
import '../models/bookmark_models.dart';
import '../models/incident_category.dart';
import '../models/legal_section.dart';
import '../models/section_correspondence.dart';
import '../remote/supabase_sync_service.dart';
import '../repositories/bookmark_repository.dart';
import '../repositories/incident_search_repository.dart';
import '../repositories/legal_repository.dart';
import '../repositories/preferences_repository.dart';
import '../repositories/situation_repository.dart';

final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.light);
final lawDomainProvider = StateProvider<LegalDomain>((ref) => LegalDomain.offences);
final converterActFilterProvider = StateProvider<String>((ref) => 'IPC_1860');

final legalRepositoryProvider = Provider<LegalRepository>((ref) => LegalRepository());
final incidentSearchRepositoryProvider = Provider<IncidentSearchRepository>(
  (ref) => IncidentSearchRepository(ref.watch(legalRepositoryProvider)),
);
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
  final domain = ref.watch(lawDomainProvider);
  return ref.watch(legalRepositoryProvider).getAllCorrespondencesWithComparisons(domain: domain);
});

final situationsListProvider = FutureProvider.family<List<IncidentCategory>, String>((ref, query) {
  final domain = ref.watch(lawDomainProvider);
  return ref.watch(situationRepositoryProvider).searchSituations(query, domain: domain);
});

Future<void> loadPersistedPreferences(WidgetRef ref) async {
  final prefs = ref.read(preferencesRepositoryProvider);
  final savedLang = await prefs.getLanguage();
  final savedDomain = await prefs.getLawDomain();
  // Safely read legacy theme preference without applying dark mode (light-mode only release).
  await prefs.getThemeMode();
  if (!ref.context.mounted) return;
  ref.read(languageProvider.notifier).state = savedLang;
  ref.read(lawDomainProvider.notifier).state = savedDomain;
  ref.read(converterActFilterProvider.notifier).state = savedDomain.oldActCode;
  ref.read(themeModeProvider.notifier).state = ThemeMode.light;
}

Future<void> setLawDomain(WidgetRef ref, LegalDomain domain) async {
  ref.read(lawDomainProvider.notifier).state = domain;
  ref.read(converterActFilterProvider.notifier).state = domain.oldActCode;
  await ref.read(preferencesRepositoryProvider).setLawDomain(domain);
}

Future<void> setAppLanguage(WidgetRef ref, AppLanguage lang) async {
  ref.read(languageProvider.notifier).state = lang;
  await ref.read(preferencesRepositoryProvider).setLanguage(lang);
}

Future<void> setAppThemeMode(WidgetRef ref, ThemeMode mode) async {
  ref.read(themeModeProvider.notifier).state = mode;
  await ref.read(preferencesRepositoryProvider).setThemeMode(mode);
}

final converterPrefillProvider =
    StateProvider<({String actCode, String sectionNumber})?>((ref) => null);
