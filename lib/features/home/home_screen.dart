import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/debouncer.dart';
import '../../data/providers/app_providers.dart';
import '../../data/repositories/legal_repository.dart';
import '../../shared/widgets/premium_ui_components.dart';
import '../../shared/widgets/section_mapping_card.dart';
import '../../shared/widgets/status_badges.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  final _debouncer = Debouncer(milliseconds: 220);
  List<SectionWithMappings> _results = [];
  int _totalResults = 0;
  bool _hasMoreResults = false;
  bool _isSearching = false;
  bool _loadingMore = false;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    final query = value.trim();
    if (query.isEmpty) {
      setState(() {
        _results = [];
        _totalResults = 0;
        _hasMoreResults = false;
        _isSearching = false;
        _loadingMore = false;
      });
      return;
    }

    setState(() => _isSearching = true);
    _debouncer.run(() async {
      final repo = ref.read(legalRepositoryProvider);
      final page = await repo.searchSectionsWithMappingsPaged(query, limit: 30, offset: 0);
      if (mounted && _searchController.text.trim() == query) {
        setState(() {
          _results = page.items;
          _totalResults = page.totalCount;
          _hasMoreResults = page.hasMore;
          _isSearching = false;
        });
      }
    });
  }

  Future<void> _loadMoreSearchResults() async {
    final query = _searchController.text.trim();
    if (query.isEmpty || _loadingMore || !_hasMoreResults) return;
    setState(() => _loadingMore = true);
    final page = await ref
        .read(legalRepositoryProvider)
        .searchSectionsWithMappingsPaged(query, limit: 30, offset: _results.length);
    if (mounted && _searchController.text.trim() == query) {
      setState(() {
        _results = [..._results, ...page.items];
        _totalResults = page.totalCount;
        _hasMoreResults = page.hasMore;
        _loadingMore = false;
      });
    }
  }

  void _applyQuickQuery(String query) {
    _searchController.text = query;
    _searchController.selection = TextSelection.collapsed(offset: query.length);
    _onQueryChanged(query);
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final recentsAsync = ref.watch(recentSectionsProvider);
    final changesAsync = ref.watch(notableChangesProvider);
    final queryActive = _searchController.text.trim().isNotEmpty;

    final titleColor = isDark ? AppColors.textPrimaryDark : AppColors.primaryLight;
    final headerSurface = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final quickQueries = lang == AppLanguage.hi
        ? const ['IPC 302', 'BNS 103(1)', 'IPC 420', 'चोरी']
        : const ['IPC 302', 'BNS 103(1)', 'IPC 420', 'Theft'];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
              child: CustomScrollView(
                slivers: [
                  // Refined Clean Surface Header (Deep Navy Title, Gold Accent, No Bright Blue)
                  SliverToBoxAdapter(
                    child: Container(
                      decoration: BoxDecoration(
                        color: headerSurface,
                        border: Border(
                          bottom: BorderSide(color: theme.colorScheme.outline, width: 0.8),
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.sm,
                        AppSpacing.xs,
                        AppSpacing.sm,
                      ),
                      child: Row(
                        children: [
                          Image.asset(
                            AppConstants.officialLogoAsset,
                            width: 30,
                            height: 30,
                            semanticLabel: AppConstants.appName,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.get(lang, 'appTitle'),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: titleColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  AppStrings.get(lang, 'appSubtitle'),
                                  style: theme.textTheme.bodySmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              ref.read(languageProvider.notifier).state =
                                  lang == AppLanguage.en ? AppLanguage.hi : AppLanguage.en;
                            },
                            style: TextButton.styleFrom(
                              minimumSize: const Size(40, 36),
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                            ),
                            child: Text(lang == AppLanguage.en ? 'हिन्दी' : 'EN'),
                          ),
                          IconButton(
                            tooltip: AppStrings.get(lang, 'settingsTitle'),
                            onPressed: () => context.push('/settings'),
                            icon: const Icon(Icons.settings_outlined),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Search Bar
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.sm,
                        AppSpacing.md,
                        AppSpacing.xs,
                      ),
                      child: TextField(
                        controller: _searchController,
                        focusNode: _searchFocus,
                        onChanged: _onQueryChanged,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: AppStrings.get(lang, 'searchHint'),
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: queryActive
                              ? IconButton(
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: () {
                                    _searchController.clear();
                                    _onQueryChanged('');
                                  },
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),

                  if (queryActive) ...[
                    if (_isSearching)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: CircularProgressIndicator.adaptive()),
                      )
                    else if (_results.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: EmptyStateView(
                          icon: Icons.search_off_rounded,
                          title: AppStrings.get(lang, 'noResultsTitle'),
                          subtitle: AppStrings.get(lang, 'noResultsBody'),
                        ),
                      )
                    else ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, 0),
                          child: SectionHeaderLabel(
                            title: 'Showing ${_results.length} of $_totalResults ${AppStrings.get(lang, 'provisionsLabel')}',
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        sliver: SliverList.separated(
                          itemCount: _results.length + (_hasMoreResults ? 1 : 0),
                          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
                          itemBuilder: (context, index) {
                            if (index == _results.length) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                                child: Center(
                                  child: _loadingMore
                                      ? const CircularProgressIndicator.adaptive()
                                      : OutlinedButton(
                                          onPressed: _loadMoreSearchResults,
                                          child: Text('Load more (${_totalResults - _results.length} remaining)'),
                                        ),
                                ),
                              );
                            }
                            final item = _results[index];
                            return SectionMappingCard(
                              item: item,
                              lang: lang,
                              onTap: () => context.push('/section/${item.section.id}'),
                            );
                          },
                        ),
                      ),
                    ],
                  ] else ...[
                    // Development Dataset Preview Indicator (only when USE_STAGING_DB=true)
                    if (AppConstants.useStagingDataset)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xs),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                            onTap: () => _showDevDatasetDialog(context),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                                border: Border.all(color: theme.colorScheme.secondary.withValues(alpha: 0.45)),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.science_outlined, size: 15, color: theme.colorScheme.secondary),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      'LEGAL DATASET — DEVELOPMENT PREVIEW (Tap for DB stats)',
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: theme.colorScheme.onSecondaryContainer,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Icon(Icons.info_outline_rounded, size: 15, color: theme.colorScheme.secondary),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                    // Quick-Query Chips
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 36,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                          itemCount: quickQueries.length,
                          separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
                          itemBuilder: (context, index) {
                            final q = quickQueries[index];
                            final chipAccent = isDark ? AppColors.tabHomeDark : AppColors.tabHomeLight;
                            return ActionChip(
                              label: Text(
                                q,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: chipAccent,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              visualDensity: VisualDensity.compact,
                              onPressed: () => _applyQuickQuery(q),
                            );
                          },
                        ),
                      ),
                    ),

                    // Direct Browse All IPC / BNS Entry Buttons
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
                        child: Consumer(
                          builder: (context, ref, _) {
                            final info = ref.watch(datasetInfoProvider).valueOrNull;
                            final ipcCount = info?.ipcCount ?? 574;
                            final bnsCount = info?.bnsNumberedCount ?? 358;
                            return Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      ref.read(converterActFilterProvider.notifier).state = 'IPC_1860';
                                      StatefulNavigationShell.of(context).goBranch(1);
                                    },
                                    icon: const Icon(Icons.gavel_rounded, size: 16),
                                    label: Text('Browse IPC ($ipcCount)'),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      ref.read(converterActFilterProvider.notifier).state = 'BNS_2023';
                                      StatefulNavigationShell.of(context).goBranch(1);
                                    },
                                    icon: const Icon(Icons.menu_book_rounded, size: 16),
                                    label: Text('Browse BNS ($bnsCount)'),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),

                    // Legal Transition Notice
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                            border: Border.all(color: theme.colorScheme.outline, width: 0.8),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.info_outline_rounded, size: 18, color: theme.colorScheme.primary),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(
                                  AppStrings.get(lang, 'bnsEffectiveBanner'),
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Notable Changes Preview
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xs),
                        child: SectionHeaderLabel(title: AppStrings.get(lang, 'featureChangedTitle')),
                      ),
                    ),
                    changesAsync.when(
                      data: (items) {
                        final preview = items.take(3).toList();
                        if (preview.isEmpty) {
                          return const SliverToBoxAdapter(child: SizedBox.shrink());
                        }
                        return SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                          sliver: SliverList.separated(
                            itemCount: preview.length,
                            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
                            itemBuilder: (context, index) {
                              final c = preview[index];
                              return Card(
                                child: ListTile(
                                  dense: true,
                                  title: Text(
                                    '${c.sourceSection?.displayCode ?? 'IPC'} → ${c.targetSection?.displayCode ?? 'BNS'}',
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  subtitle: Text(
                                    c.localizedExplanation(lang),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: const Icon(Icons.chevron_right_rounded),
                                  onTap: () => context.push('/comparison/${c.id}', extra: c),
                                ),
                              );
                            },
                          ),
                        );
                      },
                      loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
                      error: (_, _) => const SliverToBoxAdapter(child: SizedBox.shrink()),
                    ),

                    // Recently Viewed
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xs),
                        child: SectionHeaderLabel(title: AppStrings.get(lang, 'recentlyViewed')),
                      ),
                    ),
                    recentsAsync.when(
                      data: (items) {
                        if (items.isEmpty) {
                          return SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.lg),
                              child: Text(
                                AppStrings.get(lang, 'noRecents'),
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                          );
                        }
                        return SliverPadding(
                          padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.lg),
                          sliver: SliverList.separated(
                            itemCount: items.length,
                            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
                            itemBuilder: (context, index) {
                              final s = items[index];
                              return Card(
                                child: ListTile(
                                  dense: true,
                                  leading: CircleAvatar(
                                    radius: 16,
                                    child: Text(
                                      s.shortActLabel,
                                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  title: Text(s.displayCode, style: theme.textTheme.titleSmall),
                                  subtitle: Text(
                                    s.localizedTitle(lang),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: const Icon(Icons.chevron_right_rounded),
                                  onTap: () => context.push('/section/${s.id}'),
                                ),
                              );
                            },
                          ),
                        );
                      },
                      loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
                      error: (_, _) => const SliverToBoxAdapter(child: SizedBox.shrink()),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showDevDatasetDialog(BuildContext context) async {
    final info = await ref.read(legalRepositoryProvider).getDatasetInfo();
    if (!context.mounted) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Legal Dataset — Development Preview'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dataset Version: ${info.version}'),
            const SizedBox(height: 6),
            Text('Total Legal Records: ${info.totalSections}'),
            Text('IPC Records: ${info.ipcCount} (Repealed: ${info.repealedCount}, Source Unavailable: ${info.unresolvedIpcCount})'),
            Text('BNS Records: ${info.bnsCount} (${info.bnsNumberedCount} numbered + ${info.bnsCompatCount} compat IDs)'),
            Text('BNS Subsections: ${info.subsectionsCount}'),
            Text('IPC–BNS Correspondences: ${info.correspondencesCount}'),
            const SizedBox(height: 8),
            const Text(
              'Offline SQLite (FTS5 enabled). Note: Some IPC/Hindi statutory texts and mappings remain under verification and are NOT officially certified.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close')),
        ],
      ),
    );
  }
}
