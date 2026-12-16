import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_tokens.dart';
import '../../data/providers/app_providers.dart';
import 'motion_kit.dart';

/// Persistent 4-tab shell with RPP-inspired pill-indicator bottom navigation bar
/// and top-left hamburger navigation drawer adapted to ChittorTech's navy & gold theme.
class AppShellScaffold extends ConsumerWidget {
  const AppShellScaffold({
    super.key,
    required this.navigationShell,
  });

  static final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  static void openDrawer() {
    scaffoldKey.currentState?.openDrawer();
  }

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final navDuration = MotionKit.dur(context, const Duration(milliseconds: 240));
    final clampedScaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);

    final tabs = [
      _NavTabSpec(
        label: AppStrings.get(lang, 'navHome'),
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_rounded,
      ),
      _NavTabSpec(
        label: AppStrings.get(lang, 'navConverter'),
        icon: Icons.swap_horiz_rounded,
        selectedIcon: Icons.swap_horiz_rounded,
      ),
      _NavTabSpec(
        label: AppStrings.get(lang, 'navChanges'),
        icon: Icons.balance_outlined,
        selectedIcon: Icons.balance_rounded,
      ),
      _NavTabSpec(
        label: AppStrings.get(lang, 'navSituations'),
        icon: Icons.explore_outlined,
        selectedIcon: Icons.explore_rounded,
      ),
    ];

    final currentIdx = navigationShell.currentIndex.clamp(0, tabs.length - 1);

    return Scaffold(
      key: scaffoldKey,
      drawer: _ChittorTechDrawer(
        currentIndex: currentIdx,
        lang: lang,
        onSelectBranch: (idx, {String? actFilter}) {
          Navigator.of(context).pop();
          if (idx == 1) {
            ref.read(converterActFilterProvider.notifier).state = actFilter;
          }
          navigationShell.goBranch(idx, initialLocation: currentIdx == idx);
        },
        onOpenSettings: () {
          Navigator.of(context).pop();
          context.push('/settings');
        },
        onOpenRoute: (route) {
          Navigator.of(context).pop();
          context.push(route);
        },
      ),
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: tokens.surface,
          border: Border(top: BorderSide(color: tokens.border, width: 1.0)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0D0B1F4B),
              blurRadius: 8,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 68),
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: clampedScaler),
              child: Row(
                children: List.generate(tabs.length, (index) {
                  final tab = tabs[index];
                  final isSelected = currentIdx == index;
                  final fg = isSelected ? tokens.navy : tokens.textMuted;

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
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedContainer(
                                duration: navDuration,
                                curve: MotionKit.easeOutCubic,
                                width: 62,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? tokens.navy.withValues(alpha: 0.12)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Center(
                                  child: Icon(
                                    isSelected ? tab.selectedIcon : tab.icon,
                                    size: 23,
                                    color: fg,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                tab.label,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontSize: 12,
                                  color: fg,
                                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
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
      ),
    );
  }
}

class _ChittorTechDrawer extends ConsumerWidget {
  const _ChittorTechDrawer({
    required this.currentIndex,
    required this.lang,
    required this.onSelectBranch,
    required this.onOpenSettings,
    required this.onOpenRoute,
  });

  final int currentIndex;
  final AppLanguage lang;
  final void Function(int index, {String? actFilter}) onSelectBranch;
  final VoidCallback onOpenSettings;
  final ValueChanged<String> onOpenRoute;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final actFilter = ref.watch(converterActFilterProvider);
    final datasetInfo = ref.watch(datasetInfoProvider).valueOrNull;

    final ipcCount = datasetInfo != null && datasetInfo.ipcCount > 0
        ? '${datasetInfo.ipcCount}'
        : '574';
    final bnsCount = datasetInfo != null && datasetInfo.bnsNumberedCount > 0
        ? '${datasetInfo.bnsNumberedCount}'
        : '358';
    final totalCount = datasetInfo?.totalSections ?? 942;

    final items = [
      _DrawerMenuItem(
        icon: Icons.home_outlined,
        label: AppStrings.get(lang, 'navHome'),
        selected: currentIndex == 0,
        onTap: () => onSelectBranch(0),
      ),
      _DrawerMenuItem(
        icon: Icons.menu_book_outlined,
        label: '${AppStrings.get(lang, 'tileIpcSections')} ($ipcCount)',
        selected: currentIndex == 1 && actFilter == 'IPC_1860',
        onTap: () => onSelectBranch(1, actFilter: 'IPC_1860'),
      ),
      _DrawerMenuItem(
        icon: Icons.auto_stories_outlined,
        label: '${AppStrings.get(lang, 'tileBnsSections')} ($bnsCount)',
        selected: currentIndex == 1 && actFilter == 'BNS_2023',
        onTap: () => onSelectBranch(1, actFilter: 'BNS_2023'),
      ),
      _DrawerMenuItem(
        icon: Icons.swap_horiz_rounded,
        label: AppStrings.get(lang, 'featureConverterTitle'),
        selected: currentIndex == 1 && actFilter == null,
        onTap: () => onSelectBranch(1, actFilter: null),
      ),
      _DrawerMenuItem(
        icon: Icons.balance_outlined,
        label: AppStrings.get(lang, 'featureChangedTitle'),
        selected: currentIndex == 2,
        onTap: () => onSelectBranch(2),
      ),
      _DrawerMenuItem(
        icon: Icons.explore_outlined,
        label: AppStrings.get(lang, 'featureSituationTitle'),
        selected: currentIndex == 3,
        onTap: () => onSelectBranch(3),
      ),
    ];

    final supportItems = [
      _DrawerMenuItem(
        icon: Icons.business_outlined,
        label: AppStrings.get(lang, 'aboutDeveloperTitle'),
        subtitle: AppStrings.get(lang, 'aboutDeveloperSubtitle'),
        selected: false,
        onTap: () => onOpenRoute('/about-developer'),
      ),
      _DrawerMenuItem(
        icon: Icons.feedback_outlined,
        label: AppStrings.get(lang, 'feedbackTitle'),
        subtitle: AppStrings.get(lang, 'feedbackSubtitle'),
        selected: false,
        onTap: () => onOpenRoute('/feedback'),
      ),
      _DrawerMenuItem(
        icon: Icons.settings_outlined,
        label: AppStrings.get(lang, 'settingsTitle'),
        selected: false,
        onTap: onOpenSettings,
      ),
    ];

    return Drawer(
      backgroundColor: tokens.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(16)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Clean white header inspired by RPP Akhand Bharat
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      AppConstants.officialLogoAsset,
                      width: 72,
                      height: 72,
                      fit: BoxFit.contain,
                      semanticLabel: AppConstants.appName,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    AppStrings.get(lang, 'appTitle'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: tokens.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppStrings.get(lang, 'statutoryTagline'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: tokens.gold,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Divider(color: tokens.border, height: 1),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  ...items.expand(
                    (item) => [
                      _DrawerTile(item: item),
                      Divider(color: tokens.border, height: 1),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
                    child: Text(
                      AppStrings.get(lang, 'aboutAndSupport'),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: tokens.gold,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ),
                  Divider(color: tokens.border, height: 1),
                  ...supportItems.expand(
                    (item) => [
                      _DrawerTile(item: item),
                      Divider(color: tokens.border, height: 1),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  const _DrawerTile({required this.item});

  final _DrawerMenuItem item;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    return Material(
      color: item.selected ? tokens.navy.withValues(alpha: 0.06) : Colors.transparent,
      child: InkWell(
        onTap: item.onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget + 6,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
            child: Row(
              children: [
                Icon(item.icon, size: 22, color: tokens.navy),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item.label,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: item.selected ? tokens.navy : tokens.text,
                          fontWeight: item.selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                      if (item.subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          item.subtitle!,
                          style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, size: 20, color: tokens.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DrawerMenuItem {
  const _DrawerMenuItem({
    required this.icon,
    required this.label,
    this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;
}

class _NavTabSpec {
  const _NavTabSpec({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
