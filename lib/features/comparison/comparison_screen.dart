import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/section_correspondence.dart';
import '../../data/providers/app_providers.dart';
import '../../shared/widgets/status_badges.dart';

/// Feature 2: "What Actually Changed?" detailed comparison screen.
/// Supports deep-linking via [correspondenceId] even when [correspondence] is null.
/// Explicitly displays "Comparison pending verification." if unverified.
class ComparisonScreen extends ConsumerStatefulWidget {
  const ComparisonScreen({
    super.key,
    this.correspondence,
    this.correspondenceId,
  });

  final SectionCorrespondence? correspondence;
  final String? correspondenceId;

  @override
  ConsumerState<ComparisonScreen> createState() => _ComparisonScreenState();
}

class _ComparisonScreenState extends ConsumerState<ComparisonScreen> {
  bool _sideBySide = false;
  SectionCorrespondence? _resolved;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _resolved = widget.correspondence;
    if (_resolved == null && widget.correspondenceId != null) {
      _loadById(widget.correspondenceId!);
    }
  }

  Future<void> _loadById(String id) async {
    setState(() => _loading = true);
    final loaded = await ref.read(legalRepositoryProvider).getCorrespondenceById(id);
    if (mounted) {
      setState(() {
        _resolved = loaded;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final theme = Theme.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 640;

    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text(AppStrings.get(lang, 'featureChangedTitle'))),
        body: const Center(child: CircularProgressIndicator.adaptive()),
      );
    }

    final corr = _resolved;
    if (corr == null) {
      return Scaffold(
        appBar: AppBar(title: Text(AppStrings.get(lang, 'featureChangedTitle'))),
        body: EmptyStateView(
          icon: Icons.compare_arrows_rounded,
          title: AppStrings.get(lang, 'noResultsTitle'),
          subtitle: AppStrings.get(lang, 'comparisonPendingMessage'),
        ),
      );
    }

    final comp = corr.comparison;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get(lang, 'featureChangedTitle')),
        actions: [
          if (!isWide)
            Semantics(
              button: true,
              label: AppStrings.get(lang, _sideBySide ? 'stackedView' : 'sideBySideView'),
              child: IconButton(
                tooltip: AppStrings.get(lang, _sideBySide ? 'stackedView' : 'sideBySideView'),
                onPressed: () => setState(() => _sideBySide = !_sideBySide),
                icon: Icon(
                  _sideBySide ? Icons.view_agenda_outlined : Icons.view_column_outlined,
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
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  MappingBadge(type: corr.mappingType, lang: lang),
                  VerificationBadge(
                    status: comp?.verificationStatus ?? corr.reviewStatus,
                    lang: lang,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              if (isWide || _sideBySide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _ProvisionCard(
                        header: AppStrings.get(lang, 'originalProvision'),
                        code: corr.sourceSection?.displayCode ?? '—',
                        title: corr.sourceSection?.localizedTitle(lang) ??
                            'No direct IPC equivalent',
                        summary: comp?.previousSummary(lang) ??
                            corr.sourceSection?.localizedExplanation(lang) ??
                            '',
                        isNew: false,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _ProvisionCard(
                        header: AppStrings.get(lang, 'newProvision'),
                        code: corr.targetSection?.displayCode ?? '—',
                        title: corr.targetSection?.localizedTitle(lang) ??
                            'Omitted / No direct BNS equivalent',
                        summary: comp?.newSummary(lang) ??
                            corr.targetSection?.localizedExplanation(lang) ??
                            '',
                        isNew: true,
                      ),
                    ),
                  ],
                )
              else ...[
                _ProvisionCard(
                  header: AppStrings.get(lang, 'originalProvision'),
                  code: corr.sourceSection?.displayCode ?? '—',
                  title: corr.sourceSection?.localizedTitle(lang) ??
                      'No direct IPC equivalent',
                  summary: comp?.previousSummary(lang) ??
                      corr.sourceSection?.localizedExplanation(lang) ??
                      '',
                  isNew: false,
                ),
                const SizedBox(height: AppSpacing.sm),
                _ProvisionCard(
                  header: AppStrings.get(lang, 'newProvision'),
                  code: corr.targetSection?.displayCode ?? '—',
                  title: corr.targetSection?.localizedTitle(lang) ??
                      'Omitted / No direct BNS equivalent',
                  summary: comp?.newSummary(lang) ??
                      corr.targetSection?.localizedExplanation(lang) ??
                      '',
                  isNew: true,
                ),
              ],

              const SizedBox(height: AppSpacing.lg),

              if (comp == null || !comp.isVerified)
                _PendingVerificationBox(lang: lang)
              else ...[
                _ChangeBlock(
                  icon: Icons.edit_note_rounded,
                  title: AppStrings.get(lang, 'wordingChanges'),
                  content: comp.wordingChanges(lang) ?? 'No material wording change noted.',
                ),
                const SizedBox(height: AppSpacing.sm),
                _ChangeBlock(
                  icon: Icons.gavel_rounded,
                  title: AppStrings.get(lang, 'punishmentChanges'),
                  content: comp.punishmentChanges(lang) ?? 'No change in prescribed punishment.',
                ),
                const SizedBox(height: AppSpacing.sm),
                _ChangeBlock(
                  icon: Icons.rule_rounded,
                  title: AppStrings.get(lang, 'importantExceptions'),
                  content: comp.importantExceptions(lang) ??
                      'Refer to statutory text for general exceptions.',
                ),
                const SizedBox(height: AppSpacing.sm),
                _ChangeBlock(
                  icon: Icons.open_with_rounded,
                  title: AppStrings.get(lang, 'scopeChanges'),
                  content: comp.scopeChanges(lang) ?? 'Scope remains substantially aligned.',
                ),
              ],

              const SizedBox(height: AppSpacing.lg),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.get(lang, 'officialSource'),
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(corr.sourceEvidence, style: theme.textTheme.bodySmall),
                      if (corr.lastVerifiedAt != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          '${AppStrings.get(lang, 'lastVerified')}: ${corr.lastVerifiedAt}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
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

class _ProvisionCard extends StatelessWidget {
  const _ProvisionCard({
    required this.header,
    required this.code,
    required this.title,
    required this.summary,
    required this.isNew,
  });

  final String header;
  final String code;
  final String title;
  final String summary;
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = isNew
        ? (isDark ? AppColors.verifiedFgDark : AppColors.verifiedFgLight)
        : (isDark ? AppColors.infoFgDark : AppColors.infoFgLight);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(header, style: theme.textTheme.labelSmall?.copyWith(color: accent)),
            const SizedBox(height: 6),
            Text(code, style: theme.textTheme.titleLarge?.copyWith(color: accent)),
            const SizedBox(height: 4),
            Text(title, style: theme.textTheme.titleMedium),
            if (summary.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(summary, style: theme.textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}

class _ChangeBlock extends StatelessWidget {
  const _ChangeBlock({
    required this.icon,
    required this.title,
    required this.content,
  });

  final IconData icon;
  final String title;
  final String content;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: AppSpacing.xs),
                Text(title, style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(content, style: theme.textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}

class _PendingVerificationBox extends StatelessWidget {
  const _PendingVerificationBox({required this.lang});

  final AppLanguage lang;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final fg = isDark ? AppColors.pendingFgDark : AppColors.pendingFgLight;
    final bg = isDark ? AppColors.pendingBgDark : AppColors.pendingBgLight;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.schedule_outlined, color: fg),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              AppStrings.get(lang, 'comparisonPendingMessage'),
              style: theme.textTheme.bodyLarge?.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
