import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/models/section_correspondence.dart';
import '../../data/providers/app_providers.dart';
import '../../shared/widgets/premium_ui_components.dart';
import '../../shared/widgets/status_badges.dart';

/// Feature 2: "What Actually Changed?" detailed comparison screen.
/// Always vertically stacked per Claude `SCREEN_BY_SCREEN_FINDINGS.md`.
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
    final loaded =
        await ref.read(legalRepositoryProvider).getCorrespondenceById(id);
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
    final tokens = context.tokens;
    final theme = Theme.of(context);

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
          subtitle: AppStrings.get(lang, 'comparisonUnavailableMessage'),
        ),
      );
    }

    final comp = corr.comparison;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get(lang, 'featureChangedTitle')),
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
                ],
              ),
              if (lang == AppLanguage.hi &&
                  (corr.currentLawSection?.legalTextHi == null ||
                      corr.currentLawSection!.legalTextHi!.trim().isEmpty ||
                      corr.previousLawSection?.legalTextHi == null ||
                      corr.previousLawSection!.legalTextHi!.trim().isEmpty)) ...[
                const SizedBox(height: AppSpacing.sm),
                NoticeBanner(
                  tone: NoticeTone.green,
                  message: AppStrings.get(lang, 'hindiTextUnavailableNotice'),
                ),
              ],
              const SizedBox(height: AppSpacing.md),

              _ProvisionCard(
                header: AppStrings.get(lang, 'newProvision'),
                code: corr.currentLawSection?.localizedCode(lang) ?? '—',
                title: corr.currentLawSection?.localizedTitle(lang) ??
                    AppStrings.get(lang, 'omittedNoEquivalent'),
                summary: comp?.newSummary(lang) ??
                    corr.currentLawSection?.localizedExplanation(lang) ??
                    '',
                accent: tokens.bns,
                badgeBg: tokens.bnsBg,
              ),
              ComparisonConnector(
                label: AppStrings.get(lang, 'ipcBnsMappingTitle'),
              ),
              _ProvisionCard(
                header: AppStrings.get(lang, 'originalProvision'),
                code: corr.previousLawSection?.localizedCode(lang) ?? '—',
                title: corr.previousLawSection?.localizedTitle(lang) ??
                    AppStrings.get(lang, 'noDirectIpcEquivalent'),
                summary: comp?.previousSummary(lang) ??
                    corr.previousLawSection?.localizedExplanation(lang) ??
                    '',
                accent: tokens.ipc,
                badgeBg: tokens.ipcBg,
              ),

              if (comp == null) ...[
                if (corr.localizedExplanation(lang).trim().isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  _ChangeBlock(
                    icon: Icons.compare_arrows_rounded,
                    title: AppStrings.get(lang, 'mappingExplanation'),
                    content: corr.localizedExplanation(lang),
                  ),
                ],
              ] else ...[
                const SizedBox(height: AppSpacing.md),
                _ChangeBlock(
                  icon: Icons.edit_note_rounded,
                  title: AppStrings.get(lang, 'wordingChanges'),
                  content: comp.wordingChanges(lang) ??
                      AppStrings.get(lang, 'noWordingChange'),
                ),
                const SizedBox(height: AppSpacing.xs),
                _ChangeBlock(
                  icon: Icons.gavel_rounded,
                  title: AppStrings.get(lang, 'punishmentChanges'),
                  content: comp.punishmentChanges(lang) ??
                      AppStrings.get(lang, 'noPunishmentChange'),
                ),
                const SizedBox(height: AppSpacing.xs),
                _ChangeBlock(
                  icon: Icons.rule_rounded,
                  title: AppStrings.get(lang, 'importantExceptions'),
                  content: comp.importantExceptions(lang) ??
                      AppStrings.get(lang, 'referExceptions'),
                ),
                const SizedBox(height: AppSpacing.xs),
                _ChangeBlock(
                  icon: Icons.open_with_rounded,
                  title: AppStrings.get(lang, 'scopeChanges'),
                  content: comp.scopeChanges(lang) ??
                      AppStrings.get(lang, 'scopeAligned'),
                ),
              ],

              const SizedBox(height: AppSpacing.md),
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
                          '${AppStrings.get(lang, 'lastVerified')}: ${DateFormatter.formatDisplayDate(corr.lastVerifiedAt)}',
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
    required this.accent,
    required this.badgeBg,
  });

  final String header;
  final String code;
  final String title;
  final String summary;
  final Color accent;
  final Color badgeBg;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              header,
              style: theme.textTheme.bodySmall?.copyWith(
                color: accent,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            IdTag(label: code, color: accent, bg: badgeBg, fontSize: 15),
            const SizedBox(height: 8),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            if (summary.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(summary, style: theme.textTheme.bodySmall),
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
    final tokens = context.tokens;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: tokens.navy),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(content, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
