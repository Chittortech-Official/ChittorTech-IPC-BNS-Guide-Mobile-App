import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_strings.dart';
import '../../data/repositories/ipc_hindi_preview_repository.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/providers/app_providers.dart';
import '../../shared/widgets/app_shell_scaffold.dart';
import '../../shared/widgets/motion_kit.dart';
import '../../shared/widgets/tricolour_developer_footer.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: MotionKit.dur(context, const Duration(milliseconds: 380)),
      curve: MotionKit.easeOutCubic,
    );
  }

  void _showHindiRestrictionDialog(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);

    showClaudeDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(
          children: [
            Icon(Icons.verified_user_outlined, color: tokens.navy, size: 22),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Hindi Language Verification in Progress',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        content: Text(
          'Hindi legal content is currently undergoing verification to ensure '
          'accuracy and reliability. Until this process is completed, the '
          'application will remain available in English.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: tokens.textMuted,
            height: 1.45,
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showDatasetDialog(
    BuildContext context, {
    required AppLanguage lang,
    required String datasetVer,
    required String lastVerified,
    required int totalSections,
  }) {
    showClaudeDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final datasetInfo = ref.watch(datasetInfoProvider).valueOrNull;

    final datasetVer = datasetInfo?.version ?? '2026.12.15-option-a-repaired-rc';
    final lastVerified = DateFormatter.formatDisplayDate(datasetInfo?.lastVerifiedAt);
    final totalSections = datasetInfo?.totalSections ?? 942;

    return Scaffold(
      backgroundColor: tokens.bg,
      appBar: AppBar(
        title: Text(AppStrings.get(lang, 'settingsTitle')),
        actions: const [
          LanguageSwitcherAction(),
        ],
      ),
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                // 1. Language Section
                _SectionHeader(title: AppStrings.get(lang, 'language')),
                _SettingsGroup(
                  children: [
                    _SettingsRow(
                      leadingIcon: Icons.language_rounded,
                      leadingColor: lang == AppLanguage.en
                          ? tokens.navy
                          : tokens.textMuted,
                      title: 'English',
                      subtitle: lang == AppLanguage.en
                          ? 'Active application language'
                          : null,
                      trailing: lang == AppLanguage.en
                          ? Icon(
                              Icons.check_circle_rounded,
                              color: tokens.navy,
                              size: 20,
                            )
                          : const Icon(Icons.radio_button_unchecked_rounded),
                      onTap: () => setAppLanguage(ref, AppLanguage.en),
                    ),
                    Divider(height: 1, indent: 56, color: tokens.border),
                    _SettingsRow(
                      leadingIcon: Icons.translate_rounded,
                      leadingColor: lang == AppLanguage.hi
                          ? Theme.of(context).colorScheme.primary
                          : tokens.textMuted,
                      title: 'हिन्दी (Hindi)',
                      subtitle: lang == AppLanguage.hi ? 'सक्रिय ऐप भाषा' : null,
                      trailing: lang == AppLanguage.hi
                          ? Icon(
                              Icons.check_circle_rounded,
                              color: Theme.of(context).colorScheme.primary,
                            )
                          : const Icon(Icons.radio_button_unchecked_rounded),
                      onTap: () => setAppLanguage(ref, AppLanguage.hi),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.lg),

                // 2. Application & Dataset Section
                _SectionHeader(title: AppStrings.get(lang, 'aboutApp')),
                _SettingsGroup(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              AppConstants.officialLogoAsset,
                              width: 44,
                              height: 44,
                              fit: BoxFit.contain,
                              semanticLabel: AppConstants.appName,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.get(lang, 'appTitle'),
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: tokens.navy,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${AppStrings.get(lang, 'developedBy')} • v${AppConstants.appVersion}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: tokens.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 1, indent: 56, color: tokens.border),
                    _SettingsRow(
                      leadingIcon: Icons.event_available_outlined,
                      leadingColor: tokens.navy,
                      title: AppStrings.get(lang, 'effectiveDate'),
                      subtitle: AppStrings.get(lang, 'bnsCommencementDetail'),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.lg),

                // 3. Offline & Privacy Section
                _SectionHeader(title: AppStrings.get(lang, 'privacyGuaranteeTitle')),
                _SettingsGroup(
                  children: [
                    _SettingsRow(
                      leadingIcon: Icons.verified_user_outlined,
                      leadingColor: tokens.forest,
                      title: AppStrings.get(lang, 'privacyGuaranteeTitle'),
                      subtitle: AppStrings.get(lang, 'privacyGuaranteeBody'),
                    ),
                  ],
                ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.only(top: AppSpacing.lg),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: TricolourDeveloperFooter(
                    lang: lang,
                    onBackToTop: _scrollToTop,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: tokens.textMuted,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
            ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      decoration: BoxDecoration(
        color: tokens.surface,
        border: Border(
          top: BorderSide(color: tokens.border, width: 1),
          bottom: BorderSide(color: tokens.border, width: 1),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.leadingIcon,
    required this.leadingColor,
    required this.title,
    this.subtitle,
    this.subtitleColor,
    this.trailing,
    this.onTap,
  });

  final IconData leadingIcon;
  final Color leadingColor;
  final String title;
  final String? subtitle;
  final Color? subtitleColor;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);

    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 28,
              child: Icon(leadingIcon, color: leadingColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: tokens.text,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: subtitleColor ?? tokens.textMuted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing!,
            ],
          ],
        ),
      ),
    );

    if (onTap == null) return content;
    return InkWell(onTap: onTap, child: content);
  }
}
