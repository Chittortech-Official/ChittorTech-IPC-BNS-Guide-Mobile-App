import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/debouncer.dart';
import '../../data/models/section_correspondence.dart';
import '../../data/providers/app_providers.dart';
import '../../data/repositories/legal_repository.dart';
import '../../shared/widgets/app_shell_scaffold.dart';
import '../../shared/widgets/motion_kit.dart';
import '../../shared/widgets/premium_ui_components.dart';
import '../../shared/widgets/section_mapping_card.dart';
import '../../shared/widgets/status_badges.dart';

/// Bidirectional IPC <-> BNS Converter & Section Explorer matching Claude's handover:
/// Segmented direction selector, Filter bottom sheet, and expandable ResultCards.
class ConverterScreen extends ConsumerStatefulWidget {
  const ConverterScreen({super.key});

  @override
  ConsumerState<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends ConsumerState<ConverterScreen> {
  static const int _pageSize = 50;

  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final Debouncer _debouncer = Debouncer(milliseconds: 160);

  String? _selectedChapter;
  MappingType? _selectedMappingType;
  List<ChapterSummary> _chapters = [];
  List<SectionWithMappings> _items = [];
  int _totalCount = 0;
  bool _hasMore = false;
  bool _loading = true;
  bool _loadingMore = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    final initialAct = ref.read(converterActFilterProvider);
    _loadChapters(initialAct);
    _loadSections('', actFilter: initialAct, reset: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 250) {
      if (_hasMore && !_loading && !_loadingMore) {
        _loadSections(
          _controller.text,
          actFilter: ref.read(converterActFilterProvider),
          reset: false,
        );
      }
    }
  }

  Future<void> _loadChapters(String? actFilter) async {
    if (actFilter == null) {
      if (mounted) setState(() => _chapters = []);
      return;
    }
    final chaps = await ref.read(legalRepositoryProvider).getChaptersForAct(actFilter);
    if (mounted) {
      setState(() => _chapters = chaps);
    }
  }

  Future<void> _loadSections(
    String query, {
    String? actFilter,
    bool reset = true,
  }) async {
    if (reset) {
      setState(() => _loading = true);
    } else {
      setState(() => _loadingMore = true);
    }

    final repo = ref.read(legalRepositoryProvider);
    final offset = reset ? 0 : _items.length;
    final page = await repo.searchSectionsWithMappingsPaged(
      query,
      actFilter: actFilter,
      chapterNumber: _selectedChapter,
      limit: _pageSize,
      offset: offset,
    );

    if (!mounted) return;
    setState(() {
      _items = reset ? page.items : [..._items, ...page.items];
      _totalCount = page.totalCount;
      _hasMore = page.hasMore;
      _loading = false;
      _loadingMore = false;
    });
  }

