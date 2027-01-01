import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/legal_domain.dart';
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
  static const int _pageSize = 20;

  final TextEditingController _controller = TextEditingController();
  final TextEditingController _leftController = TextEditingController();
  final TextEditingController _rightController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final Debouncer _debouncer = Debouncer(milliseconds: 160);
  bool _isUpdatingFields = false;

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
    _leftController.dispose();
    _rightController.dispose();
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

  Future<void> _loadChapters(String actFilter) async {
    final chaps = await ref.read(legalRepositoryProvider).getChaptersForAct(actFilter);
    if (mounted) {
      setState(() => _chapters = chaps);
    }
  }

  Future<void> _loadSections(
    String query, {
    required String actFilter,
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

  Future<void> _openFilterSheet(AppLanguage lang, String actFilter) async {
    String? tempChapter = _selectedChapter;
    MappingType? tempMapping = _selectedMappingType;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              top: true,
              bottom: true,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.md + MediaQuery.viewInsetsOf(ctx).bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_rounded),
                          tooltip: MaterialLocalizations.of(ctx).backButtonTooltip,
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            AppStrings.get(lang, 'filtersBtn'),
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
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
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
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
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final domain = ref.watch(lawDomainProvider);
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final actFilter = ref.watch(converterActFilterProvider);
    final datasetInfo = ref.watch(datasetInfoProvider).valueOrNull;

    ref.listen<LegalDomain>(lawDomainProvider, (prev, next) {
      if (prev != next) {
        _isUpdatingFields = true;
        _leftController.clear();
        _rightController.clear();
        _controller.clear();
        _isUpdatingFields = false;
        _selectedChapter = null;
        ref.read(converterActFilterProvider.notifier).state = next.oldActCode;
        _loadChapters(next.oldActCode);
        _loadSections('', actFilter: next.oldActCode, reset: true);
      }
    });

    ref.listen<String>(converterActFilterProvider, (prev, next) {
      if (prev != next) {
        _selectedChapter = null;
        _loadChapters(next);
        _loadSections(_controller.text, actFilter: next, reset: true);
      }
    });

    // Ensure no hidden filters restrict search results when Filters UI is hidden.
    _selectedChapter = null;
    _selectedMappingType = null;
    final visibleItems = _items;

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 48,
        titleSpacing: 4,
        centerTitle: false,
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
          domain.converterTitle(lang),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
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
                      AppSpacing.sm,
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
                        const LegalDomainSelector(),
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: _DualConverterBox(
                                actTitle: domain.oldShort,
                                titleColor: tokens.ipc,
                                hintText: AppStrings.get(lang, 'sectionNoHint'),
                                controller: _leftController,
                                onChanged: (val) {
                                  if (_isUpdatingFields) return;
                                  _isUpdatingFields = true;
                                  _rightController.clear();
                                  _controller.text = val;
                                  _isUpdatingFields = false;
                                  if (ref.read(converterActFilterProvider) != domain.oldActCode) {
                                    ref.read(converterActFilterProvider.notifier).state =
                                        domain.oldActCode;
                                  }
                                  _debouncer.run(
                                    () => _loadSections(
                                      val,
                                      actFilter: domain.oldActCode,
                                      reset: true,
                                    ),
                                  );
                                },
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 8, right: 8, top: 18),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: tokens.parchment,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: tokens.borderStrong),
                                ),
                                child: Icon(
                                  Icons.swap_horiz_rounded,
                                  color: tokens.forest,
                                  size: 18,
                                ),
                              ),
                            ),
                            Expanded(
                              child: _DualConverterBox(
                                actTitle: domain.newShort,
                                titleColor: tokens.bns,
                                hintText: AppStrings.get(lang, 'sectionNoHint'),
                                controller: _rightController,
                                onChanged: (val) {
                                  if (_isUpdatingFields) return;
                                  _isUpdatingFields = true;
                                  _leftController.clear();
                                  _controller.text = val;
                                  _isUpdatingFields = false;
                                  if (ref.read(converterActFilterProvider) != domain.newActCode) {
                                    ref.read(converterActFilterProvider.notifier).state =
                                        domain.newActCode;
                                  }
                                  _debouncer.run(
                                    () => _loadSections(
                                      val,
                                      actFilter: domain.newActCode,
                                      reset: true,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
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
                              key: ValueKey('conv_empty_${domain.name}'),
                              icon: domain == LegalDomain.offences
                                  ? Icons.search_off_rounded
                                  : Icons.gavel_rounded,
                              title: domain == LegalDomain.offences
                                  ? AppStrings.get(lang, 'noResultsTitle')
                                  : AppStrings.get(lang, 'domainDatasetPendingTitle'),
                              subtitle: domain == LegalDomain.offences
                                  ? AppStrings.get(lang, 'noResultsBody')
                                  : AppStrings.get(lang, 'domainDatasetPendingBody'),
                            )
                          : ListView.separated(
                              key: ValueKey('conv_${actFilter}_${_selectedChapter ?? 'all'}_${_selectedMappingType?.name ?? 'all'}_${_controller.text.trim()}'),
                              controller: _scrollController,
                              padding: const EdgeInsets.all(AppSpacing.md),
                              itemCount: visibleItems.length +
                                  (_hasMore ? 1 : 0) +
                                  (lang == AppLanguage.hi ? 1 : 0),
                              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
                              itemBuilder: (context, index) {
                                final loadMoreIndex = visibleItems.length;
                                final noticeIndex = visibleItems.length + (_hasMore ? 1 : 0);
                                if (lang == AppLanguage.hi && index == noticeIndex) {
                                  return Padding(
                                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                                    child: NoticeBanner(
                                      tone: NoticeTone.gold,
                                      message: AppStrings.get(lang, 'hindiTextUnavailableNotice'),
                                    ),
                                  );
                                }
                                if (_hasMore && index == loadMoreIndex) {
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
                                  followDirection: true,
                                  reversePair: LegalDomain.isNewActCode(actFilter),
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

class _DualConverterBox extends StatelessWidget {
  const _DualConverterBox({
    required this.actTitle,
    required this.titleColor,
    required this.hintText,
    required this.controller,
    required this.onChanged,
  });

  final String actTitle;
  final Color titleColor;
  final String hintText;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          actTitle,
          style: theme.textTheme.labelLarge?.copyWith(
            color: titleColor,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          onChanged: onChanged,
          textInputAction: TextInputAction.search,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontSize: 14,
            color: tokens.text,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: theme.textTheme.bodyMedium?.copyWith(
              color: tokens.textMuted,
              fontSize: 13,
            ),
            filled: true,
            fillColor: tokens.surface,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
              borderSide: BorderSide(color: tokens.border, width: 1.25),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
              borderSide: BorderSide(color: tokens.border, width: 1.25),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
              borderSide: BorderSide(color: tokens.forest, width: 1.8),
            ),
          ),
        ),
      ],
    );
  }
}
