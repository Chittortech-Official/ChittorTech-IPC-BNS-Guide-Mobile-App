import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/debouncer.dart';
import '../../data/providers/app_providers.dart';
import '../../data/repositories/legal_repository.dart';
import '../../shared/widgets/premium_ui_components.dart';
import '../../shared/widgets/section_mapping_card.dart';
import '../../shared/widgets/status_badges.dart';

/// Bidirectional IPC / BNS Browser & Converter with pagination and chapter filtering.
class ConverterScreen extends ConsumerStatefulWidget {
  const ConverterScreen({super.key});

  @override
  ConsumerState<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends ConsumerState<ConverterScreen> {
  static const int _pageSize = 50;

  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final Debouncer _debouncer = Debouncer(milliseconds: 140);

  String? _selectedChapter;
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
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 250) {
      if (_hasMore && !_loading && !_loadingMore) {
        _loadSections(_controller.text, actFilter: ref.read(converterActFilterProvider), reset: false);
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

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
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
        ? 'IPC 1860 (${datasetInfo.ipcCount})'
        : 'IPC 1860';
    final bnsLabel = datasetInfo != null && datasetInfo.bnsNumberedCount > 0
        ? 'BNS 2023 (${datasetInfo.bnsNumberedCount})'
        : 'BNS 2023';

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get(lang, 'featureConverterTitle')),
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
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: SingleRowFilterBar<String?>(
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
              ),
              if (_chapters.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xs),
                  child: DropdownButtonFormField<String?>(
                    initialValue: _selectedChapter,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Filter by Chapter',
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: [
                      const DropdownMenuItem<String?>(value: null, child: Text('All Chapters')),
                      ..._chapters.map(
                        (c) => DropdownMenuItem<String?>(
                          value: c.chapterNumber,
                          child: Text(
                            'Ch. ${c.chapterNumber} — ${c.chapterTitleEn}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedChapter = val);
                      _loadSections(_controller.text, actFilter: actFilter, reset: true);
                    },
                  ),
                ),
              if (!_loading && _items.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xs),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Showing ${_items.length} of $_totalCount ${AppStrings.get(lang, 'provisionsLabel')}',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                ),
              const Divider(height: 1),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator.adaptive())
                    : _items.isEmpty
                        ? EmptyStateView(
                            icon: Icons.search_off_rounded,
                            title: AppStrings.get(lang, 'noResultsTitle'),
                            subtitle: AppStrings.get(lang, 'noResultsBody'),
                          )
                        : ListView.separated(
                            controller: _scrollController,
                            padding: const EdgeInsets.all(AppSpacing.md),
                            itemCount: _items.length + (_hasMore ? 1 : 0),
                            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
                            itemBuilder: (context, index) {
                              if (index == _items.length) {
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
                                            child: Text('Load more (${_totalCount - _items.length} remaining)'),
                                          ),
                                  ),
                                );
                              }
                              final item = _items[index];
                              return SectionMappingCard(
                                item: item,
                                lang: lang,
                                onTap: () => context.push('/section/${item.section.id}'),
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
