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

final appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/converter',
      builder: (context, state) => const ConverterScreen(),
    ),
    GoRoute(
      path: '/notable-changes',
      builder: (context, state) => const NotableChangesScreen(),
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
      path: '/quick-book',
      builder: (context, state) => const QuickBookScreen(),
    ),
    GoRoute(
      path: '/situations',
      builder: (context, state) => const SituationFinderScreen(),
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
