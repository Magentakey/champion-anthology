import 'package:go_router/go_router.dart';

import '../screens/gameplay_screen.dart';
import '../screens/main_menu_screen.dart';
import '../screens/map/map_screen.dart';
import '../screens/storyboard_screen.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const MainMenuScreen()),
    GoRoute(path: '/story', builder: (context, state) => const StoryboardScreen()),
    GoRoute(path: '/levels', builder: (context, state) => const MapScreen()),
    GoRoute(
      path: '/play/:levelId',
      builder: (context, state) =>
          GameplayScreen(levelId: state.pathParameters['levelId']!),
    ),
  ],
);
