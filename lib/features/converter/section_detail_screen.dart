import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_formatter.dart';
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
  List<LegalSubsection> _subsections = [];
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
    final subs = sec != null
        ? await legalRepo.getSubsectionsForSection(sec.id)
        : <LegalSubsection>[];
    final bm = await bookmarkRepo.getBookmark(widget.sectionId);
    if (sec != null) {
      await bookmarkRepo.recordRecentSection(sec.id);
      ref.invalidate(recentSectionsProvider);
    }

    if (mounted) {
      setState(() {
        _section = sec;
        _correspondences = corrs;
        _subsections = subs;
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
                            if (_section!.isRepealed)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.errorContainer,
                                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                                ),
                                child: Text(
                                  'Repealed (${_section!.effectiveTo ?? 'Historical'})',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onErrorContainer,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            if (_section!.englishVerificationStatus == 'source_unavailable')
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                                ),
                                child: Text(
                                  'Source Text Unavailable',
                                  style: theme.textTheme.labelSmall,
                                ),
                              ),
                            if (_section!.effectiveDate != null)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                                ),
                                child: Text(
                                  '${AppStrings.get(lang, 'effectiveDate')}: ${DateFormatter.formatDisplayDate(_section!.effectiveDate)}',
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

                        // 4. Statutory Text & Official Source (distinct legal-text styling)
                        Container(
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                            border: Border.all(color: theme.colorScheme.outline, width: 0.9),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border(
                                left: BorderSide(
                                  color: theme.brightness == Brightness.dark
                                      ? AppColors.primaryDark
                                      : AppColors.primaryLight,
                                  width: 4,
                                ),
                              ),
                            ),
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.menu_book_rounded,
                                      size: 16,
                                      color: theme.colorScheme.primary,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      AppStrings.get(lang, 'legalText'),
                                      style: theme.textTheme.labelLarge?.copyWith(
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                SelectableText(
                                  _section!.localizedText(lang),
                                  style: theme.textTheme.bodyLarge,
                                ),
                                if (_subsections.isNotEmpty) ...[
                                  const SizedBox(height: AppSpacing.md),
                                  Text(
                                    'Subsections (${_subsections.length})',
                                    style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  ..._subsections.map((sub) => Padding(
                                        padding: const EdgeInsets.only(bottom: 6),
                                        child: Text(
                                          '${sub.subsectionLabel} ${sub.subsectionTextEn}',
                                          style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
                                        ),
                                      )),
                                ],
                                if (_section!.punishmentSummary != null ||
                                    _section!.cognizable != null ||
                                    _section!.amendmentAct != null ||
                                    _section!.verificationNotes != null) ...[
                                  const SizedBox(height: AppSpacing.sm),
                                  if (_section!.punishmentSummary != null)
                                    Text('Punishment (BNSS Sch. I): ${_section!.punishmentSummary}', style: theme.textTheme.bodySmall),
                                  if (_section!.cognizable != null || _section!.bailable != null)
                                    Text(
                                      'Classification: ${_section!.cognizable ?? '-'} · ${_section!.bailable ?? '-'} · ${_section!.triableBy ?? '-'}',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  if (_section!.amendmentAct != null)
                                    Text('Amendment/History: ${_section!.amendmentAct}', style: theme.textTheme.bodySmall),
                                  if (_section!.verificationNotes != null)
                                    Text('Note: ${_section!.verificationNotes}', style: theme.textTheme.bodySmall),
                                ],
                                const SizedBox(height: AppSpacing.sm),
                                const Divider(),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  '${AppStrings.get(lang, 'officialSource')}: ${_section!.sourceUrl}',
                                  style: theme.textTheme.bodySmall,
                                ),
                                if (_section!.lastVerifiedAt != null)
                                  Text(
                                    '${AppStrings.get(lang, 'lastVerified')}: ${DateFormatter.formatDisplayDate(_section!.lastVerifiedAt)}',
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
