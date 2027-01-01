import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/debouncer.dart';
import '../../core/utils/incident_contextual_ranker.dart';
import '../../data/models/incident_index.dart';
import '../../data/repositories/search_history_repository.dart';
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

  _HomeSearchMode _mode = _HomeSearchMode.incident;

  // Section search state
  List<SectionWithMappings> _results = [];
  int _totalResults = 0;
  bool _hasMoreResults = false;
  bool _isSearching = false;
  bool _loadingMore = false;

  // Incident search state
  List<IncidentKeywordEntry> _suggestions = [];
  GroupedIncidentSearchResult? _groupedResult;
  bool _isIncidentSearching = false;
  String? _incidentError;
  int _incidentSeq = 0;

  // Local search history state
  final SearchHistoryRepository _historyRepo = SearchHistoryRepository();
  List<String> _recentHistory = const [];
  bool _historyEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final enabled = await _historyRepo.isEnabled();
      final list = enabled ? await _historyRepo.getHistory() : const <String>[];
      if (mounted) {
        setState(() {
          _historyEnabled = enabled;
          _recentHistory = list;
        });
      }
    } catch (_) {}
  }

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
      _groupedResult = null;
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
        _groupedResult = null;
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
        final grouped = await repo.searchIncidentsGrouped(query);
        if (mounted && seq == _incidentSeq) {
          setState(() {
            _suggestions = suggs;
            _groupedResult = grouped;
            _isIncidentSearching = false;
          });
        }
      } catch (e) {
        if (mounted && seq == _incidentSeq) {
          setState(() {
            _isIncidentSearching = false;
            _incidentError = 'incidentSearchError';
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
      final grouped = await ref
          .read(incidentSearchRepositoryProvider)
          .searchIncidentsGrouped(term);
      if (mounted && seq == _incidentSeq) {
        setState(() {
          _groupedResult = grouped;
          _isIncidentSearching = false;
        });
      }
      try {
        await _historyRepo.addQuery(term);
        await _loadHistory();
      } catch (_) {}
    } catch (e) {
      if (mounted && seq == _incidentSeq) {
        setState(() {
          _isIncidentSearching = false;
          _incidentError = 'incidentSearchError';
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
        centerTitle: false,
        leadingWidth: 48,
        titleSpacing: 4,
        leading: IconButton(
          tooltip: AppStrings.get(lang, 'menuTooltip'),
          constraints: const BoxConstraints(
            minWidth: AppSpacing.minTouchTarget,
            minHeight: AppSpacing.minTouchTarget,
          ),
          onPressed: AppShellScaffold.openDrawer,
          icon: const Icon(Icons.menu_rounded),
        ),
        title: Text(
          lang == AppLanguage.hi ? 'घटना खोज' : 'Incident Search',
          style: theme.textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: const [
          LanguageSwitcherAction(),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              // Manual Incident Search Input
              ElevatedSearchField(
                controller: _searchController,
                hintText: lang == AppLanguage.hi
                    ? 'घटना का विवरण लिखें'
                    : 'Describe the incident',
                clearTooltip: AppStrings.get(lang, 'clearSearch'),
                onChanged: _onQueryChanged,
                onSubmitted: (v) {
                  if (v.trim().isNotEmpty) _executeIncidentSearch(v.trim());
                },
                onClear: () {
                  _searchController.clear();
                  _onQueryChanged('');
                },
              ),
              const SizedBox(height: AppSpacing.xs),
              SizedBox(
                width: double.infinity,
                child: PressScale(
                  child: FilledButton.icon(
                    onPressed: () {
                      FocusScope.of(context).unfocus();
                      final q = _searchController.text.trim();
                      if (q.isNotEmpty) _executeIncidentSearch(q);
                    },
                    icon: const Icon(Icons.search_rounded, size: 18),
                    label: Text(
                      lang == AppLanguage.hi
                          ? 'विधिक धाराएँ खोजें'
                          : 'Search Legal Provisions',
                    ),
                  ),
                ),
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
                // Quick Reference Tiles (2-col compact, 4-col >= 560dp)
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
                          ref.read(converterActFilterProvider.notifier).state = 'IPC_1860';
                          context.go('/');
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
        Text(
          AppStrings.get(lang, 'popularIncidents'),
          style: theme.textTheme.titleMedium?.copyWith(color: tokens.navy),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: _popularIncidentKeys.map((entry) {
            final label = AppStrings.get(lang, entry.$1);
            return ActionChip(
              backgroundColor: tokens.surface,
              side: BorderSide(color: tokens.border),
              label: Text(label),
              onPressed: () => _executeIncidentSearch(label),
            );
          }).toList(),
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
            border: Border.all(color: tokens.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: tokens.gold, width: 3.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 16,
                      color: tokens.goldText,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      lang == AppLanguage.hi ? 'खोज सुझाव' : 'Search Tips',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: tokens.navy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  AppStrings.get(lang, 'incidentSearchGuide'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: tokens.text,
                    height: lang == AppLanguage.hi ? 1.55 : 1.45,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: tokens.parchment,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Text(
                    lang == AppLanguage.hi
                        ? 'उदाहरण: किसी व्यक्ति को धोखाधड़ी वाला ऑनलाइन भुगतान अनुरोध प्राप्त हुआ।'
                        : 'Example: A person received a fraudulent online payment request.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: tokens.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_historyEnabled && _recentHistory.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.history_rounded, size: 17, color: tokens.forest),
                  const SizedBox(width: 6),
                  Text(
                    AppStrings.get(lang, 'recentSearches'),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: tokens.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () async {
                  await _historyRepo.clearHistory();
                  await _loadHistory();
                },
                child: Text(AppStrings.get(lang, 'clear')),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _recentHistory.map((h) {
              return InputChip(
                backgroundColor: tokens.surface,
                side: BorderSide(color: tokens.border),
                deleteIconColor: tokens.textMuted,
                label: Text(h),
                onPressed: () => _executeIncidentSearch(h),
                onDeleted: () async {
                  await _historyRepo.removeQuery(h);
                  await _loadHistory();
                },
              );
            }).toList(),
          ),
        ],
      ];
    }

    return [
      if (_suggestions.isNotEmpty) ...[
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _suggestions.map((s) {
            return ActionChip(
              backgroundColor: tokens.surface,
              side: BorderSide(color: tokens.border),
              avatar: Icon(Icons.search_rounded, size: 15, color: tokens.forest),
              label: Text(s.keyword),
              onPressed: () => _executeIncidentSearch(s.keyword),
            );
          }).toList(),
        ),
        const SizedBox(height: AppSpacing.sm),
      ],
      if (_isIncidentSearching)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
          child: Center(
            child: CircularProgressIndicator.adaptive(
              valueColor: AlwaysStoppedAnimation<Color>(tokens.forest),
            ),
          ),
        )
      else if (_incidentError != null)
        EmptyStateView(
          icon: Icons.error_outline_rounded,
          title: AppStrings.get(lang, 'noResultsTitle'),
          subtitle: AppStrings.get(lang, _incidentError!),
        )
      else if (_groupedResult == null || _groupedResult!.isEmpty)
        EmptyStateView(
          icon: Icons.search_off_rounded,
          title: AppStrings.get(lang, 'noRelevantProvisionsTitle'),
          subtitle: AppStrings.get(lang, 'noRelevantProvisionsSubtitle'),
        )
      else ...[
        if (_groupedResult!.fuzzyCorrections.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Text(
              '${AppStrings.get(lang, 'showingResultsFor')}${_groupedResult!.fuzzyCorrections.map((c) => '${c.original} → ${c.corrected}').join(', ')}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: tokens.navy,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ..._buildRankedGroup(context, lang, AppStrings.get(lang, 'mostRelevantProvisions'), _groupedResult!.mostRelevant, tokens.forest),
        ..._buildRankedGroup(context, lang, AppStrings.get(lang, 'relatedProvisions'), _groupedResult!.related, tokens.terracotta),
        ..._buildRankedGroup(context, lang, AppStrings.get(lang, 'proceduralProvisions'), _groupedResult!.procedural, tokens.goldText),
        ..._buildRankedGroup(context, lang, AppStrings.get(lang, 'evidenceRelatedProvisions'), _groupedResult!.evidence, tokens.navy),
        if (_groupedResult!.clarifications.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            AppStrings.get(lang, 'refineContextHint'),
            style: theme.textTheme.labelMedium?.copyWith(color: tokens.navy, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _groupedResult!.clarifications.map((c) {
              return ActionChip(
                label: Text(c),
                onPressed: () => _executeIncidentSearch('${_searchController.text.trim()} $c'),
              );
            }).toList(),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        NoticeBanner(
          tone: NoticeTone.green,
          icon: Icons.shield_outlined,
          message: AppStrings.get(lang, 'incidentLegalNotice'),
        ),
      ],
    ];
  }

  List<Widget> _buildRankedGroup(
    BuildContext context,
    AppLanguage lang,
    String title,
    List<RankedIncidentProvision> items,
    Color accent,
  ) {
    if (items.isEmpty) return const [];
    final tokens = context.tokens;
    final theme = Theme.of(context);
    return [
      Padding(
        padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs),
        child: Row(
          children: [
            Container(
              width: 3,
              height: 16,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '$title (${items.length})',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
      ...items.map((item) {
        final sec = item.section;
        final corr = item.primaryCorrespondence;
        final isNew = sec.actCode == 'BNS_2023' || sec.actCode == 'BNSS_2023' || sec.actCode == 'BSA_2023';
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
              onTap: () => context.push('/section/${sec.id}'),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.cardPadding),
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
                          color: isNew ? tokens.bns : tokens.ipc,
                          bg: isNew ? tokens.bnsBg : tokens.ipcBg,
                        ),
                        if (corr != null) MappingBadge(type: corr.mappingType, lang: lang),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      sec.localizedTitle(lang),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: tokens.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${AppStrings.get(lang, 'whyThisMatches')}${item.matchReasons.map((r) => _localizeMatchReason(r, lang)).join(' • ')}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    ];
  }

  List<Widget> _unusedOldHits(BuildContext context, AppLanguage lang) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    return [
      ...[
        ...<dynamic>[].map((hit) {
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
                                    color: tokens.parchment,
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

  static const Map<String, String> _hiConceptTerms = {
    'theft': 'चोरी',
    'steal': 'चोरी',
    'stolen': 'चोरी की संपत्ति',
    'snatching': 'झपटमारी',
    'robbery': 'लूट',
    'dacoity': 'डकैती',
    'murder': 'हत्या',
    'homicide': 'मानव वध',
    'death': 'मृत्यु',
    'hurt': 'उपहति / चोट',
    'grievous': 'गंभीर चोट',
    'assault': 'हमला / मारपीट',
    'force': 'बल प्रयोग',
    'attack': 'हमला',
    'weapon': 'हथियार',
    'arms': 'आयुध',
    'knife': 'चाकू',
    'acid': 'अम्ल / तेजाब',
    'chemical': 'रसायन',
    'cheating': 'छल / धोखाधड़ी',
    'fraud': 'धोखाधड़ी',
    'dishonest': 'बेईमानी',
    'forgery': 'कूटरचना',
    'forged': 'कूट रचित',
    'fake': 'जाली',
    'counterfeit': 'कूटकरण / नकली',
    'currency': 'मुद्रा',
    'misappropriation': 'दुर्विनियोग',
    'trust': 'न्यास',
    'breach': 'भंग',
    'intimidation': 'अभित्रास / धमकी',
    'threat': 'धमकी',
    'extortion': 'उद्दापन',
    'kidnapping': 'व्यपहरण / अपहरण',
    'abduction': 'अपहरण',
    'ransom': 'फिरौती',
    'confinement': 'सदोष परिरोध',
    'restraint': 'सदोष अवरोध',
    'wrongful': 'सदोष',
    'rape': 'बलात्कार',
    'sexual': 'लैंगिक',
    'molestation': 'छेड़छाड़',
    'modesty': 'लज्जा',
    'woman': 'महिला',
    'dowry': 'दहेज',
    'cruelty': 'क्रूरता',
    'bigamy': 'द्विविवाह',
    'marriage': 'विवाह',
    'trafficking': 'मानव तस्करी',
    'defamation': 'मानहानि',
    'reputation': 'प्रतिष्ठा',
    'trespass': 'अतिचार',
    'house': 'गृह',
    'property': 'संपत्ति',
    'mischief': 'रिष्टि / नुकसान',
    'damage': 'क्षति',
    'arson': 'आगजनी',
    'fire': 'आग',
    'rioting': 'बलवा',
    'affray': 'दंगा',
    'assembly': 'जमाव',
    'conspiracy': 'षड्यंत्र',
    'abetment': 'दुष्प्रेरण',
    'suicide': 'आत्महत्या',
    'evidence': 'साक्ष्य',
    'proof': 'सबूत',
    'witness': 'गवाह',
    'statement': 'बयान',
    'examination': 'परीक्षा',
    'medical': 'चिकित्सीय',
    'electronic': 'इलेक्ट्रॉनिक',
    'record': 'अभिलेख',
    'computer': 'कंप्यूटर',
    'document': 'दस्तावेज',
    'information': 'इत्तिला / सूचना',
    'cognizable': 'संज्ञेय',
    'report': 'रिपोर्ट',
    'chargesheet': 'आरोप पत्र',
    'investigation': 'अन्वेषण',
    'arrest': 'गिरफ्तारी',
    'custody': 'अभिरक्षा',
    'detention': 'निरोध',
    'bail': 'जमानत',
    'anticipatory': 'अग्रिम',
    'bond': 'मुचलका',
    'surety': 'प्रतिभू',
    'remand': 'रिमांड',
    'warrant': 'वारंट',
    'search': 'तलाशी',
    'seizure': 'जब्ती',
    'abscond': 'फरार',
    'proclamation': 'उद्घोषणा',
    'advocate': 'अधिवक्ता',
    'public': 'लोक',
    'servant': 'सेवक',
    'rumour': 'अफवाह',
    'minor': 'नाबालिग',
    'child': 'शिशु / बालक',
    'abandonment': 'परित्याग',
    'miscarriage': 'गर्भपात',
    'animal': 'पशु',
    'crop': 'फसल',
    'voyeurism': 'दृश्यरतिकता',
    'privacy': 'एकांतता',
  };

  String _localizeReasonTerms(String rawTerms) {
    return rawTerms
        .split(',')
        .map((part) {
          final t = part.trim();
          return _hiConceptTerms[t.toLowerCase()] ?? t;
        })
        .join(', ');
  }

  String _localizeMatchReason(String reason, AppLanguage lang) {
    if (lang != AppLanguage.hi) return reason;
    if (reason.startsWith('Direct concept match')) {
      return 'प्रत्यक्ष अवधारणा मिलान';
    }
    if (reason.startsWith('Matched title: ')) {
      final terms = _localizeReasonTerms(reason.substring('Matched title: '.length));
      return 'शीर्षक से मिलान: $terms';
    }
    if (reason.startsWith('Synonym / concept: ')) {
      final terms = _localizeReasonTerms(reason.substring('Synonym / concept: '.length));
      return 'समानार्थी / अवधारणा: $terms';
    }
    if (reason == 'Matched statutory text (FTS5)') {
      return 'वैधानिक पाठ से मिलान (FTS5)';
    }
    if (reason.startsWith('Fuzzy match: ')) {
      return 'संभावित वर्तनी मिलान: ${reason.substring('Fuzzy match: '.length)}';
    }
    if (reason == 'Related statutory provision') {
      return 'संबंधित वैधानिक प्रावधान';
    }
    final supportMatch = RegExp(r'^Supported by (\d+) legal concepts?$').firstMatch(reason);
    if (supportMatch != null) {
      return '${supportMatch.group(1)} विधिक अवधारणाओं द्वारा समर्थित';
    }
    if (reason.startsWith('Intent-aligned (')) {
      return reason
          .replaceFirst('Intent-aligned (procedure)', 'खोज संदर्भ के अनुरूप (प्रक्रिया)')
          .replaceFirst('Intent-aligned (evidence)', 'खोज संदर्भ के अनुरूप (साक्ष्य)')
          .replaceFirst('Intent-aligned (substantive)', 'खोज संदर्भ के अनुरूप (मूल विधि)')
          .replaceFirst('Intent-aligned (mixed)', 'खोज संदर्भ के अनुरूप (मिश्रित)');
    }
    return reason;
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
