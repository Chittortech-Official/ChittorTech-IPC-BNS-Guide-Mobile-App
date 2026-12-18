import 'package:flutter/material.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/legal_section.dart';
import '../../data/models/section_correspondence.dart';

/// Subtle, trustworthy pill indicating offline-first readiness.
class OfflineBadge extends StatelessWidget {
  const OfflineBadge({super.key, required this.lang});

  final AppLanguage lang;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? AppColors.verifiedFgDark : AppColors.verifiedFgLight;
    final bg = isDark ? AppColors.verifiedBgDark : AppColors.verifiedBgLight;

    return Semantics(
      label: AppStrings.get(lang, 'offlineReady'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.offline_pin_outlined, size: 14, color: fg),
            const SizedBox(width: 5),
            Text(
              AppStrings.get(lang, 'offlineReady'),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg),
            ),
          ],
        ),
      ),
    );
  }
}

/// Displays verification status with zero ambiguity.
class VerificationBadge extends StatelessWidget {
  const VerificationBadge({
    super.key,
    required this.status,
    required this.lang,
    this.compact = false,
  });

  final VerificationStatus status;
  final AppLanguage lang;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final (label, fg, bg, icon) = switch (status) {
      VerificationStatus.verified => (
          AppStrings.get(lang, 'verifiedBadge'),
          isDark ? AppColors.verifiedFgDark : AppColors.verifiedFgLight,
          isDark ? AppColors.verifiedBgDark : AppColors.verifiedBgLight,
          Icons.verified_outlined,
        ),
      VerificationStatus.pendingVerification => (
          AppStrings.get(lang, 'pendingBadge'),
          isDark ? AppColors.pendingFgDark : AppColors.pendingFgLight,
          isDark ? AppColors.pendingBgDark : AppColors.pendingBgLight,
          Icons.schedule_outlined,
        ),
      VerificationStatus.needsReview => (
          AppStrings.get(lang, 'needsReviewBadge'),
          isDark ? AppColors.cautionFgDark : AppColors.cautionFgLight,
          isDark ? AppColors.cautionBgDark : AppColors.cautionBgLight,
          Icons.rate_review_outlined,
        ),
    };

    if (compact) {
      final compactFg = status == VerificationStatus.pendingVerification
          ? Theme.of(context).colorScheme.onSurfaceVariant
          : fg;
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: compactFg),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: compactFg,
                    fontWeight: FontWeight.w500,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.5, color: fg),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}

/// Mapping classification pill (1:1, 1:N, N:1, Partial, No Direct Equivalent, New Provision).
class MappingBadge extends StatelessWidget {
  const MappingBadge({
    super.key,
    required this.type,
    required this.lang,
  });

  final MappingType type;
  final AppLanguage lang;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (fg, bg) = switch (type) {
      MappingType.oneToOne => (
          isDark ? AppColors.infoFgDark : AppColors.infoFgLight,
          isDark ? AppColors.infoBgDark : AppColors.infoBgLight,
        ),
      MappingType.oneToMany || MappingType.manyToOne || MappingType.partial => (
          isDark ? AppColors.pendingFgDark : AppColors.pendingFgLight,
          isDark ? AppColors.pendingBgDark : AppColors.pendingBgLight,
        ),
      MappingType.noDirectEquivalent => (
          isDark ? AppColors.cautionFgDark : AppColors.cautionFgLight,
          isDark ? AppColors.cautionBgDark : AppColors.cautionBgLight,
        ),
      MappingType.newProvision => (
          isDark ? AppColors.verifiedFgDark : AppColors.verifiedFgLight,
          isDark ? AppColors.verifiedBgDark : AppColors.verifiedBgLight,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Text(
        type.label(lang),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg),
      ),
    );
  }
}

class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: theme.colorScheme.outline),
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

