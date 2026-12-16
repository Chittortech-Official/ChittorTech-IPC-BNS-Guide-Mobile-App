import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/providers/app_providers.dart';
import '../../shared/widgets/motion_kit.dart';
import '../../shared/widgets/premium_ui_components.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final theme = Theme.of(context);
    final datasetInfo = ref.watch(datasetInfoProvider).valueOrNull;

    final datasetVer = datasetInfo?.version ?? '2026.12.15-option-a-repaired-rc';
    final lastVerified = DateFormatter.formatDisplayDate(datasetInfo?.lastVerifiedAt);
    final totalSections = datasetInfo?.totalSections ?? 942;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get(lang, 'settingsTitle')),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              // 1. Language Segmented Control
              Text(
                AppStrings.get(lang, 'language'),
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              SegmentedControlBar<AppLanguage>(
                options: const [
                  FilterOption(value: AppLanguage.en, label: 'English'),
                  FilterOption(value: AppLanguage.hi, label: 'हिन्दी (Hindi)'),
                ],
                selected: lang,
                onSelected: (selected) => setAppLanguage(ref, selected),
              ),
              const SizedBox(height: AppSpacing.md),

              // 2. About Application + Dataset Information Dialog
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                        child: Image.asset(
                          AppConstants.officialLogoAsset,
                          width: 52,
                          height: 52,
                          fit: BoxFit.contain,
                          semanticLabel: AppConstants.appName,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.get(lang, 'aboutApp'),
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              AppConstants.appName,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${AppStrings.get(lang, 'developedBy')} • v${AppConstants.appVersion}',
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            PressScale(
                              child: OutlinedButton(
                                onPressed: () {
                                  showClaudeDialog<void>(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: Text(AppStrings.get(lang, 'datasetInfoBtn')),
                                      content: Text(
                                        '${AppStrings.get(lang, 'datasetVersion')}: $datasetVer\n'
                                        '${AppStrings.get(lang, 'lastVerified')}: $lastVerified\n'
                                        '${AppStrings.get(lang, 'provisionsLabel')}: $totalSections',
                                      ),
                                      actions: [
                                        FilledButton(
                                          onPressed: () => Navigator.of(ctx).pop(),
                                          child: Text(AppStrings.get(lang, 'ok')),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                child: Text(AppStrings.get(lang, 'datasetInfoBtn')),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),

              // 3. Effective Date
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.get(lang, 'effectiveDate'),
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppStrings.get(lang, 'bnsCommencementDetail'),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),

              // 4. Offline & Privacy Guarantee
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.get(lang, 'privacyGuaranteeTitle'),
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppStrings.get(lang, 'privacyGuaranteeBody'),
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
