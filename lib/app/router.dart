import 'package:go_router/go_router.dart';

import '../core/dev_flags.dart'; // DEV-UNLOCK
import '../levels/level_registry.dart';
import '../screens/ancestor_screen.dart';
import '../screens/credits_screen.dart';
import '../screens/gameplay_screen.dart';
import '../screens/main_menu_screen.dart';
import '../screens/map/map_screen.dart';
import '../screens/remix_screen.dart';
import '../screens/story_data.dart';
import '../screens/storyboard_screen.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const MainMenuScreen()),
    GoRoute(path: '/story', builder: (context, state) => const StoryboardScreen()),
    GoRoute(
      path: '/ending',
      builder: (context, state) => const StoryboardScreen(panels: endingPanels, nextRoute: '/credits?back=/levels'),
    ),
    GoRoute(
      path: '/credits',
      builder: (context, state) => CreditsScreen(backRoute: state.uri.queryParameters['back'] ?? '/'),
    ),
    GoRoute(path: '/levels', builder: (context, state) => const MapScreen()),
    GoRoute(
      path: '/ancestor/:levelId',
      builder: (context, state) => AncestorScreen(trackId: state.pathParameters['levelId']!),
    ),
    GoRoute(
      path: '/play/:levelId',
      builder: (context, state) {
        final id = state.pathParameters['levelId']!;
        // Lawan terakhir (Grandmaster) memakai layar Remix, bukan layar gameplay satu level.
        if (levelById(id)?.isRemix ?? false) {
          return RemixScreen(devSkipToResult: kDevUnlock && state.uri.queryParameters['dev'] == '1'); // DEV-UNLOCK
        }
        return GameplayScreen(levelId: id);
      },
    ),
  ],
);
