import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/providers/app_providers.dart';
import '../../data/repositories/situation_repository.dart';
import '../../shared/widgets/status_badges.dart';

class SituationDetailScreen extends ConsumerWidget {
  const SituationDetailScreen({super.key, required this.incidentId});

  final String incidentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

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
                  Align(
                    alignment: Alignment.centerLeft,
                    child: VerificationBadge(status: cat.verificationStatus, lang: lang),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(cat.localizedTitle(lang), style: theme.textTheme.headlineMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(cat.localizedDescription(lang), style: theme.textTheme.bodyLarge),
                  const SizedBox(height: AppSpacing.md),

                  // Prominent Statutory Caution near top
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.cautionBgDark : AppColors.cautionBgLight,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              size: 20,
                              color: isDark ? AppColors.cautionFgDark : AppColors.cautionFgLight,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                AppStrings.get(lang, 'situationCautionHeader'),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: isDark ? AppColors.cautionFgDark : AppColors.cautionFgLight,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          cat.localizedCautions(lang),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: isDark ? AppColors.cautionFgDark : AppColors.cautionFgLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Key Legal Elements to Review
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.get(lang, 'keyElementsReview'),
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(cat.localizedKeyElements(lang), style: theme.textTheme.bodyLarge),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Potentially Relevant Provisions
                  Text(
                    AppStrings.get(lang, 'potentiallyRelevant'),
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ...detail.references.map((refItem) {
                    final sec = refItem.section;
                    if (sec == null) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(AppSpacing.md),
                          title: Text(
                            '${sec.displayCode} — ${sec.localizedTitle(lang)}',
                            style: theme.textTheme.titleMedium,
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              refItem.localizedRelevanceNote(lang),
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => context.push('/section/${sec.id}'),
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
