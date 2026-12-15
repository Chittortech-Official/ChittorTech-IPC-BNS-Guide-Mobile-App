import 'package:go_router/go_router.dart';
import '../../data/models/section_correspondence.dart';
import '../../features/comparison/comparison_screen.dart';
import '../../features/comparison/notable_changes_screen.dart';
import '../../features/converter/converter_screen.dart';
import '../../features/converter/section_detail_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/quick_book/quick_book_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/situation_finder/situation_detail_screen.dart';
import '../../features/situation_finder/situation_finder_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../shared/widgets/app_shell_scaffold.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) => AppShellScaffold(
        navigationShell: navigationShell,
      ),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/converter',
              builder: (context, state) => const ConverterScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/notable-changes',
              builder: (context, state) => const NotableChangesScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/quick-book',
              builder: (context, state) => const QuickBookScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/situations',
              builder: (context, state) => const SituationFinderScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/section/:id',
      builder: (context, state) => SectionDetailScreen(
        sectionId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/comparison/:id',
      builder: (context, state) => ComparisonScreen(
        correspondenceId: state.pathParameters['id'],
        correspondence: state.extra as SectionCorrespondence?,
      ),
    ),
    GoRoute(
      path: '/situations/:id',
      builder: (context, state) => SituationDetailScreen(
        incidentId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
);
