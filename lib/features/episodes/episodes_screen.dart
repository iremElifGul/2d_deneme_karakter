import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/save/save_service.dart';
import '../../core/theme/app_theme.dart';

class EpisodesScreen extends ConsumerWidget {
  const EpisodesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chaptersAsync = ref.watch(chapterListProvider);
    final save = ref.watch(gameStateProvider);

    return Scaffold(
      backgroundColor: AppColors.parchment,
      appBar: AppBar(
        title: const Text('Bölümler'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop() ? context.pop() : context.go('/menu'),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Chip(
              backgroundColor: AppColors.velvetBurgundy,
              side: const BorderSide(color: AppColors.antiqueGold),
              avatar: const Icon(
                Icons.vpn_key,
                size: 15,
                color: AppColors.antiqueGoldLight,
              ),
              label: Text(
                '${save.keys}/${save.maxKeys}',
                style: const TextStyle(color: AppColors.parchment, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
      body: chaptersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (chapters) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ...chapters.map((ch) {
                final completed = save.completedChapters.contains(ch.id);
                return Card(
                  clipBehavior: Clip.antiAlias,
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 150,
                        width: double.infinity,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(ch.coverBackground, fit: BoxFit.cover),
                            Container(
                              color: AppColors.midnightNavy.withValues(alpha: 0.45),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    'BÖLÜM ${ch.number}',
                                    style: const TextStyle(
                                      color: AppColors.antiqueGoldLight,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.4,
                                    ),
                                  ),
                                  Text(
                                    ch.title,
                                    style: const TextStyle(
                                      fontFamily: 'Georgia',
                                      color: AppColors.parchment,
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    ch.subtitle,
                                    style: TextStyle(
                                      color: AppColors.parchment
                                          .withValues(alpha: 0.85),
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (completed)
                              const Positioned(
                                top: 10,
                                right: 10,
                                child: Chip(
                                  backgroundColor: AppColors.emeraldSuccess,
                                  label: Text(
                                    'Tamamlandı',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ch.synopsis,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.mutedInk,
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  if (!completed && save.activeChapterId != ch.id) {
                                    final ok = ref
                                        .read(gameStateProvider.notifier)
                                        .spendKey(ch.keyCost);
                                    if (!ok) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Anahtarın tükendi! Kısa süre içinde yenilenecek.',
                                          ),
                                        ),
                                      );
                                      return;
                                    }
                                  } else if (completed) {
                                    ref
                                        .read(gameStateProvider.notifier)
                                        .clearActiveStory();
                                  }
                                  context.push('/story/${ch.id}');
                                },
                                icon: Icon(
                                  completed ? Icons.replay : Icons.play_arrow,
                                ),
                                label: Text(
                                  completed
                                      ? 'Tekrar Oyna'
                                      : 'Oyna (${ch.keyCost} Anahtar)',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
              // Upcoming chapters teaser
              const _UpcomingChapterCard(
                number: 2,
                title: 'Sahne Işığı',
                synopsis:
                    'Sahne korkusu olan genç şarkıcı ve karşıdaki kafede çalan Deniz ile ilk sır.',
              ),
              const _UpcomingChapterCard(
                number: 3,
                title: 'Son Mülakat',
                synopsis:
                    'Hayatını tek bir iş görüşmesine bağlayan genç ve Lale\'nin gizemli fotoğrafı.',
              ),
            ],
          );
        },
      ),
    );
  }
}

class _UpcomingChapterCard extends StatelessWidget {
  const _UpcomingChapterCard({
    required this.number,
    required this.title,
    required this.synopsis,
  });

  final int number;
  final String title;
  final String synopsis;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.parchmentDark.withValues(alpha: 0.7),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const Icon(Icons.lock_clock, color: AppColors.mutedInk),
        title: Text(
          'Bölüm $number: $title',
          style: const TextStyle(
            fontFamily: 'Georgia',
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(synopsis, style: const TextStyle(fontSize: 12)),
        trailing: const Text(
          'Yakında',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: AppColors.velvetBurgundy,
          ),
        ),
      ),
    );
  }
}
