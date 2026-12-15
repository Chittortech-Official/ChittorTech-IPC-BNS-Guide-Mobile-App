import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/providers/app_providers.dart';
import '../../shared/widgets/premium_ui_components.dart';
import '../../shared/widgets/status_badges.dart';

/// Feature 4: Real-Life Situation Finder.
/// Deterministic, curated reference system — never an AI offence/FIR engine.
class SituationFinderScreen extends ConsumerStatefulWidget {
  const SituationFinderScreen({super.key});

  @override
  ConsumerState<SituationFinderScreen> createState() => _SituationFinderScreenState();
}

class _SituationFinderScreenState extends ConsumerState<SituationFinderScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final theme = Theme.of(context);
    final situationsAsync = ref.watch(situationsListProvider(_query));

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get(lang, 'featureSituationTitle')),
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
                child: Column(
                  children: [
                    ElevatedSearchField(
                      controller: _controller,
                      hintText: AppStrings.get(lang, 'searchIncidentHint'),
                      clearTooltip: AppStrings.get(lang, 'clearSearch'),
                      onChanged: (v) => setState(() => _query = v.trim()),
                      onClear: () {
                        _controller.clear();
                        setState(() => _query = '');
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    StatutoryNoticeBanner(
                      icon: Icons.shield_outlined,
                      text: AppStrings.get(lang, 'situationDisclaimer'),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: situationsAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator.adaptive()),
                  error: (e, _) => Center(child: Text(e.toString())),
                  data: (items) {
                    if (items.isEmpty) {
                      return EmptyStateView(
                        icon: Icons.search_off_rounded,
                        title: AppStrings.get(lang, 'noResultsTitle'),
                        subtitle: AppStrings.get(lang, 'noResultsBody'),
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        final isDark = theme.brightness == Brightness.dark;
                        final iconBg = isDark
                            ? AppColors.secondaryContainerDark
                            : AppColors.secondaryContainerLight;
                        final iconFg = isDark
                            ? AppColors.secondaryDark
                            : AppColors.primaryLight;

                        return Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                            onTap: () => context.push('/situations/${item.id}'),
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: iconBg,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      _categoryIcon(item.id),
                                      size: 22,
                                      color: iconFg,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.localizedTitle(lang),
                                          style: theme.textTheme.titleMedium,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          item.localizedDescription(lang),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    color: theme.colorScheme.onSurfaceVariant,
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

  IconData _categoryIcon(String id) {
    final lower = id.toLowerCase();
    if (lower.contains('theft') || lower.contains('snatch')) {
      return Icons.shopping_bag_outlined;
    }
    if (lower.contains('assault') || lower.contains('hurt')) {
      return Icons.health_and_safety_outlined;
    }
    if (lower.contains('intimidat') || lower.contains('threat')) {
      return Icons.record_voice_over_outlined;
    }
    if (lower.contains('mischief') || lower.contains('damage')) {
      return Icons.broken_image_outlined;
    }
    if (lower.contains('cyber') || lower.contains('fraud') || lower.contains('cheat')) {
      return Icons.security_outlined;
    }
    if (lower.contains('trespass') || lower.contains('property')) {
      return Icons.home_work_outlined;
    }
    return Icons.gavel_rounded;
  }
}

