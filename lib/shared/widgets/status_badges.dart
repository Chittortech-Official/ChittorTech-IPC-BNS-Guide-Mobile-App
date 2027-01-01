import 'package:flutter/material.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_tokens.dart';
import '../../data/models/legal_section.dart';
import '../../data/models/section_correspondence.dart';

/// Subtle, trustworthy pill indicating offline-first readiness.
class OfflineBadge extends StatelessWidget {
  const OfflineBadge({super.key, required this.lang});

  final AppLanguage lang;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Semantics(
      label: AppStrings.get(lang, 'offlineReady'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: tokens.forestBg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          border: Border.all(
            color: tokens.forest.withValues(alpha: 0.25),
            width: 0.8,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.offline_pin_outlined, size: 14, color: tokens.forest),
            const SizedBox(width: 5),
            Text(
              AppStrings.get(lang, 'offlineReady'),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: tokens.forest,
                  ),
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
    if (status != VerificationStatus.verified) {
      return const SizedBox.shrink();
    }

    final tokens = context.tokens;
    final label = AppStrings.get(lang, 'verifiedBadge');
    const icon = Icons.verified_outlined;

    if (compact) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: tokens.forest),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: tokens.forest,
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
        color: tokens.forestBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusChip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.5, color: tokens.forest),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: tokens.forest,
                ),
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
    final tokens = context.tokens;
    final (fg, bg, borderColor) = switch (type) {
      MappingType.oneToOne => (
          tokens.ipc,
          tokens.ipcBg,
          tokens.ipc.withValues(alpha: 0.16),
        ),
      MappingType.oneToMany || MappingType.manyToOne || MappingType.partial => (
          tokens.terracotta,
          tokens.parchment,
          tokens.terracotta.withValues(alpha: 0.25),
        ),
      MappingType.noDirectEquivalent => (
          tokens.danger,
          tokens.dangerBg,
          tokens.danger.withValues(alpha: 0.22),
        ),
      MappingType.newProvision => (
          tokens.forest,
          tokens.forestBg,
          tokens.forest.withValues(alpha: 0.22),
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusChip),
        border: Border.all(color: borderColor, width: 0.8),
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
    final tokens = context.tokens;
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: tokens.parchment,
                shape: BoxShape.circle,
                border: Border.all(color: tokens.border),
              ),
              child: Icon(icon, size: 32, color: tokens.navy),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(color: tokens.navy),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(color: tokens.textMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
