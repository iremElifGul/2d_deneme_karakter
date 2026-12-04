import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/save/save_service.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/character_view.dart';

class RelationshipsScreen extends ConsumerWidget {
  const RelationshipsScreen({super.key});

  static const _romanceIds = ['aras', 'deniz', 'lale'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final save = ref.watch(gameStateProvider);
    final npcsAsync = ref.watch(npcCatalogProvider);
    final catalogAsync = ref.watch(itemCatalogProvider);

    return Scaffold(
      backgroundColor: AppColors.parchment,
      appBar: AppBar(
        title: const Text('İlişkiler'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop() ? context.pop() : context.go('/menu'),
        ),
      ),
      body: catalogAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (catalog) => npcsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (npcs) {
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _romanceIds.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, idx) {
                final id = _romanceIds[idx];
                final npc = npcs[id];
                if (npc == null) return const SizedBox.shrink();
                final score = save.affection[id] ?? 0;

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 82,
                          height: 128,
                          decoration: BoxDecoration(
                            color: AppColors.parchmentDark,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.antiqueGold.withValues(alpha: 0.6),
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(13),
                            child: CharacterView(
                              character: npc,
                              catalog: catalog,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                npc.name,
                                style: const TextStyle(
                                  fontFamily: 'Georgia',
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.velvetBurgundy,
                                ),
                              ),
                              if (npc.roleTitle != null)
                                Text(
                                  npc.roleTitle!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.antiqueGold,
                                  ),
                                ),
                              const SizedBox(height: 6),
                              Text(
                                npc.bio ?? '',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.mutedInk,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.favorite,
                                    size: 16,
                                    color: AppColors.velvetBurgundy,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: LinearProgressIndicator(
                                        value: (score / 100).clamp(0.0, 1.0),
                                        minHeight: 8,
                                        backgroundColor: AppColors.parchmentDark,
                                        color: AppColors.velvetBurgundy,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '$score/100',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
