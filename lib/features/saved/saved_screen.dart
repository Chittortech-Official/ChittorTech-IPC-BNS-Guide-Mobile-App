import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_tokens.dart';
import '../../data/models/legal_section.dart';
import '../../data/providers/app_providers.dart';
import '../../data/repositories/saved_sections_repository.dart';
import '../../shared/widgets/app_shell_scaffold.dart';

class SavedScreen extends ConsumerStatefulWidget {
  const SavedScreen({super.key});

  @override
  ConsumerState<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends ConsumerState<SavedScreen> {
  String _searchQuery = '';
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final isHi = lang == AppLanguage.hi;
    final savedState = ref.watch(savedSectionsProvider);
    final tokens = context.tokens;

    final allowedActs = isHi
        ? {'IPC_1860', 'BNS_2023'}
        : {'IPC_1860', 'BNS_2023', 'CrPC_1973', 'BNSS_2023', 'IEA_1872', 'BSA_2023'};

    final uniqueBookmarks = <String, SavedBookmark>{};
    for (final b in savedState.bookmarks) {
      if (!allowedActs.contains(b.actCode)) continue;
      uniqueBookmarks.putIfAbsent(b.sectionId, () => b);
    }

    final bookmarkList = uniqueBookmarks.values.toList();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: AppStrings.get(lang, 'menuTooltip'),
          icon: const Icon(Icons.menu_rounded),
          onPressed: () =>
              AppShellScaffold.scaffoldKey.currentState?.openDrawer(),
        ),
        title: Text(isHi ? 'सहेजी गई धाराएँ' : 'Saved Sections'),
        actions: const [
          LanguageSwitcherAction(),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _searchQuery = v.trim()),
              decoration: InputDecoration(
                isDense: true,
                prefixIcon: const Icon(Icons.search_rounded),
                hintText: isHi
                    ? 'सहेजी गई धाराएँ खोजें'
                    : 'Search Saved Provisions',
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: bookmarkList.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        isHi
                            ? 'कोई सहेजी गई धारा नहीं है।'
                            : 'No saved provisions yet.',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: tokens.textMuted),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: bookmarkList.length,
                    itemBuilder: (ctx, idx) {
                      return _SavedSectionTile(
                        bookmark: bookmarkList[idx],
                        searchQuery: _searchQuery,
                        lang: lang,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _SavedSectionTile extends ConsumerWidget {
  const _SavedSectionTile({
    required this.bookmark,
    required this.searchQuery,
    required this.lang,
  });

  final SavedBookmark bookmark;
  final String searchQuery;
  final AppLanguage lang;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(legalRepositoryProvider);
    final isHi = lang == AppLanguage.hi;
    final tokens = context.tokens;

    return FutureBuilder<LegalSection?>(
      future: repo.getSectionById(bookmark.sectionId),
      builder: (ctx, snap) {
        final section = snap.data;
        if (section == null) {
          return const SizedBox.shrink();
        }
        final title = section.localizedTitle(lang);
        if (searchQuery.isNotEmpty) {
          final q = searchQuery.toLowerCase();
          final matches = section.sectionNumber.toLowerCase().contains(q) ||
              title.toLowerCase().contains(q) ||
              section.shortActLabel.toLowerCase().contains(q);
          if (!matches) return const SizedBox.shrink();
        }

        return Card(
          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${section.shortActLabel} ${section.sectionNumber}',
                  style: Theme.of(ctx).textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: Theme.of(ctx).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.menu_book_outlined, size: 18),
                      label: Text(isHi ? 'धारा खोलें' : 'Open Section'),
                      onPressed: () => context.push('/section/${section.id}'),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: Icon(
                        Icons.bookmark_rounded,
                        size: 20,
                        color: tokens.gold,
                      ),
                      tooltip: isHi ? 'हटाएँ' : 'Remove',
                      onPressed: () => ref
                          .read(savedSectionsProvider.notifier)
                          .removeBookmark(sectionId: section.id),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
