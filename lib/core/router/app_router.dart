import 'package:go_router/go_router.dart';
import '../../data/models/section_correspondence.dart';
import '../../features/about/about_developer_screen.dart';
import '../../features/comparison/comparison_screen.dart';
import '../../features/comparison/notable_changes_screen.dart';
import '../../features/converter/converter_screen.dart';
import '../../features/converter/section_detail_screen.dart';
import '../../features/feedback/feedback_screen.dart';
import '../../features/gallery/heritage_gallery_screen.dart';
import '../../features/gratitude/gratitude_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/saved/saved_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/user_guide/user_guide_screen.dart';
import '../../shared/widgets/app_shell_scaffold.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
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
              path: '/saved',
              builder: (context, state) => const SavedScreen(),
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
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/about-developer',
      builder: (context, state) => const AboutDeveloperScreen(),
    ),
    GoRoute(
      path: '/feedback',
      builder: (context, state) => const FeedbackScreen(),
    ),
    GoRoute(
      path: '/user-guide',
      builder: (context, state) => const UserGuideScreen(),
    ),
    GoRoute(
      path: '/gratitude',
      builder: (context, state) => const GratitudeScreen(),
    ),
    GoRoute(
      path: '/guidance-acknowledgements',
      builder: (context, state) => const GratitudeScreen(),
    ),
    GoRoute(
      path: '/gallery',
      builder: (context, state) => const HeritageGalleryScreen(),
    ),
  ],
);
