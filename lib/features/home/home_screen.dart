import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/debouncer.dart';
import '../../data/models/incident_index.dart';
import '../../data/models/legal_section.dart';
import '../../data/providers/app_providers.dart';
import '../../data/repositories/legal_repository.dart';
import '../../shared/widgets/app_shell_scaffold.dart';
import '../../shared/widgets/motion_kit.dart';
import '../../shared/widgets/premium_ui_components.dart';
import '../../shared/widgets/section_mapping_card.dart';
import '../../shared/widgets/status_badges.dart';

enum _HomeSearchMode { section, incident }

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();
  final _debouncer = Debouncer(milliseconds: 180);

  _HomeSearchMode _mode = _HomeSearchMode.section;

  // Section search state
  List<SectionWithMappings> _results = [];
  int _totalResults = 0;
  bool _hasMoreResults = false;
  bool _isSearching = false;
  bool _loadingMore = false;

  // Incident search state
  List<IncidentKeywordEntry> _suggestions = [];
  List<IncidentSearchHit> _incidentHits = [];
  bool _isIncidentSearching = false;
  String? _incidentError;
  int _incidentSeq = 0;

  static const _popularIncidentKeys = [
    ('popTheft', 'Theft'),
    ('popMurder', 'Murder'),
    ('popRape', 'Rape'),
    ('popCheating', 'Cheating'),
    ('popKidnapping', 'Kidnapping'),
    ('popAssault', 'Assault'),
    ('popRobbery', 'Robbery'),
    ('popThreat', 'Criminal intimidation'),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  void _onModeChanged(_HomeSearchMode mode) {
    if (_mode == mode) return;
    setState(() {
      _mode = mode;
      _searchController.clear();
      _results = [];
      _totalResults = 0;
      _hasMoreResults = false;
      _isSearching = false;
      _suggestions = [];
      _incidentHits = [];
      _isIncidentSearching = false;
      _incidentError = null;
      _incidentSeq++;
    });
  }

  void _onQueryChanged(String value) {
    if (_mode == _HomeSearchMode.incident) {
      _onIncidentQueryChanged(value);
      return;
    }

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

  void _onIncidentQueryChanged(String value) {
    final query = value.trim();
    final seq = ++_incidentSeq;
    if (query.isEmpty) {
      setState(() {
        _suggestions = [];
        _incidentHits = [];
        _isIncidentSearching = false;
        _incidentError = null;
      });
      return;
    }

    setState(() {
      _isIncidentSearching = true;
      _incidentError = null;
    });

    _debouncer.run(() async {
      try {
        final repo = ref.read(incidentSearchRepositoryProvider);
        final suggs = await repo.suggestKeywords(query, limit: 6);
        final hits = await repo.searchIncidents(query, maxTopics: 6);
        if (mounted && seq == _incidentSeq) {
          setState(() {
            _suggestions = suggs;
            _incidentHits = hits;
            _isIncidentSearching = false;
          });
        }
      } catch (e) {
        if (mounted && seq == _incidentSeq) {
          setState(() {
            _isIncidentSearching = false;
            _incidentError = e.toString();
          });
        }
      }
    });
  }

  Future<void> _executeIncidentSearch(String term) async {
    FocusScope.of(context).unfocus();
    _searchController.text = term;
    _searchController.selection = TextSelection.collapsed(offset: term.length);
    final seq = ++_incidentSeq;
    setState(() {
      _suggestions = [];
      _isIncidentSearching = true;
      _incidentError = null;
    });
    try {
      final hits = await ref
          .read(incidentSearchRepositoryProvider)
          .searchIncidents(term, maxTopics: 6);
      if (mounted && seq == _incidentSeq) {
        setState(() {
          _incidentHits = hits;
          _isIncidentSearching = false;
        });
      }
    } catch (e) {
      if (mounted && seq == _incidentSeq) {
        setState(() {
          _isIncidentSearching = false;
          _incidentError = e.toString();
        });
      }
    }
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

  void _openCommencementDialog(AppLanguage lang) {
    showClaudeDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.get(lang, 'effectiveDate')),
        content: Text(AppStrings.get(lang, 'bnsCommencementDetail')),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(AppStrings.get(lang, 'ok')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final changesAsync = ref.watch(notableChangesProvider);
    final datasetInfo = ref.watch(datasetInfoProvider).valueOrNull;
    final queryActive = _searchController.text.trim().isNotEmpty;

    final ipcCountText = datasetInfo != null && datasetInfo.ipcCount > 0
        ? '${datasetInfo.ipcCount}'
        : '574';
    final bnsCountText = datasetInfo != null && datasetInfo.bnsNumberedCount > 0
        ? '${datasetInfo.bnsNumberedCount}'
        : '358';

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leadingWidth: 56,
        titleSpacing: 0,
        leading: SizedBox(
          width: 56,
          child: Center(
            child: IconButton(
              tooltip: 'Menu',
              constraints: const BoxConstraints(
                minWidth: AppSpacing.minTouchTarget,
                minHeight: AppSpacing.minTouchTarget,
              ),
              onPressed: AppShellScaffold.openDrawer,
              icon: const Icon(Icons.menu_rounded),
            ),
          ),
        ),
        title: LayoutBuilder(
          builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(1.0);
            final useTwoLines = constraints.maxWidth < 245 || scale > 1.15;
            return Text.rich(
              TextSpan(
                children: [
                  const TextSpan(
                    text: 'Chittor',
                    style: TextStyle(color: Colors.white),
                  ),
                  TextSpan(
                    text: 'Tech',
                    style: TextStyle(color: tokens.gold),
                  ),
                  TextSpan(
                    text: useTwoLines ? '\nIPC BNS Guide' : ' IPC BNS Guide',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              style: theme.textTheme.titleLarge?.copyWith(
                fontSize: useTwoLines ? 15.5 : 16.5,
                fontWeight: FontWeight.w700,
                height: 1.18,
              ),
            );
          },
        ),
        actions: [
          SizedBox(
            width: 56,
            child: Center(
              child: ExcludeSemantics(
                child: Icon(
                  Icons.balance_outlined,
                  color: tokens.gold,
                  size: 22,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              // Search Mode Selector: Section Search vs Incident Search
              SegmentedControlBar<_HomeSearchMode>(
                options: [
                  FilterOption(
                    value: _HomeSearchMode.section,
                    label: AppStrings.get(lang, 'sectionSearchTab'),
                  ),
                  FilterOption(
                    value: _HomeSearchMode.incident,
                    label: AppStrings.get(lang, 'incidentSearchTab'),
                  ),
                ],
                selected: _mode,
                onSelected: _onModeChanged,
              ),
              const SizedBox(height: AppSpacing.xs),

              // Search Field
              ElevatedSearchField(
                controller: _searchController,
                hintText: _mode == _HomeSearchMode.incident
                    ? AppStrings.get(lang, 'incidentSearchPlaceholder')
                    : AppStrings.get(lang, 'searchPlaceholder'),
                clearTooltip: AppStrings.get(lang, 'clearSearch'),
                onChanged: _onQueryChanged,
                onSubmitted: _mode == _HomeSearchMode.incident
                    ? (v) {
                        if (v.trim().isNotEmpty) _executeIncidentSearch(v.trim());
                      }
                    : null,
                onClear: () {
                  _searchController.clear();
                  _onQueryChanged('');
                },
              ),
              const SizedBox(height: AppSpacing.sm),

              if (_mode == _HomeSearchMode.incident)
                ..._buildIncidentBody(context, lang, queryActive)
              else if (queryActive) ...[
                if (_isSearching)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                    child: Center(child: CircularProgressIndicator.adaptive()),
                  )
                else if (_results.isEmpty)
                  EmptyStateView(
                    icon: Icons.search_off_rounded,
                    title: AppStrings.get(lang, 'noResultsTitle'),
                    subtitle: AppStrings.get(lang, 'noResultsBody'),
                  )
                else ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: Text(
                      AppStrings.showingOf(lang, _results.length, _totalResults),
                      style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  ..._results.map((item) {
                    final corr = item.primaryCorrespondence;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: SectionMappingCard(
                        item: item,
                        lang: lang,
                        expandable: true,
                        onTap: () => context.push('/section/${item.section.id}'),
                        onCompare: corr != null
                            ? () => context.push('/comparison/${corr.id}', extra: corr)
                            : null,
                      ),
                    );
                  }),
                  if (_hasMoreResults)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                      child: Center(
                        child: _loadingMore
                            ? const CircularProgressIndicator.adaptive()
                            : OutlinedButton(
                                onPressed: _loadMoreSearchResults,
                                child: Text(
                                  AppStrings.loadMoreRemaining(
                                    lang,
                                    _totalResults - _results.length,
                                  ),
                                ),
                              ),
                      ),
                    ),
                ],
              ] else ...[
                // 2. Compact Tappable Commencement Notice
                NoticeBanner(
                  tone: NoticeTone.gold,
                  icon: Icons.info_outline_rounded,
                  message: AppStrings.get(lang, 'bnsEffectiveBanner'),
                  trailing: Icon(Icons.chevron_right_rounded, color: tokens.caution, size: 20),
                  onTap: () => _openCommencementDialog(lang),
                ),
                const SizedBox(height: AppSpacing.md),

                // 3. Quick Reference Tiles (2-col compact, 4-col >= 560dp)
                Text(
                  AppStrings.get(lang, 'quickAccessTitle'),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = constraints.maxWidth >= 560 ? 4 : 2;
                    final tiles = [
                      _HomeTile(
                        label: AppStrings.get(lang, 'tileIpcSections'),
                        count: ipcCountText,
                        onTap: () {
                          ref.read(converterActFilterProvider.notifier).state = 'IPC_1860';
                          context.go('/converter');
                        },
                      ),
                      _HomeTile(
                        label: AppStrings.get(lang, 'tileBnsSections'),
                        count: bnsCountText,
                        onTap: () {
                          ref.read(converterActFilterProvider.notifier).state = 'BNS_2023';
                          context.go('/converter');
                        },
                      ),
                      _HomeTile(
                        label: AppStrings.get(lang, 'tileConverter'),
                        icon: Icons.swap_horiz_rounded,
                        onTap: () {
                          ref.read(converterActFilterProvider.notifier).state = null;
                          context.go('/converter');
                        },
                      ),
                      _HomeTile(
                        label: AppStrings.get(lang, 'tileSituations'),
                        icon: Icons.explore_outlined,
                        onTap: () => context.go('/situations'),
                      ),
                    ];

                    if (cols == 4) {
                      return Row(
                        children: List.generate(tiles.length, (i) {
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(right: i < tiles.length - 1 ? 10 : 0),
                              child: tiles[i],
                            ),
                          );
                        }),
                      );
                    }

                    return Column(
                      children: [
                        Row(
                          children: [
                            Expanded(child: tiles[0]),
                            const SizedBox(width: 10),
                            Expanded(child: tiles[1]),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(child: tiles[2]),
                            const SizedBox(width: 10),
                            Expanded(child: tiles[3]),
                          ],
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.lg),

                // 4. What Actually Changed? Preview Rows
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.get(lang, 'featureChangedTitle'),
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.go('/notable-changes'),
                      child: Text(AppStrings.get(lang, 'viewAll')),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                changesAsync.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: Center(child: CircularProgressIndicator.adaptive()),
                  ),
                  error: (_, _) => const SizedBox.shrink(),
                  data: (changes) {
                    final preview = changes.take(3).toList();
                    return Column(
                      children: List.generate(preview.length, (idx) {
                        final c = preview[idx];
                        final src = c.sourceSection;
                        final tgt = c.targetSection;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                          child: StaggeredEntrance(
                            index: idx,
                            child: Card(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                                onTap: () => context.push('/comparison/${c.id}', extra: c),
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 6,
                                        crossAxisAlignment: WrapCrossAlignment.center,
                                        children: [
                                          IdTag(
                                            label: src?.localizedCode(lang) ?? AppStrings.get(lang, 'newInBns'),
                                            color: tokens.ipc,
                                            bg: tokens.ipcBg,
                                          ),
                                          Icon(Icons.chevron_right_rounded, size: 18, color: tokens.textMuted),
                                          IdTag(
                                            label: tgt?.localizedCode(lang) ?? AppStrings.get(lang, 'omittedLabel'),
                                            color: tokens.bns,
                                            bg: tokens.bnsBg,
                                          ),
                                          MappingBadge(type: c.mappingType, lang: lang),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        tgt?.localizedTitle(lang) ??
                                            src?.localizedTitle(lang) ??
                                            c.localizedExplanation(lang),
                                        style: theme.textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        c.localizedExplanation(lang),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildIncidentBody(
    BuildContext context,
    AppLanguage lang,
    bool queryActive,
  ) {
    final tokens = context.tokens;
    final theme = Theme.of(context);

    if (!queryActive) {
      return [
        NoticeBanner(
          tone: NoticeTone.green,
          icon: Icons.shield_outlined,
          message: AppStrings.get(lang, 'incidentLegalNotice'),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                AppStrings.get(lang, 'popularIncidents'),
                style: theme.textTheme.titleMedium,
              ),
            ),
            TextButton(
              onPressed: () => context.go('/situations'),
              child: Text(AppStrings.get(lang, 'allCategories')),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: _popularIncidentKeys.map((entry) {
            final label = AppStrings.get(lang, entry.$1);
            return ActionChip(
              label: Text(label),
              onPressed: () => _executeIncidentSearch(label),
            );
          }).toList(),
        ),
      ];
    }

    return [
      if (_suggestions.isNotEmpty) ...[
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _suggestions.map((s) {
            return ActionChip(
              avatar: Icon(Icons.search_rounded, size: 15, color: tokens.navy),
              label: Text(s.keyword),
              onPressed: () => _executeIncidentSearch(s.keyword),
            );
          }).toList(),
        ),
        const SizedBox(height: AppSpacing.sm),
      ],
      if (_isIncidentSearching)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
          child: Center(child: CircularProgressIndicator.adaptive()),
        )
      else if (_incidentError != null)
        EmptyStateView(
          icon: Icons.error_outline_rounded,
          title: AppStrings.get(lang, 'noResultsTitle'),
          subtitle: _incidentError!,
        )
      else if (_incidentHits.isEmpty)
        EmptyStateView(
          icon: Icons.search_off_rounded,
          title: AppStrings.get(lang, 'noMatchingIncident'),
          subtitle: AppStrings.get(lang, 'noResultsBody'),
        )
      else ...[
        NoticeBanner(
          tone: NoticeTone.green,
          icon: Icons.shield_outlined,
          message: AppStrings.get(lang, 'incidentLegalNotice'),
        ),
        const SizedBox(height: AppSpacing.sm),
        ..._incidentHits.map((hit) {
          final specialLim = hit.topic.localizedSpecialLawLimitation(lang);
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hit.topic.localizedCategory(lang),
                  style: theme.textTheme.labelSmall?.copyWith(color: tokens.navy),
                ),
                const SizedBox(height: 2),
                Text(
                  hit.topic.localizedTitle(lang),
                  style: theme.textTheme.titleMedium,
                ),
                if (specialLim != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  NoticeBanner(
                    tone: NoticeTone.red,
                    icon: Icons.info_outline_rounded,
                    message: specialLim,
                  ),
                ],
                const SizedBox(height: AppSpacing.xs),
                ...hit.provisions.map((prov) {
                  final sec = prov.section;
                  final isBns = sec.actCode == 'BNS_2023';
                  final corr = prov.primaryCorrespondence;
                  final status = switch (prov.spec.verificationStatus) {
                    'verified' => VerificationStatus.verified,
                    'needs_review' => VerificationStatus.needsReview,
                    _ => VerificationStatus.pendingVerification,
                  };

                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                IdTag(
                                  label: sec.localizedCode(lang),
                                  color: isBns ? tokens.bns : tokens.ipc,
                                  bg: isBns ? tokens.bnsBg : tokens.ipcBg,
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE6E9F1),
                                    borderRadius: BorderRadius.circular(AppSpacing.radiusId),
                                  ),
                                  child: Text(
                                    prov.spec.localizedRole(lang),
                                    style: theme.textTheme.labelSmall?.copyWith(color: tokens.text),
                                  ),
                                ),
                                if (corr != null)
                                  MappingBadge(type: corr.mappingType, lang: lang),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              sec.localizedTitle(lang),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              prov.spec.localizedNote(lang),
                              style: theme.textTheme.bodySmall,
                            ),
                            if (sec.punishmentSummary != null &&
                                sec.punishmentSummary!.trim().isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                '${AppStrings.get(lang, 'punishmentBnssLabel')}: ${sec.punishmentSummary}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                            const SizedBox(height: 6),
                            VerificationBadge(
                              status: status,
                              lang: lang,
                              compact: true,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: [
                                PressScale(
                                  child: FilledButton(
                                    onPressed: () => context.push('/section/${sec.id}'),
                                    child: Text(AppStrings.get(lang, 'openSection')),
                                  ),
                                ),
                                if (corr != null)
                                  PressScale(
                                    child: OutlinedButton(
                                      onPressed: () => context.push(
                                        '/comparison/${corr.id}',
                                        extra: corr,
                                      ),
                                      child: Text(AppStrings.get(lang, 'compareBtn')),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          );
        }),
      ],
    ];
  }
}

class _HomeTile extends StatelessWidget {
  const _HomeTile({
    required this.label,
    required this.onTap,
    this.count,
    this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final String? count;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);

    return PressScale(
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 84),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (count != null) ...[
                    Text(
                      label,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      count!,
                      style: theme.textTheme.headlineLarge?.copyWith(
                        color: tokens.navy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ] else ...[
                    Icon(icon, size: 24, color: tokens.navy),
                    const SizedBox(height: 6),
                    Text(
                      label,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: tokens.text,
                      ),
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
}
