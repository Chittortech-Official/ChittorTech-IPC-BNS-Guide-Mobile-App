import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// Option item for [SingleRowFilterBar].
class FilterOption<T> {
  const FilterOption({
    required this.value,
    required this.label,
    this.icon,
  });

  final T value;
  final String label;
  final IconData? icon;
}

/// Single-row horizontally scrollable filter pill bar that avoids awkward multi-row chip wrapping.
class SingleRowFilterBar<T> extends StatelessWidget {
  const SingleRowFilterBar({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.md),
  });

  final List<FilterOption<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
        itemBuilder: (context, index) {
          final opt = options[index];
          final isSelected = opt.value == selected;
          final bg = isSelected
              ? (isDark ? AppColors.primaryDark : AppColors.primaryLight)
              : theme.colorScheme.surface;
          final fg = isSelected
              ? (isDark ? AppColors.bgDark : Colors.white)
              : theme.colorScheme.onSurfaceVariant;
          final borderColor = isSelected ? bg : theme.colorScheme.outline;

          return Semantics(
            button: true,
            selected: isSelected,
            label: opt.label,
            child: Material(
              color: bg,
              shape: StadiumBorder(
                side: BorderSide(color: borderColor, width: 1),
              ),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () => onSelected(opt.value),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (opt.icon != null) ...[
                        Icon(opt.icon, size: 15, color: fg),
                        const SizedBox(width: 6),
                      ] else if (isSelected) ...[
                        Icon(Icons.check_rounded, size: 15, color: fg),
                        const SizedBox(width: 5),
                      ],
                      Text(
                        opt.label,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: fg,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Elevated pill search field with subtle focus shadow and clear affordance.
class ElevatedSearchField extends StatelessWidget {
  const ElevatedSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.clearTooltip,
    required this.onChanged,
    required this.onClear,
    this.focusNode,
    this.hasFocus = false,
  });

  final TextEditingController controller;
  final String hintText;
  final String clearTooltip;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final FocusNode? focusNode;
  final bool hasFocus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final shadowColor = isDark
        ? Colors.black.withValues(alpha: 0.35)
        : AppColors.cardShadowLight;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        boxShadow: [
          BoxShadow(
            color: hasFocus
                ? theme.colorScheme.primary.withValues(alpha: isDark ? 0.25 : 0.14)
                : shadowColor,
            blurRadius: hasFocus ? 16 : 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: hintText,
          prefixIcon: Icon(
            Icons.search_rounded,
            color: hasFocus ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
          ),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  tooltip: clearTooltip,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: onClear,
                )
              : null,
        ),
      ),
    );
  }
}

/// Slim, high-clarity notice banner for statutory cautions and transitional dates.
class StatutoryNoticeBanner extends StatelessWidget {
  const StatutoryNoticeBanner({
    super.key,
    required this.icon,
    required this.text,
    this.accentColor,
    this.backgroundColor,
  });

  final IconData icon;
  final String text;
  final Color? accentColor;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = accentColor ?? theme.colorScheme.primary;
    final bg = backgroundColor ?? theme.colorScheme.surfaceContainerHighest;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.65)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 17, color: accent),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface,
                height: 1.42,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Section header label with optional trailing widget (e.g. result count).
class SectionHeaderLabel extends StatelessWidget {
  const SectionHeaderLabel({
    super.key,
    required this.title,
    this.trailing,
  });

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Visual transition connector between IPC 1860 and BNS 2023 cards in stacked comparison view.
class ComparisonConnector extends StatelessWidget {
  const ComparisonConnector({
    super.key,
    required this.label,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = isDark ? AppColors.surfaceSubtleDark : AppColors.surfaceSubtleLight;
    final fg = isDark ? AppColors.goldAccentDark : AppColors.goldTextLight;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(child: Divider(color: theme.colorScheme.outline)),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              border: Border.all(color: theme.colorScheme.outline),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.arrow_downward_rounded, size: 14, color: fg),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: Divider(color: theme.colorScheme.outline)),
        ],
      ),
    );
  }
}

