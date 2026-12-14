import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/legal_section.dart';
import '../../data/models/section_correspondence.dart';
import '../../data/providers/app_providers.dart';
import '../../shared/widgets/status_badges.dart';

class SectionDetailScreen extends ConsumerStatefulWidget {
  const SectionDetailScreen({super.key, required this.sectionId});

  final String sectionId;

  @override
  ConsumerState<SectionDetailScreen> createState() => _SectionDetailScreenState();
}

class _SectionDetailScreenState extends ConsumerState<SectionDetailScreen> {
  LegalSection? _section;
  List<SectionCorrespondence> _correspondences = [];
  bool _isBookmarked = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final legalRepo = ref.read(legalRepositoryProvider);
    final bookmarkRepo = ref.read(bookmarkRepositoryProvider);

    final sec = await legalRepo.getSectionById(widget.sectionId);
    final corrs = sec != null
        ? await legalRepo.getCorrespondencesForSection(sec.id)
        : <SectionCorrespondence>[];
    final bm = await bookmarkRepo.getBookmark(widget.sectionId);
    if (sec != null) {
      await bookmarkRepo.recordRecentSection(sec.id);
      ref.invalidate(recentSectionsProvider);
    }

    if (mounted) {
      setState(() {
        _section = sec;
        _correspondences = corrs;
        _isBookmarked = bm != null;
        _loading = false;
      });
    }
  }

  Future<void> _toggleBookmark() async {
    final bookmarkRepo = ref.read(bookmarkRepositoryProvider);
    await bookmarkRepo.toggleBookmark(widget.sectionId);
    ref.invalidate(bookmarksProvider);
    if (mounted) {
      setState(() => _isBookmarked = !_isBookmarked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_section?.displayCode ?? ''),
        actions: [
          if (_section != null)
            Semantics(
              button: true,
              label: AppStrings.get(lang, _isBookmarked ? 'bookmarked' : 'bookmark'),
              child: IconButton(
                tooltip: AppStrings.get(lang, _isBookmarked ? 'bookmarked' : 'bookmark'),
                onPressed: _toggleBookmark,
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    _isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                    key: ValueKey(_isBookmarked),
                    color: _isBookmarked ? theme.colorScheme.primary : null,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator.adaptive())
          : _section == null
              ? EmptyStateView(
                  icon: Icons.error_outline_rounded,
                  title: AppStrings.get(lang, 'noResultsTitle'),
                  subtitle: AppStrings.get(lang, 'noResultsBody'),
                )
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
                    child: ListView(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      children: [
                        // 1. Title & Legislation Metadata
                        Text(
                          _section!.localizedTitle(lang),
                          style: theme.textTheme.headlineMedium,
                        ),
                        if (_section!.localizedChapterTitle(lang) != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            '${_section!.shortActLabel} • Chapter ${_section!.chapterNumber ?? ''} · ${_section!.localizedChapterTitle(lang)}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            VerificationBadge(
                              status: _section!.verificationStatus,
                              lang: lang,
                            ),
                            if (_section!.effectiveDate != null)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                                ),
                                child: Text(
                                  '${AppStrings.get(lang, 'effectiveDate')}: ${_section!.effectiveDate}',
                                  style: theme.textTheme.labelSmall,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // 2. Corresponding IPC / BNS Provision(s) & Prominent Compare Action
                        Row(
                          children: [
                            Icon(Icons.swap_horiz_rounded, size: 20, color: theme.colorScheme.primary),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              'IPC / BNS Mapping',
                              style: theme.textTheme.titleLarge,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        if (_correspondences.isEmpty)
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Text(
                                AppStrings.get(lang, 'comparisonPendingMessage'),
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                          )
                        else
                          ..._correspondences.map((corr) {
                            final isSource = corr.sourceSectionId == _section!.id;
                            final counterpart = isSource ? corr.targetSection : corr.sourceSection;

                            return Padding(
                              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                              child: Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(AppSpacing.md),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Wrap(
                                        spacing: AppSpacing.xs,
                                        runSpacing: AppSpacing.xs,
                                        children: [
                                          MappingBadge(type: corr.mappingType, lang: lang),
                                          VerificationBadge(status: corr.reviewStatus, lang: lang),
                                        ],
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      if (counterpart != null)
                                        InkWell(
                                          onTap: () => context.push('/section/${counterpart.id}'),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  '${counterpart.displayCode} — ${counterpart.localizedTitle(lang)}',
                                                  style: theme.textTheme.titleMedium?.copyWith(
                                                    color: theme.colorScheme.primary,
                                                  ),
                                                ),
                                              ),
                                              const Icon(Icons.open_in_new_rounded, size: 18),
                                            ],
                                          ),
                                        ),
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        corr.localizedExplanation(lang),
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      SizedBox(
                                        width: double.infinity,
                                        child: FilledButton.tonalIcon(
                                          onPressed: () => context.push(
                                            '/comparison/${corr.id}',
                                            extra: corr,
                                          ),
                                          icon: const Icon(Icons.compare_arrows_rounded, size: 18),
                                          label: Text(AppStrings.get(lang, 'featureChangedTitle')),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),

                        const SizedBox(height: AppSpacing.md),

                        // 3. Field Summary
                        if (_section!.localizedExplanation(lang) != null) ...[
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppStrings.get(lang, 'shortExplanation'),
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    _section!.localizedExplanation(lang)!,
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],

                        // 4. Statutory Text & Official Source
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.get(lang, 'legalText'),
                                  style: theme.textTheme.labelLarge,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                SelectableText(
                                  _section!.localizedText(lang),
                                  style: theme.textTheme.bodyLarge,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                const Divider(),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  '${AppStrings.get(lang, 'officialSource')}: ${_section!.sourceUrl}',
                                  style: theme.textTheme.bodySmall,
                                ),
                                if (_section!.lastVerifiedAt != null)
                                  Text(
                                    '${AppStrings.get(lang, 'lastVerified')}: ${_section!.lastVerifiedAt}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                              ],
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
