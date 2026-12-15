import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/bookmark_models.dart';
import '../../data/models/legal_section.dart';
import '../../data/providers/app_providers.dart';
import '../../shared/widgets/premium_ui_components.dart';
import '../../shared/widgets/status_badges.dart';

/// Feature 3: My Quick Book.
/// 100% local bookmarks, custom folders, personal notes, pins, recents, and undoable removal.
class QuickBookScreen extends ConsumerStatefulWidget {
  const QuickBookScreen({super.key});

  @override
  ConsumerState<QuickBookScreen> createState() => _QuickBookScreenState();
}

class _QuickBookScreenState extends ConsumerState<QuickBookScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedFilter; // null = All, 'pinned', 'recent', or folderId
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _createFolderDialog(AppLanguage lang) async {
    final ctrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.get(lang, 'newFolder')),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(
            hintText: AppStrings.get(lang, 'folderNameHint'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.get(lang, 'cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: Text(AppStrings.get(lang, 'save')),
          ),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) {
      await ref.read(bookmarkRepositoryProvider).createFolder(name);
      ref.invalidate(bookmarkFoldersProvider);
    }
  }

  Future<void> _editNoteSheet(
    BookmarkItem item,
    LegalSection section,
    List<BookmarkFolder> folders,
    AppLanguage lang,
  ) async {
    final noteCtrl = TextEditingController(text: item.personalNote);
    String? folderId = item.folderId;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            MediaQuery.viewInsetsOf(ctx).bottom + AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${section.displayCode} — ${section.localizedTitle(lang)}',
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                AppStrings.get(lang, 'notePrivacyNotice'),
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: noteCtrl,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: AppStrings.get(lang, 'addNote'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                ),
              ),
              if (folders.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<String?>(
                  initialValue: folderId,
                  decoration: InputDecoration(
                    labelText: AppStrings.get(lang, 'folders'),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                  ),
                  items: [
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text(AppStrings.get(lang, 'allSaved')),
                    ),
                    ...folders.map(
                      (f) => DropdownMenuItem<String?>(
                        value: f.id,
                        child: Text(f.name),
                      ),
                    ),
                  ],
                  onChanged: (val) => setModalState(() => folderId = val),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(AppStrings.get(lang, 'save')),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (saved == true) {
      await ref.read(bookmarkRepositoryProvider).saveBookmark(
            item.copyWith(
              personalNote: noteCtrl.text.trim(),
              folderId: folderId,
              clearFolder: folderId == null,
              updatedAt: DateTime.now().toIso8601String(),
            ),
          );
      ref.invalidate(bookmarksProvider);
    }
  }

  Future<void> _removeWithUndo(BookmarkItem item, AppLanguage lang) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.get(lang, 'confirmDelete')),
        content: Text(AppStrings.get(lang, 'confirmDeleteBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppStrings.get(lang, 'cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(AppStrings.get(lang, 'remove')),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    final repo = ref.read(bookmarkRepositoryProvider);
    await repo.removeBookmark(item.sectionId);
    ref.invalidate(bookmarksProvider);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppStrings.get(lang, 'deletedUndo')),
        action: SnackBarAction(
          label: AppStrings.get(lang, 'undo'),
          onPressed: () async {
            await repo.saveBookmark(item);
            ref.invalidate(bookmarksProvider);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final bookmarksAsync = ref.watch(bookmarksProvider);
    final foldersAsync = ref.watch(bookmarkFoldersProvider);
    final recentsAsync = ref.watch(recentSectionsProvider);
    final legalRepo = ref.watch(legalRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get(lang, 'featureQuickBookTitle')),
        actions: [
          Semantics(
            button: true,
            label: AppStrings.get(lang, 'newFolder'),
            child: IconButton(
              tooltip: AppStrings.get(lang, 'newFolder'),
              onPressed: () => _createFolderDialog(lang),
              icon: const Icon(Icons.create_new_folder_outlined),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.xs,
                ),
                child: ElevatedSearchField(
                  controller: _searchController,
                  hintText: AppStrings.get(lang, 'searchSavedHint'),
                  clearTooltip: AppStrings.get(lang, 'clearSearch'),
                  onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                  onClear: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                ),
              ),
              foldersAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
                data: (folders) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: SingleRowFilterBar<String?>(
                    options: [
                      FilterOption(value: null, label: AppStrings.get(lang, 'allSaved')),
                      FilterOption(
                        value: 'pinned',
                        label: AppStrings.get(lang, 'pinned'),
                        icon: Icons.push_pin_outlined,
                      ),
                      FilterOption(
                        value: 'recent',
                        label: AppStrings.get(lang, 'recentlyViewed'),
                        icon: Icons.history_rounded,
                      ),
                      ...folders.map(
                        (f) => FilterOption<String?>(
                          value: f.id,
                          label: f.name,
                          icon: Icons.folder_outlined,
                        ),
                      ),
                    ],
                    selected: _selectedFilter,
                    onSelected: (val) => setState(() => _selectedFilter = val),
                  ),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: _selectedFilter == 'recent'
                    ? _RecentSectionsTab(recentsAsync: recentsAsync, lang: lang)
                    : bookmarksAsync.when(
                        loading: () => const Center(child: CircularProgressIndicator.adaptive()),
                        error: (e, _) => Center(child: Text(e.toString())),
                        data: (bookmarks) {
                          if (bookmarks.isEmpty) {
                            return _EmptyQuickBookState(
                              lang: lang,
                              onBrowse: () => context.push('/converter'),
                            );
                          }

                          final filtered = bookmarks.where((b) {
                            if (_selectedFilter == 'pinned' && !b.isPinned) return false;
                            if (_selectedFilter != null &&
                                _selectedFilter != 'pinned' &&
                                _selectedFilter != 'recent' &&
                                b.folderId != _selectedFilter) {
                              return false;
                            }
                            return true;
                          }).toList();

                          return FutureBuilder<List<LegalSection>>(
                            future: legalRepo.getSectionsByIds(
                              filtered.map((e) => e.sectionId).toList(),
                            ),
                            builder: (context, snap) {
                              if (!snap.hasData) {
                                return const Center(
                                    child: CircularProgressIndicator.adaptive());
                              }
                              final secMap = {for (final s in snap.data!) s.id: s};
                              final folders = foldersAsync.valueOrNull ?? [];

                              final visible = filtered.where((bm) {
                                if (_query.isEmpty) return true;
                                final sec = secMap[bm.sectionId];
                                final haystack = [
                                  bm.personalNote,
                                  sec?.displayCode ?? '',
                                  sec?.sectionTitleEn ?? '',
                                  sec?.sectionTitleHi ?? '',
                                ].join(' ').toLowerCase();
                                return haystack.contains(_query);
                              }).toList();

                              if (visible.isEmpty) {
                                return EmptyStateView(
                                  icon: Icons.search_off_rounded,
                                  title: AppStrings.get(lang, 'noResultsTitle'),
                                  subtitle: AppStrings.get(lang, 'noResultsBody'),
                                );
                              }

                              return ListView.separated(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                itemCount: visible.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: AppSpacing.xs),
                                itemBuilder: (context, index) {
                                  final bm = visible[index];
                                  final sec = secMap[bm.sectionId];
                                  if (sec == null) return const SizedBox.shrink();
                                  String? folderName;
                                  if (bm.folderId != null) {
                                    for (final f in folders) {
                                      if (f.id == bm.folderId) {
                                        folderName = f.name;
                                        break;
                                      }
                                    }
                                  }

                                  return Card(
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                                      onTap: () => context.push('/section/${sec.id}'),
                                      child: Padding(
                                        padding: const EdgeInsets.all(AppSpacing.md),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 3,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .secondaryContainer,
                                                    borderRadius: BorderRadius.circular(
                                                        AppSpacing.radiusSm),
                                                  ),
                                                  child: Text(
                                                    sec.displayCode,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .labelLarge
                                                        ?.copyWith(
                                                          color: Theme.of(context)
                                                              .colorScheme
                                                              .onSecondaryContainer,
                                                        ),
                                                  ),
                                                ),
                                                if (folderName != null) ...[
                                                  const SizedBox(width: AppSpacing.xs),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 3,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .surfaceContainerHighest,
                                                      borderRadius: BorderRadius.circular(
                                                          AppSpacing.radiusSm),
                                                    ),
                                                    child: Text(
                                                      folderName,
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .labelSmall,
                                                    ),
                                                  ),
                                                ],
                                                const Spacer(),
                                                IconButton(
                                                  visualDensity: VisualDensity.compact,
                                                  tooltip: AppStrings.get(lang, 'pinned'),
                                                  icon: Icon(
                                                    bm.isPinned
                                                        ? Icons.push_pin_rounded
                                                        : Icons.push_pin_outlined,
                                                    size: 20,
                                                    color: bm.isPinned
                                                        ? Theme.of(context)
                                                            .colorScheme
                                                            .primary
                                                        : null,
                                                  ),
                                                  onPressed: () async {
                                                    await ref
                                                        .read(bookmarkRepositoryProvider)
                                                        .saveBookmark(bm.copyWith(
                                                          isPinned: !bm.isPinned,
                                                          updatedAt: DateTime.now()
                                                              .toIso8601String(),
                                                        ));
                                                    ref.invalidate(bookmarksProvider);
                                                  },
                                                ),
                                                IconButton(
                                                  visualDensity: VisualDensity.compact,
                                                  tooltip: AppStrings.get(lang, 'editNote'),
                                                  icon: const Icon(Icons.edit_note_rounded,
                                                      size: 22),
                                                  onPressed: () =>
                                                      _editNoteSheet(bm, sec, folders, lang),
                                                ),
                                                IconButton(
                                                  visualDensity: VisualDensity.compact,
                                                  tooltip: AppStrings.get(lang, 'remove'),
                                                  icon: const Icon(
                                                      Icons.delete_outline_rounded,
                                                      size: 20),
                                                  onPressed: () => _removeWithUndo(bm, lang),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: AppSpacing.xs),
                                            Text(
                                              sec.localizedTitle(lang),
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium,
                                            ),
                                          if (bm.personalNote.isNotEmpty) ...[
                                            const SizedBox(height: AppSpacing.xs),
                                            Container(
                                              width: double.infinity,
                                              padding: const EdgeInsets.all(AppSpacing.sm),
                                              decoration: BoxDecoration(
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .surfaceContainerHighest,
                                                borderRadius: BorderRadius.circular(
                                                    AppSpacing.radiusSm),
                                              ),
                                              child: Text(
                                                bm.personalNote,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                                },
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyQuickBookState extends StatelessWidget {
  const _EmptyQuickBookState({
    required this.lang,
    required this.onBrowse,
  });

  final AppLanguage lang;
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bookmark_border_rounded,
                size: 48, color: theme.colorScheme.outline),
            const SizedBox(height: AppSpacing.md),
            Text(
              AppStrings.get(lang, 'featureQuickBookTitle'),
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              AppStrings.get(lang, 'notePrivacyNotice'),
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: onBrowse,
              icon: const Icon(Icons.menu_book_rounded, size: 18),
              label: Text(AppStrings.get(lang, 'browseSections')),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentSectionsTab extends StatelessWidget {
  const _RecentSectionsTab({
    required this.recentsAsync,
    required this.lang,
  });

  final AsyncValue<List<LegalSection>> recentsAsync;
  final AppLanguage lang;

  @override
  Widget build(BuildContext context) {
    return recentsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator.adaptive()),
      error: (e, _) => Center(child: Text(e.toString())),
      data: (recents) {
        if (recents.isEmpty) {
          return EmptyStateView(
            icon: Icons.history_rounded,
            title: AppStrings.get(lang, 'recentlyViewed'),
            subtitle: AppStrings.get(lang, 'noRecentYet'),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: recents.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
          itemBuilder: (context, index) {
            final sec = recents[index];
            return Card(
              child: ListTile(
                title: Text('${sec.displayCode} — ${sec.localizedTitle(lang)}'),
                subtitle: sec.localizedExplanation(lang) != null
                    ? Text(sec.localizedExplanation(lang)!,
                        maxLines: 1, overflow: TextOverflow.ellipsis)
                    : null,
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push('/section/${sec.id}'),
              ),
            );
          },
        );
      },
    );
  }
}
