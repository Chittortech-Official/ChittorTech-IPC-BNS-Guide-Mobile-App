import 'package:flutter/material.dart';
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

    final activeAccent = tokens.forest;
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
          boxShadow: [
            BoxShadow(
              color: tokens.navy.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, -2),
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
                  final fg = isSelected ? tab.accent : tokens.textMuted;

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
                                      ? tokens.forestBg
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
        label: lang == AppLanguage.hi ? 'आभार' : 'Gratitude',
        subtitle: lang == AppLanguage.hi
            ? 'चित्तौड़गढ़ पुलिस के प्रति सम्मान'
            : 'Acknowledging Chittorgarh Police',
        selected: false,
        onTap: () => onOpenRoute('/gratitude'),
      ),
      _DrawerMenuItem(
        icon: Icons.account_balance_outlined,
        label: lang == AppLanguage.hi ? 'चित्र दीर्घा' : 'Gallery',
        subtitle: lang == AppLanguage.hi
            ? 'भारतीय विधिक एवं संवैधानिक विरासत'
            : 'Indian Legal & Constitutional Heritage',
        selected: false,
        onTap: () => onOpenRoute('/gallery'),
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
            // Clean heritage drawer header with ChittorTech logo & ivory frame
            Container(
              width: double.infinity,
              color: tokens.bg,
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: tokens.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: tokens.borderStrong),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        AppConstants.officialLogoAsset,
                        width: 64,
                        height: 64,
                        fit: BoxFit.contain,
                        semanticLabel: AppConstants.appName,
                      ),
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
                      color: tokens.goldText,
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
                        color: tokens.goldText,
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
      color: item.selected ? tokens.forestBg : Colors.transparent,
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
                Icon(
                  item.icon,
                  size: 22,
                  color: item.selected ? tokens.forest : tokens.navy,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item.label,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: item.selected ? tokens.forest : tokens.text,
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
    final theme = Theme.of(context);
    final isNarrow = MediaQuery.sizeOf(context).width < 360;

    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Semantics(
        button: true,
        label: isHi ? 'Switch language to English' : 'भाषा हिंदी में बदलें',
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            final next = isHi ? AppLanguage.en : AppLanguage.hi;
            setAppLanguage(ref, next);
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: 36,
              minWidth: 44,
            ),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: isNarrow ? 9 : 11,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: tokens.navy2,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: tokens.gold.withValues(alpha: 0.72),
                  width: 1.0,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.translate_rounded,
                    size: 14,
                    color: tokens.gold,
                  ),
                  const SizedBox(width: 5),
                  if (isNarrow)
                    Text(
                      isHi ? 'Eng' : 'हिंदी',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    )
                  else
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'हिंदी',
                            style: TextStyle(
                              color: isHi
                                  ? tokens.gold
                                  : Colors.white.withValues(alpha: 0.8),
                              fontWeight:
                                  isHi ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                          TextSpan(
                            text: ' / ',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.45),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          TextSpan(
                            text: 'Eng',
                            style: TextStyle(
                              color: !isHi
                                  ? tokens.gold
                                  : Colors.white.withValues(alpha: 0.8),
                              fontWeight:
                                  !isHi ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontSize: 12.5,
                        height: 1.25,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
