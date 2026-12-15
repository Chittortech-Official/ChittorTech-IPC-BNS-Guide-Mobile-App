import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/section_correspondence.dart';
import '../../data/providers/app_providers.dart';
import '../../shared/widgets/premium_ui_components.dart';
import '../../shared/widgets/status_badges.dart';

/// Dedicated "What Actually Changed?" screen listing notable IPC -> BNS transitions,
/// new provisions, and splits with clear verification status.
class NotableChangesScreen extends ConsumerStatefulWidget {
  const NotableChangesScreen({super.key});

  @override
  ConsumerState<NotableChangesScreen> createState() => _NotableChangesScreenState();
}

class _NotableChangesScreenState extends ConsumerState<NotableChangesScreen> {
  MappingType? _filterType;

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final theme = Theme.of(context);
    final changesAsync = ref.watch(notableChangesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get(lang, 'featureChangedTitle')),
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
                  AppSpacing.sm,
                ),
                child: StatutoryNoticeBanner(
                  icon: Icons.verified_user_outlined,
                  text: AppStrings.get(lang, 'noNotableChangesYet'),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: SingleRowFilterBar<MappingType?>(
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
                  onSelected: (val) => setState(() => _filterType = val),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: changesAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator.adaptive()),
                  error: (e, _) => Center(child: Text(e.toString())),
                  data: (items) {
                    final filtered = _filterType == null
                        ? items
                        : items.where((c) => c.mappingType == _filterType).toList();

                    if (filtered.isEmpty) {
                      return EmptyStateView(
                        icon: Icons.compare_arrows_rounded,
                        title: AppStrings.get(lang, 'noResultsTitle'),
                        subtitle: AppStrings.get(lang, 'noNotableChangesYet'),
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
                      itemBuilder: (context, index) {
                        final corr = filtered[index];
                        final srcLabel = corr.sourceSection?.displayCode ?? 'New in BNS';
                        final tgtLabel = corr.targetSection?.displayCode ?? 'Omitted';
                        final title = corr.targetSection?.localizedTitle(lang) ??
                            corr.sourceSection?.localizedTitle(lang) ??
                            '';

                        return Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                            onTap: () => context.push(
                              '/comparison/${corr.id}',
                              extra: corr,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Wrap(
                                          spacing: 6,
                                          runSpacing: 6,
                                          crossAxisAlignment: WrapCrossAlignment.center,
                                          children: [
                                            Text(
                                              srcLabel,
                                              style: theme.textTheme.labelLarge?.copyWith(
                                                color: theme.colorScheme.primary,
                                              ),
                                            ),
                                            const Icon(Icons.arrow_forward_rounded, size: 15),
                                            Text(
                                              tgtLabel,
                                              style: theme.textTheme.labelLarge?.copyWith(
                                                color: theme.colorScheme.primary,
                                              ),
                                            ),
                                            MappingBadge(type: corr.mappingType, lang: lang),
                                          ],
                                        ),
                                      ),
                                      Icon(Icons.chevron_right_rounded,
                                          color: theme.colorScheme.outline),
                                    ],
                                  ),
                                  if (title.isNotEmpty) ...[
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(title, style: theme.textTheme.titleMedium),
                                  ],
                                  const SizedBox(height: 4),
                                  Text(
                                    corr.localizedExplanation(lang),
                                    style: theme.textTheme.bodySmall,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 10),
                                  VerificationBadge(
                                    status: corr.comparison?.verificationStatus ??
                                        corr.reviewStatus,
                                    lang: lang,
                                    compact: true,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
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

