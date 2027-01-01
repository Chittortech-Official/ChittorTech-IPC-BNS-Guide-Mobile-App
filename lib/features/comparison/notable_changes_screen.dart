import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/legal_domain.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_tokens.dart';
import '../../data/models/section_correspondence.dart';
import '../../data/providers/app_providers.dart';
import '../../shared/widgets/app_shell_scaffold.dart';
import '../../shared/widgets/motion_kit.dart';
import '../../shared/widgets/premium_ui_components.dart';
import '../../shared/widgets/status_badges.dart';

/// Dedicated "What Actually Changed?" screen matching Claude's handover:
/// Coloured 5px left bar per mapping type, 48dp scrollable filter chips, explicit status.
class NotableChangesScreen extends ConsumerStatefulWidget {
  const NotableChangesScreen({super.key});

  @override
  ConsumerState<NotableChangesScreen> createState() => _NotableChangesScreenState();
}

class _NotableChangesScreenState extends ConsumerState<NotableChangesScreen> {
  static const int _pageSize = 20;

  final ScrollController _scrollController = ScrollController();
  MappingType? _filterType;
  List<SectionCorrespondence> _items = [];
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadChanges(reset: true);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 250) {
      if (_hasMore && !_loading && !_loadingMore) {
        _loadChanges(reset: false);
      }
    }
  }

  Future<void> _loadChanges({required bool reset}) async {
    if (reset) {
      setState(() {
        _loading = true;
        _error = null;
        _hasMore = true;
      });
    } else {
      if (_loadingMore || !_hasMore) return;
      setState(() => _loadingMore = true);
    }

    try {
      final domain = ref.read(lawDomainProvider);
      final offset = reset ? 0 : _items.length;
      final batch = await ref
          .read(legalRepositoryProvider)
          .getCorrespondencesWithComparisonsPaged(
            domain: domain,
            mappingType: _filterType,
            limit: _pageSize,
            offset: offset,
          );
      if (!mounted) return;
      setState(() {
        if (reset) {
          _items = batch;
        } else {
          final existingIds = _items.map((e) => e.id).toSet();
          for (final item in batch) {
            if (existingIds.add(item.id)) {
              _items.add(item);
            }
          }
        }
        _hasMore = batch.length >= _pageSize;
        _loading = false;
        _loadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final domain = ref.watch(lawDomainProvider);
    final tokens = context.tokens;
    final theme = Theme.of(context);

    ref.listen<LegalDomain>(lawDomainProvider, (prev, next) {
      if (prev != next) {
        _loadChanges(reset: true);
      }
    });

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
          domain.changesTitle(lang),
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
              Container(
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
                    const SizedBox(height: AppSpacing.xs),
                    SingleRowFilterBar<MappingType?>(
                      options: [
                        FilterOption(value: null, label: AppStrings.get(lang, 'filterAll')),
                        FilterOption(
                          value: MappingType.oneToMany,
                          label: MappingType.oneToMany.label(lang),
                        ),
                        FilterOption(
                          value: MappingType.partial,
                          label: MappingType.partial.label(lang),
                        ),
                        FilterOption(
                          value: MappingType.newProvision,
                          label: MappingType.newProvision.label(lang),
                        ),
                      ],
                      selected: _filterType,
                      onSelected: (val) {
                        if (_filterType == val) return;
                        setState(() => _filterType = val);
                        _loadChanges(reset: true);
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator.adaptive(),
                      )
                    : _error != null && _items.isEmpty
                        ? EmptyStateView(
                            icon: Icons.error_outline_rounded,
                            title: AppStrings.get(lang, 'noResultsTitle'),
                            subtitle: _error!,
                          )
                        : _items.isEmpty
                            ? EmptyStateView(
                                key: ValueKey('chg_empty_${domain.name}'),
                                icon: Icons.balance_rounded,
                                title: domain == LegalDomain.offences
                                    ? AppStrings.get(lang, 'noResultsTitle')
                                    : AppStrings.get(lang, 'domainDatasetPendingTitle'),
                                subtitle: domain == LegalDomain.offences
                                    ? AppStrings.get(lang, 'noNotableChangesYet')
                                    : AppStrings.get(lang, 'domainDatasetPendingBody'),
                              )
                            : Builder(
                                builder: (context) {
                                  final filtered = _items;
                                  final extraRows = (_loadingMore || !_hasMore) ? 1 : 0;
                                  return ListView.separated(
                                    controller: _scrollController,
                                    key: ValueKey('chg_${domain.name}_${_filterType?.name ?? 'all'}'),
                                    padding: const EdgeInsets.all(AppSpacing.md),
                                    itemCount: filtered.length + extraRows,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(height: AppSpacing.xs),
                                    itemBuilder: (context, index) {
                                      if (index == filtered.length) {
                                        if (_loadingMore) {
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                                            child: Column(
                                              children: [
                                                const CircularProgressIndicator.adaptive(),
                                                const SizedBox(height: 8),
                                                Text(AppStrings.get(lang, 'loadingMoreRecords')),
                                              ],
                                            ),
                                          );
                                        }
                                        if (_hasMore) {
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                                            child: Center(
                                              child: Text(
                                                AppStrings.get(lang, 'scrollToLoadMore'),
                                                style: theme.textTheme.bodySmall?.copyWith(
                                                  color: tokens.textMuted,
                                                ),
                                              ),
                                            ),
                                          );
                                        }
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                                          child: Center(
                                            child: Text(
                                              AppStrings.get(lang, 'allRecordsLoaded'),
                                              style: theme.textTheme.bodySmall?.copyWith(
                                                color: tokens.textMuted,
                                              ),
                                            ),
                                          ),
                                        );
                                      }
                        final corr = filtered[index];
                        final bnsSec = corr.bnsSection;
                        final ipcSec = corr.ipcSection;
                        final bnsLabel = bnsSec?.localizedCode(lang) ??
                            AppStrings.get(lang, 'omittedLabel');
                        final ipcLabel = ipcSec?.localizedCode(lang) ??
                            AppStrings.get(lang, 'newInBns');

                        final barColor = switch (corr.mappingType) {
                          MappingType.newProvision => tokens.forest,
                          MappingType.oneToOne => tokens.ipc,
                          MappingType.noDirectEquivalent => tokens.danger,
                          _ => tokens.terracotta,
                        };

                        final card = Container(
                          decoration: BoxDecoration(
                            color: tokens.surface,
                            borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                            border: Border.all(color: tokens.border),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                            onTap: () => context.push('/comparison/${corr.id}', extra: corr),
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border(left: BorderSide(color: barColor, width: 5)),
                              ),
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
                                        label: bnsLabel,
                                        color: tokens.bns,
                                        bg: tokens.bnsBg,
                                      ),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        size: 18,
                                        color: tokens.goldText,
                                      ),
                                      IdTag(
                                        label: ipcLabel,
                                        color: tokens.ipc,
                                        bg: tokens.ipcBg,
                                      ),
                                      MappingBadge(type: corr.mappingType, lang: lang),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    bnsSec?.localizedTitle(lang) ??
                                        ipcSec?.localizedTitle(lang) ??
                                        corr.localizedExplanation(lang),
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      color: tokens.text,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );

                        return index < 8
                            ? StaggeredEntrance(index: index, child: card)
                            : card;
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
