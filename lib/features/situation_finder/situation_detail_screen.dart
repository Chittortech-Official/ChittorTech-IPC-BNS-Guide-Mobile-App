import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_tokens.dart';
import '../../data/providers/app_providers.dart';
import '../../data/repositories/situation_repository.dart';
import '../../shared/widgets/premium_ui_components.dart';
import '../../shared/widgets/status_badges.dart';

class SituationDetailScreen extends ConsumerWidget {
  const SituationDetailScreen({super.key, required this.incidentId});

  final String incidentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final tokens = context.tokens;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get(lang, 'featureSituationTitle')),
      ),
      body: FutureBuilder<SituationDetail?>(
        future: ref.read(situationRepositoryProvider).getSituationDetail(incidentId),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }
          final detail = snap.data;
          if (detail == null) {
            return EmptyStateView(
              icon: Icons.error_outline_rounded,
              title: AppStrings.get(lang, 'noResultsTitle'),
              subtitle: AppStrings.get(lang, 'noResultsBody'),
            );
          }

          final cat = detail.category;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          VerificationBadge(status: cat.verificationStatus, lang: lang),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            cat.localizedTitle(lang),
                            style: theme.textTheme.headlineMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            cat.localizedDescription(lang),
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  NoticeBanner(
                    tone: NoticeTone.red,
                    icon: Icons.warning_amber_rounded,
                    title: AppStrings.get(lang, 'situationCautionHeader'),
                    message: cat.localizedCautions(lang),
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  if (cat.localizedKeyElements(lang).isNotEmpty) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.get(lang, 'keyElementsReview'),
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: tokens.bns,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              cat.localizedKeyElements(lang),
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],

                  Text(
                    AppStrings.get(lang, 'potentiallyRelevant'),
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  ...detail.references.map((item) {
                    final sec = item.section;
                    if (sec == null) return const SizedBox.shrink();
                    final isBns = sec.actCode == 'BNS_2023';

                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                          onTap: () => context.push('/section/${sec.id}'),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    IdTag(
                                      label: sec.localizedCode(lang),
                                      color: isBns ? tokens.bns : tokens.ipc,
                                      bg: isBns ? tokens.bnsBg : tokens.ipcBg,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        sec.localizedTitle(lang),
                                        style: theme.textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      size: 20,
                                      color: tokens.textMuted,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  item.localizedRelevanceNote(lang),
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
