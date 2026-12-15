import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_colors.dart';

/// Persistent 5-tab coordinated multicolor bottom navigation shell.
class AppShellScaffold extends ConsumerWidget {
  const AppShellScaffold({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final animDuration = disableAnim ? Duration.zero : const Duration(milliseconds: 180);

    final barBg = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final unselectedLabel =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    final tabs = [
      _NavTabSpec(
        label: AppStrings.get(lang, 'navHome'),
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_rounded,
        accent: isDark ? AppColors.tabHomeDark : AppColors.tabHomeLight,
      ),
      _NavTabSpec(
        label: AppStrings.get(lang, 'navConverter'),
        icon: Icons.swap_horiz_rounded,
        selectedIcon: Icons.swap_horiz_rounded,
        accent: isDark ? AppColors.tabConverterDark : AppColors.tabConverterLight,
      ),
      _NavTabSpec(
        label: AppStrings.get(lang, 'navChanges'),
        icon: Icons.balance_outlined,
        selectedIcon: Icons.balance_rounded,
        accent: isDark ? AppColors.tabChangesDark : AppColors.tabChangesLight,
      ),
      _NavTabSpec(
        label: AppStrings.get(lang, 'navQuickBook'),
        icon: Icons.bookmark_outline_rounded,
        selectedIcon: Icons.bookmark_rounded,
        accent: isDark ? AppColors.tabQuickBookDark : AppColors.tabQuickBookLight,
      ),
      _NavTabSpec(
        label: AppStrings.get(lang, 'navSituations'),
        icon: Icons.explore_outlined,
        selectedIcon: Icons.explore_rounded,
        accent: isDark ? AppColors.tabSituationsDark : AppColors.tabSituationsLight,
      ),
    ];

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: barBg,
          border: Border(top: BorderSide(color: borderColor, width: 0.8)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
              children: List.generate(tabs.length, (index) {
                final tab = tabs[index];
                final isSelected = navigationShell.currentIndex == index;

                return Expanded(
                  child: Semantics(
                    button: true,
                    selected: isSelected,
                    label: tab.label,
                    child: InkWell(
                      onTap: () {
                        navigationShell.goBranch(
                          index,
                          initialLocation: isSelected,
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedContainer(
                              duration: animDuration,
                              curve: Curves.easeOutCubic,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? tab.accent.withValues(alpha: isDark ? 0.22 : 0.13)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                isSelected ? tab.selectedIcon : tab.icon,
                                size: 22,
                                color: isSelected
                                    ? tab.accent
                                    : tab.accent.withValues(alpha: isDark ? 0.72 : 0.65),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  tab.label,
                                  maxLines: 1,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontSize: 11,
                                    fontWeight:
                                        isSelected ? FontWeight.w700 : FontWeight.w500,
                                    color: isSelected ? tab.accent : unselectedLabel,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTabSpec {
  const _NavTabSpec({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.accent,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Color accent;
}
