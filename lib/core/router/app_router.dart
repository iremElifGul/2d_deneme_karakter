import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/atelier/atelier_screen.dart';
import '../../features/atelier/main_menu_screen.dart';
import '../../features/character_creator/character_creator_screen.dart';
import '../../features/episodes/episodes_screen.dart';
import '../../features/episodes/relationships_screen.dart';
import '../../features/story/story_screen.dart';
import '../../features/wardrobe/wardrobe_screen.dart';
import '../save/save_service.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final hasCreated = ref.read(gameStateProvider).hasCreatedCharacter;

  return GoRouter(
    initialLocation: hasCreated ? '/menu' : '/creator',
    routes: [
      GoRoute(
        path: '/creator',
        builder: (context, state) {
          final isEdit = state.uri.queryParameters['edit'] == '1';
          return CharacterCreatorScreen(isEditingExisting: isEdit);
        },
      ),
      GoRoute(
        path: '/menu',
        builder: (context, state) => const MainMenuScreen(),
      ),
      GoRoute(
        path: '/atelier',
        builder: (context, state) => const AtelierScreen(),
      ),
      GoRoute(
        path: '/wardrobe',
        builder: (context, state) => const WardrobeScreen(),
      ),
      GoRoute(
        path: '/episodes',
        builder: (context, state) => const EpisodesScreen(),
      ),
      GoRoute(
        path: '/relationships',
        builder: (context, state) => const RelationshipsScreen(),
      ),
      GoRoute(
        path: '/story/:chapterId',
        builder: (context, state) {
          final chapterId = state.pathParameters['chapterId'] ?? 'chapter_01';
          return StoryScreen(chapterId: chapterId);
        },
      ),
    ],
  );
});
