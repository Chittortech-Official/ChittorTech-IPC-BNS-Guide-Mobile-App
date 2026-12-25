import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_tokens.dart';
import '../../data/providers/app_providers.dart';
import 'motion_kit.dart';

/// Persistent 3-tab shell with RPP-inspired pill-indicator bottom navigation bar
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

    final isDark = theme.brightness == Brightness.dark;
    final activeAccent = isDark ? const Color(0xFFFBBF24) : tokens.navy;
    final tabs = [
      _NavTabSpec(
        label: lang == AppLanguage.hi ? 'घटना खोज' : 'Incident',
        icon: Icons.manage_search_outlined,
        selectedIcon: Icons.manage_search_rounded,
        accent: activeAccent,
      ),
      _NavTabSpec(
        label: AppStrings.get(lang, 'navConverter'),
        icon: Icons.swap_horiz_rounded,
        selectedIcon: Icons.swap_horiz_rounded,
        accent: activeAccent,
      ),
      _NavTabSpec(
        label: AppStrings.get(lang, 'navChanges'),
        icon: Icons.balance_outlined,
        selectedIcon: Icons.balance_rounded,
        accent: activeAccent,
      ),
      _NavTabSpec(
        label: lang == AppLanguage.hi ? 'सहेजी गई' : 'Saved',
        icon: Icons.bookmark_border_rounded,
        selectedIcon: Icons.bookmark_rounded,
        accent: activeAccent,
      ),
    ];

    final currentIdx = navigationShell.currentIndex.clamp(0, tabs.length - 1);

    return Scaffold(
      key: scaffoldKey,
      drawer: _ChittorTechDrawer(
        lang: lang,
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
                  final fg = isSelected
                      ? tab.accent
                      : const Color(0xFF64748B);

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
                                      ? tab.accent.withValues(alpha: isDark ? 0.22 : 0.12)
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

class _ChittorTechDrawer extends StatelessWidget {
  const _ChittorTechDrawer({
    required this.lang,
    required this.onOpenSettings,
    required this.onOpenRoute,
  });

  final AppLanguage lang;
  final VoidCallback onOpenSettings;
  final ValueChanged<String> onOpenRoute;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);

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
        icon: Icons.menu_book_outlined,
        label: AppStrings.get(lang, 'howToUseTitle'),
        subtitle: AppStrings.get(lang, 'howToUseSubtitle'),
        selected: false,
        onTap: () => onOpenRoute('/user-guide'),
      ),
      _DrawerMenuItem(
        icon: Icons.workspace_premium_outlined,
        label: lang == AppLanguage.hi
            ? 'समर्पण एवं आभार'
            : 'Guidance & Acknowledgement',
        selected: false,
        onTap: () => onOpenRoute('/guidance-acknowledgements'),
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
    required this.accent,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Color accent;
}


class LanguageSwitcherAction extends ConsumerWidget {
  const LanguageSwitcherAction({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final isHi = lang == AppLanguage.hi;
    final tokens = context.tokens;

    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Semantics(
        button: true,
        label: isHi ? 'Switch language to English' : 'भाषा हिंदी में बदलें',
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            final next = isHi ? AppLanguage.en : AppLanguage.hi;
            setAppLanguage(ref, next);
          },
          child: Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tokens.gold.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: tokens.gold.withValues(alpha: 0.7)),
            ),
            child: Text(
              isHi ? 'H' : 'E',
              style: TextStyle(
                color: tokens.gold,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