  Future<void> _openFilterSheet(AppLanguage lang, String? actFilter) async {
    String? tempChapter = _selectedChapter;
    MappingType? tempMapping = _selectedMappingType;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md + MediaQuery.viewInsetsOf(ctx).bottom,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.get(lang, 'filtersBtn'),
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (_chapters.isNotEmpty) ...[
                        Text(
                          AppStrings.get(lang, 'chapterLabel'),
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            ChoiceChip(
                              label: Text(AppStrings.get(lang, 'allChapters')),
                              selected: tempChapter == null,
                              onSelected: (_) => setSheetState(() => tempChapter = null),
                            ),
                            ..._chapters.map((c) => ChoiceChip(
                                  label: Text(
                                    '${AppStrings.get(lang, 'chapterShort')} ${c.chapterNumber}',
                                  ),
                                  selected: tempChapter == c.chapterNumber,
                                  onSelected: (_) =>
                                      setSheetState(() => tempChapter = c.chapterNumber),
                                )),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      Text(
                        AppStrings.get(lang, 'mappingLabel'),
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          ChoiceChip(
                            label: Text(AppStrings.get(lang, 'filterAll')),
                            selected: tempMapping == null,
                            onSelected: (_) => setSheetState(() => tempMapping = null),
                          ),
                          ...[
                            MappingType.oneToOne,
                            MappingType.oneToMany,
                            MappingType.manyToOne,
                            MappingType.partial,
                            MappingType.newProvision,
                          ].map((mt) => ChoiceChip(
                                label: Text(mt.label(lang)),
                                selected: tempMapping == mt,
                                onSelected: (_) => setSheetState(() => tempMapping = mt),
                              )),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        children: [
                          OutlinedButton(
                            onPressed: () {
                              setSheetState(() {
                                tempChapter = null;
                                tempMapping = null;
                              });
                            },
                            child: Text(AppStrings.get(lang, 'resetFilters')),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: FilledButton(
                              onPressed: () {
                                Navigator.of(ctx).pop();
                                setState(() {
                                  _selectedChapter = tempChapter;
                                  _selectedMappingType = tempMapping;
                                });
                                _loadSections(
                                  _controller.text,
                                  actFilter: actFilter,
                                  reset: true,
                                );
                              },
                              child: Text(AppStrings.get(lang, 'applyFilters')),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final actFilter = ref.watch(converterActFilterProvider);
    final datasetInfo = ref.watch(datasetInfoProvider).valueOrNull;

    ref.listen<String?>(converterActFilterProvider, (prev, next) {
      if (prev != next) {
        _selectedChapter = null;
        _loadChapters(next);
        _loadSections(_controller.text, actFilter: next, reset: true);
      }
    });

    final ipcLabel = datasetInfo != null && datasetInfo.ipcCount > 0
        ? 'IPC → BNS (${datasetInfo.ipcCount})'
        : 'IPC → BNS';
    final bnsLabel = datasetInfo != null && datasetInfo.bnsNumberedCount > 0
        ? 'BNS → IPC (${datasetInfo.bnsNumberedCount})'
        : 'BNS → IPC';

    final visibleItems = _selectedMappingType == null
        ? _items
        : _items
            .where((e) => e.primaryCorrespondence?.mappingType == _selectedMappingType)
            .toList();
    final hasActiveFilters = _selectedChapter != null || _selectedMappingType != null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Menu',
          constraints: const BoxConstraints(
            minWidth: AppSpacing.minTouchTarget,
            minHeight: AppSpacing.minTouchTarget,
          ),
          onPressed: AppShellScaffold.openDrawer,
          icon: const Icon(Icons.menu_rounded),
        ),
        title: Text(AppStrings.get(lang, 'featureConverterTitle')),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
          child: Column(
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.50,
                ),
                child: SingleChildScrollView(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.sm,
                      AppSpacing.md,
                      AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.surface,
                      border: Border(
                        bottom: BorderSide(color: tokens.border, width: 1.0),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ElevatedSearchField(
                          controller: _controller,
                          hintText: AppStrings.get(lang, 'searchPlaceholder'),
                          clearTooltip: AppStrings.get(lang, 'clearSearch'),
                          onChanged: (val) => _debouncer.run(
                            () => _loadSections(val, actFilter: actFilter, reset: true),
                          ),
                          onClear: () {
                            _controller.clear();
                            _loadSections('', actFilter: actFilter, reset: true);
                          },
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        SegmentedControlBar<String?>(
                          options: [
                            FilterOption(value: null, label: AppStrings.get(lang, 'filterAll')),
                            FilterOption(value: 'IPC_1860', label: ipcLabel),
                            FilterOption(value: 'BNS_2023', label: bnsLabel),
                          ],
                          selected: actFilter,
                          onSelected: (val) {
                            ref.read(converterActFilterProvider.notifier).state = val;
                          },
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          children: [
                            OutlinedButton.icon(
                              onPressed: () => _openFilterSheet(lang, actFilter),
                              icon: const Icon(Icons.tune_rounded, size: 18),
                              label: Text(
                                '${AppStrings.get(lang, 'filtersBtn')}${hasActiveFilters ? ' ●' : ''}',
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            if (!_loading && visibleItems.isNotEmpty)
                              Expanded(
                                child: Text(
                                  AppStrings.showingOf(lang, visibleItems.length, _totalCount),
                                  textAlign: TextAlign.end,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (lang == AppLanguage.hi) ...[
                          const SizedBox(height: AppSpacing.xs),
                          NoticeBanner(
                            tone: NoticeTone.gold,
                            message: AppStrings.get(lang, 'hindiTextUnavailableNotice'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: MotionKit.dur(context, const Duration(milliseconds: 240)),
                  child: _loading
                      ? const Center(
                          key: ValueKey('conv_loading'),
                          child: CircularProgressIndicator.adaptive(),
                        )
                      : visibleItems.isEmpty
                          ? EmptyStateView(
                              key: const ValueKey('conv_empty'),
                              icon: Icons.search_off_rounded,
                              title: AppStrings.get(lang, 'noResultsTitle'),
                              subtitle: AppStrings.get(lang, 'noResultsBody'),
                            )
                          : ListView.separated(
                              key: ValueKey('conv_${actFilter ?? 'all'}_${_selectedChapter ?? 'all'}_${_selectedMappingType?.name ?? 'all'}_${_controller.text.trim()}'),
                              controller: _scrollController,
                              padding: const EdgeInsets.all(AppSpacing.md),
                              itemCount: visibleItems.length + (_hasMore ? 1 : 0),
                              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
                              itemBuilder: (context, index) {
                                if (index == visibleItems.length) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                                    child: Center(
                                      child: _loadingMore
                                          ? const CircularProgressIndicator.adaptive()
                                          : OutlinedButton(
                                              onPressed: () => _loadSections(
                                                _controller.text,
                                                actFilter: actFilter,
                                                reset: false,
                                              ),
                                              child: Text(
                                                AppStrings.loadMoreRemaining(
                                                  lang,
                                                  _totalCount - _items.length,
                                                ),
                                              ),
                                            ),
                                    ),
                                  );
                                }
                                final item = visibleItems[index];
                                final primaryCorr = item.primaryCorrespondence;
                                final card = SectionMappingCard(
                                  item: item,
                                  lang: lang,
                                  reversePair: actFilter == 'BNS_2023',
                                  onTap: () => context.push('/section/${item.section.id}'),
                                  onCompare: primaryCorr != null
                                      ? () => context.push('/comparison/${primaryCorr.id}', extra: primaryCorr)
                                      : null,
                                );
                                return index < 8
                                    ? StaggeredEntrance(index: index, child: card)
                                    : card;
                              },
                            ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
