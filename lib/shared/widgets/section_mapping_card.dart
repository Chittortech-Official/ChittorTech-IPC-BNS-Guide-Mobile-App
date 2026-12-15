import 'package:flutter/material.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/legal_section.dart';
import '../../data/repositories/legal_repository.dart';
import 'status_badges.dart';

/// Displays a legal section with its inline IPC -> BNS (or BNS -> IPC) counterpart,
/// mapping classification badge, and verification status.
class SectionMappingCard extends StatelessWidget {
  const SectionMappingCard({
    super.key,
    required this.item,
    required this.lang,
    required this.onTap,
  });

  final SectionWithMappings item;
  final AppLanguage lang;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final sec = item.section;
    final primaryCorr = item.primaryCorrespondence;

    LegalSection? counterpart;
    if (primaryCorr != null) {
      counterpart = primaryCorr.sourceSectionId == sec.id
          ? primaryCorr.targetSection
          : primaryCorr.sourceSection;
    }

    final isBns = sec.actCode == 'BNS_2023';
    final srcFg = isBns
        ? (isDark ? AppColors.verifiedFgDark : AppColors.verifiedFgLight)
        : (isDark ? AppColors.infoFgDark : AppColors.infoFgLight);
    final srcBg = isBns
        ? (isDark ? AppColors.verifiedBgDark : AppColors.verifiedBgLight)
        : (isDark ? AppColors.infoBgDark : AppColors.infoBgLight);

    final tgtIsBns = counterpart?.actCode == 'BNS_2023';
    final tgtFg = tgtIsBns
        ? (isDark ? AppColors.verifiedFgDark : AppColors.verifiedFgLight)
        : (isDark ? AppColors.infoFgDark : AppColors.infoFgLight);
    final tgtBg = tgtIsBns
        ? (isDark ? AppColors.verifiedBgDark : AppColors.verifiedBgLight)
        : (isDark ? AppColors.infoBgDark : AppColors.infoBgLight);

    return Semantics(
      button: true,
      label: '${sec.displayCode}${counterpart != null ? " to ${counterpart.displayCode}" : ""}, ${sec.localizedTitle(lang)}',
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          boxShadow: isDark
              ? const []
              : const [
                  BoxShadow(
                    color: AppColors.cardShadowLight,
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
        ),
        child: Card(
          child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          onTap: onTap,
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
                          _CodePill(label: sec.displayCode, fg: srcFg, bg: srcBg),
                          if (counterpart != null) ...[
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 16,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            _CodePill(
                              label: counterpart.displayCode,
                              fg: tgtFg,
                              bg: tgtBg,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (primaryCorr != null) ...[
                      const SizedBox(width: 6),
                      MappingBadge(type: primaryCorr.mappingType, lang: lang),
                    ],
                    const SizedBox(width: 4),
                    Icon(Icons.chevron_right_rounded, color: theme.colorScheme.onSurfaceVariant),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  sec.localizedTitle(lang),
                  style: theme.textTheme.titleMedium,
                ),
                if (sec.localizedExplanation(lang) != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    sec.localizedExplanation(lang)!,
                    style: theme.textTheme.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (sec.verificationStatus != VerificationStatus.verified ||
                    sec.isRepealed ||
                    sec.englishVerificationStatus == 'source_unavailable') ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      if (sec.verificationStatus != VerificationStatus.verified)
                        VerificationBadge(
                          status: sec.verificationStatus,
                          lang: lang,
                          compact: true,
                        ),
                      if (sec.isRepealed)
                        _CodePill(
                          label: 'Repealed',
                          fg: theme.colorScheme.onErrorContainer,
                          bg: theme.colorScheme.errorContainer,
                        ),
                      if (sec.englishVerificationStatus == 'source_unavailable')
                        _CodePill(
                          label: 'Text Unavailable',
                          fg: theme.colorScheme.onSurfaceVariant,
                          bg: theme.colorScheme.surfaceContainerHighest,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
  }
}

class _CodePill extends StatelessWidget {
  const _CodePill({
    required this.label,
    required this.fg,
    required this.bg,
  });

  final String label;
  final Color fg;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(color: fg),
      ),
    );
  }
}

