import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/debouncer.dart';
import '../../data/providers/app_providers.dart';
import '../../data/repositories/legal_repository.dart';
import '../../shared/widgets/section_mapping_card.dart';
import '../../shared/widgets/status_badges.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  final Debouncer _debouncer = Debouncer(milliseconds: 140);

  List<SectionWithMappings> _results = [];
  bool _isSearching = false;
  bool _hasFocused = false;

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(() {
      if (mounted) {
        setState(() => _hasFocused = _searchFocus.hasFocus);
      }
    });
  }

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
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);
    _debouncer.run(() async {
      final repo = ref.read(legalRepositoryProvider);
      final matches = await repo.searchSectionsWithMappings(query, limit: 15);
      if (mounted && _searchController.text.trim() == query) {
        setState(() {
          _results = matches;
          _isSearching = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final theme = Theme.of(context);
    final recentsAsync = ref.watch(recentSectionsProvider);
    final bookmarksAsync = ref.watch(bookmarksProvider);
    final queryActive = _searchController.text.trim().isNotEmpty;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
            child: CustomScrollView(
              slivers: [
                // Compact Branded Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.sm,
                      AppSpacing.sm,
                      AppSpacing.xs,
                    ),
                    child: Row(
                      children: [
                        Image.asset(
                          AppConstants.officialLogoAsset,
                          width: 34,
                          height: 34,
                          semanticLabel: AppConstants.appName,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppStrings.get(lang, 'appTitle'),
                                style: theme.textTheme.titleMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  OfflineBadge(lang: lang),
                                  const SizedBox(width: AppSpacing.xs),
                                  Flexible(
                                    child: Text(
                                      AppStrings.get(lang, 'appSubtitle'),
                                      style: theme.textTheme.bodySmall,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Semantics(
                          button: true,
                          label: AppStrings.get(lang, 'language'),
                          child: IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: AppStrings.get(lang, 'language'),
                            onPressed: () => setAppLanguage(
                              ref,
                              lang == AppLanguage.en ? AppLanguage.hi : AppLanguage.en,
                            ),
                            icon: Text(
                              lang == AppLanguage.en ? 'हि' : 'EN',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                        ),
                        Semantics(
                          button: true,
                          label: AppStrings.get(lang, 'settings'),
                          child: IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: AppStrings.get(lang, 'settings'),
                            onPressed: () => context.push('/settings'),
                            icon: const Icon(Icons.tune_rounded, size: 22),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Hero Search Input
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.xs,
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                        boxShadow: _hasFocused
                            ? [
                                BoxShadow(
                                  color: theme.colorScheme.primary.withValues(alpha: 0.08),
                                  blurRadius: 14,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : const [],
                      ),
                      child: TextField(
                        controller: _searchController,
                        focusNode: _searchFocus,
                        onChanged: _onQueryChanged,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: AppStrings.get(lang, 'searchPlaceholder'),
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: queryActive
                              ? IconButton(
                                  tooltip: AppStrings.get(lang, 'clearSearch'),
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
                ),

                if (!queryActive)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                      child: Text(
                        AppStrings.get(lang, 'searchExamples'),
                        style: theme.textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),

                // Search Results or Dashboard
                if (queryActive) ...[
                  if (_isSearching)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.lg),
                        child: Center(child: CircularProgressIndicator.adaptive()),
                      ),
                    )
                  else if (_results.isEmpty)
                    SliverToBoxAdapter(
                      child: EmptyStateView(
                        icon: Icons.search_off_rounded,
                        title: AppStrings.get(lang, 'noResultsTitle'),
                        subtitle: AppStrings.get(lang, 'noResultsBody'),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      sliver: SliverList.separated(
                        itemCount: _results.length,
                        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
                        itemBuilder: (context, index) {
                          final item = _results[index];
                          return SectionMappingCard(
                            item: item,
                            lang: lang,
                            onTap: () => context.push('/section/${item.section.id}'),
                          );
                        },
                      ),
                    ),
                ] else ...[
                  // 2x2 Balanced Action Grid (fits cleanly above the fold)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.md,
                        AppSpacing.md,
                        AppSpacing.xs,
                      ),
                      child: Text(
                        AppStrings.get(lang, 'coreFeatures'),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                      child: Column(
                        children: [
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: _ActionTile(
                                    icon: Icons.swap_horiz_rounded,
                                    title: AppStrings.get(lang, 'featureConverterTitle'),
                                    subtitle: AppStrings.get(lang, 'featureConverterDesc'),
                                    onTap: () => context.push('/converter'),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: _ActionTile(
                                    icon: Icons.compare_arrows_rounded,
                                    title: AppStrings.get(lang, 'featureChangedTitle'),
                                    subtitle: AppStrings.get(lang, 'featureChangedDesc'),
                                    onTap: () => context.push('/notable-changes'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: _ActionTile(
                                    icon: Icons.bookmark_outline_rounded,
                                    title: AppStrings.get(lang, 'featureQuickBookTitle'),
                                    subtitle: AppStrings.get(lang, 'featureQuickBookDesc'),
                                    badgeCount: bookmarksAsync.valueOrNull?.length,
                                    onTap: () => context.push('/quick-book'),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: _ActionTile(
                                    icon: Icons.fact_check_outlined,
                                    title: AppStrings.get(lang, 'featureSituationTitle'),
                                    subtitle: AppStrings.get(lang, 'featureSituationDesc'),
                                    onTap: () => context.push('/situations'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Compact Transitional Notice
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.md,
                        AppSpacing.md,
                        AppSpacing.xs,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 16,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                AppStrings.get(lang, 'transitionalBanner'),
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Recently Viewed Sections
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.md,
                        AppSpacing.md,
                        AppSpacing.xs,
                      ),
                      child: Text(
                        AppStrings.get(lang, 'recentlyViewed'),
                        style: theme.textTheme.labelLarge,
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        0,
                        AppSpacing.md,
                        AppSpacing.lg,
                      ),
                      child: recentsAsync.when(
                        loading: () => const SizedBox.shrink(),
                        error: (_, _) => const SizedBox.shrink(),
                        data: (recents) {
                          if (recents.isEmpty) {
                            return Text(
                              AppStrings.get(lang, 'noRecentYet'),
                              style: theme.textTheme.bodySmall,
                            );
                          }
                          return Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children: recents.map((sec) {
                              return ActionChip(
                                label: Text(
                                  '${sec.displayCode} · ${sec.localizedTitle(lang)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                onPressed: () => context.push('/section/${sec.id}'),
                              );
                            }).toList(),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badgeCount,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: '$title. $subtitle',
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      ),
                      child: Icon(
                        icon,
                        size: 20,
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                    ),
                    const Spacer(),
                    if (badgeCount != null && badgeCount! > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                        ),
                        child: Text('$badgeCount', style: theme.textTheme.labelSmall),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  title,
                  style: theme.textTheme.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
