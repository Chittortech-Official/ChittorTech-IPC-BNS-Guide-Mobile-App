import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/providers/app_providers.dart';
import '../../data/remote/supabase_sync_service.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _checking = false;
  String? _statusMessage;

  Future<void> _checkUpdates(String currentVersion, AppLanguage lang) async {
    setState(() {
      _checking = true;
      _statusMessage = null;
    });

    final sync = ref.read(supabaseSyncServiceProvider);
    final result = await sync.checkForUpdates(currentVersion: currentVersion);

    String message;
    if (result.status == UpdateCheckStatus.updateAvailable && result.manifest != null) {
      final applyStatus = await sync.downloadAndApplyUpdate(result.manifest!);
      message = switch (applyStatus) {
        UpdateApplyStatus.applied => AppStrings.get(lang, 'updateUpToDate'),
        UpdateApplyStatus.unsignedBlocked => AppStrings.get(lang, 'updateUnsignedBlocked'),
        UpdateApplyStatus.checksumMismatch ||
        UpdateApplyStatus.integrityFailed =>
          AppStrings.get(lang, 'updateIntegrityFailed'),
        UpdateApplyStatus.downloadFailed => AppStrings.get(lang, 'updateOffline'),
      };
      if (applyStatus == UpdateApplyStatus.applied) {
        ref.invalidate(datasetInfoProvider);
      }
    } else {
      message = switch (result.status) {
        UpdateCheckStatus.upToDate => AppStrings.get(lang, 'updateUpToDate'),
        UpdateCheckStatus.updateAvailable =>
          '${AppStrings.get(lang, 'updateAvailableVersion')}: ${result.manifest?.versionCode}',
        UpdateCheckStatus.offline => AppStrings.get(lang, 'updateOffline'),
        UpdateCheckStatus.notConfigured => AppStrings.get(lang, 'updateNotConfigured'),
        UpdateCheckStatus.error =>
          '${AppStrings.get(lang, 'updateOffline')} (${result.message ?? ''})',
      };
    }

    if (!mounted) return;
    setState(() {
      _checking = false;
      _statusMessage = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final themeMode = ref.watch(themeModeProvider);
    final datasetAsync = ref.watch(datasetInfoProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.get(lang, 'settings'))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              // Language (Persisted)
              Text(AppStrings.get(lang, 'language'), style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              SegmentedButton<AppLanguage>(
                segments: const [
                  ButtonSegment(value: AppLanguage.en, label: Text('English')),
                  ButtonSegment(value: AppLanguage.hi, label: Text('हिन्दी (Hindi)')),
                ],
                selected: {lang},
                onSelectionChanged: (s) => setAppLanguage(ref, s.first),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Appearance (Persisted)
              Text(AppStrings.get(lang, 'appearance'), style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              SegmentedButton<ThemeMode>(
                segments: [
                  ButtonSegment(
                    value: ThemeMode.system,
                    label: Text(AppStrings.get(lang, 'themeSystem')),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    label: Text(AppStrings.get(lang, 'themeLight')),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    label: Text(AppStrings.get(lang, 'themeDark')),
                  ),
                ],
                selected: {themeMode},
                onSelectionChanged: (s) => setAppThemeMode(ref, s.first),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Offline Dataset Info & Optional Update Check
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: datasetAsync.when(
                    loading: () => const Center(child: CircularProgressIndicator.adaptive()),
                    error: (e, _) => Text(e.toString()),
                    data: (info) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppStrings.get(lang, 'datasetInfo'),
                            style: theme.textTheme.titleMedium),
                        const SizedBox(height: AppSpacing.xs),
                        Text('${AppStrings.get(lang, 'datasetVersion')}: ${info.version}',
                            style: theme.textTheme.bodyMedium),
                        Text(
                          '${AppStrings.get(lang, 'lastVerified')}: '
                          '${lang == AppLanguage.hi && info.lastVerifiedAt.toLowerCase().startsWith('pending') ? AppStrings.get(lang, 'pendingGazetteVerification') : DateFormatter.formatDisplayDate(info.lastVerifiedAt)}',
                          style: theme.textTheme.bodyMedium,
                        ),
                        Text(
                          '${AppStrings.get(lang, 'provisionsLabel')}: ${info.totalSections} (${info.verifiedSections} ${AppStrings.get(lang, 'verifiedWord')})',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _checking ? null : () => _checkUpdates(info.version, lang),
                            icon: _checking
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.sync_rounded, size: 18),
                            label: Text(AppStrings.get(
                                lang, _checking ? 'checkingUpdates' : 'checkUpdates')),
                          ),
                        ),
                        if (_statusMessage != null) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Text(_statusMessage!, style: theme.textTheme.bodySmall),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Privacy & Offline Guarantee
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
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        AppStrings.get(lang, 'privacyGuaranteeBody'),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // About Application
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      Image.asset(
                        AppConstants.officialLogoAsset,
                        width: 56,
                        height: 56,
                        semanticLabel: AppConstants.appName,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.get(lang, 'aboutApp'),
                              style: theme.textTheme.labelSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              AppStrings.get(lang, 'appTitle'),
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${AppStrings.get(lang, 'developedBy')} • v${AppConstants.appVersion}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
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
