import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/save/save_service.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/character_view.dart';

class AtelierScreen extends ConsumerWidget {
  const AtelierScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final save = ref.watch(gameStateProvider);
    final catalogAsync = ref.watch(itemCatalogProvider);
    final npcsAsync = ref.watch(npcCatalogProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.parchment,
        appBar: AppBar(
          title: const Text('Atölye 13'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/menu'),
          ),
          bottom: const TabBar(
            indicatorColor: AppColors.antiqueGoldLight,
            labelColor: AppColors.antiqueGoldLight,
            unselectedLabelColor: AppColors.parchmentDark,
            tabs: [
              Tab(icon: Icon(Icons.storefront_outlined), text: 'Vitrin'),
              Tab(icon: Icon(Icons.push_pin_outlined), text: 'İpucu Panosu'),
              Tab(icon: Icon(Icons.texture), text: 'Kumaş & Parça'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Client Showcase
            catalogAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (catalog) => npcsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('$e')),
                data: (npcs) {
                  if (save.clientOutcomes.isEmpty) {
                    return _EmptyPanel(
                      icon: Icons.checkroom,
                      title: 'Müşteri Vitrini Henüz Boş',
                      subtitle:
                          'Bölüm 1: Kaçak Gelin\'i tamamladığında Selin\'in hikayesi ve sonucu burada sergilenecek.',
                      ctaLabel: 'Bölüm 1\'i Oyna',
                      onCta: () => context.push('/story/chapter_01'),
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.all(16),
                    children: save.clientOutcomes.entries.map((entry) {
                      final client = npcs[entry.key];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              if (client != null)
                                SizedBox(
                                  width: 72,
                                  height: 112,
                                  child: CharacterView(
                                    character: client,
                                    catalog: catalog,
                                  ),
                                ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      client?.name ?? entry.key,
                                      style: const TextStyle(
                                        fontFamily: 'Georgia',
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.velvetBurgundy,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Sonuç: ${entry.value}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.emeraldSuccess,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      client?.bio ?? '',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: AppColors.mutedInk,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ),

            // Tab 2: Mystery Clue Board
            save.clues.isEmpty
                ? _EmptyPanel(
                    icon: Icons.search,
                    title: 'İpucu Panosu Boş',
                    subtitle:
                        'Büyükannenin kayboluşu ve sihirli boy aynasının kökenine dair ipuçları toplandıkça burada belirecek.',
                    ctaLabel: 'Hikayeye Başla',
                    onCta: () => context.push('/story/chapter_01'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: save.clues.length,
                    itemBuilder: (_, idx) {
                      final clue = save.clues[idx];
                      return Card(
                        color: AppColors.midnightNavy,
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.push_pin,
                                    color: AppColors.antiqueGoldLight,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      clue.title,
                                      style: const TextStyle(
                                        fontFamily: 'Georgia',
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.antiqueGoldLight,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                clue.description,
                                style: const TextStyle(
                                  color: AppColors.parchment,
                                  fontSize: 13.5,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

            // Tab 3: Fabrics & Unlockable Items
            catalogAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (catalog) {
                final items = catalog.values
                    .where((i) =>
                        i.category.key == 'dress' ||
                        i.category.key == 'top' ||
                        i.category.key == 'bottom' ||
                        i.category.key == 'shoes' ||
                        i.category.key == 'accessory')
                    .toList();
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: AppColors.midnightNavy,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.antiqueGold),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Text(
                            'Kumaş: ${save.fabrics}',
                            style: const TextStyle(
                              color: AppColors.antiqueGoldLight,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'İtibar: ${save.reputation}',
                            style: const TextStyle(
                              color: AppColors.parchment,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ...items.map((item) {
                      final unlocked = save.unlockedItemIds.contains(item.id);
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: SizedBox(
                            width: 44,
                            height: 44,
                            child: Image.asset(item.assetPath, fit: BoxFit.contain),
                          ),
                          title: Text(
                            item.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            item.tags.map((t) => '#${t.labelTr}').join('  '),
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: unlocked
                              ? const Chip(
                                  label: Text('Açık', style: TextStyle(fontSize: 11)),
                                  backgroundColor: AppColors.parchmentDark,
                                )
                              : ElevatedButton(
                                  onPressed: () {
                                    final ok = ref
                                        .read(gameStateProvider.notifier)
                                        .unlockItemWithFabrics(item.id, item.price);
                                    if (!ok && context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Yeterli kumaşın yok!'),
                                        ),
                                      );
                                    }
                                  },
                                  child: Text('${item.price} Kumaş'),
                                ),
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.onCta,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final VoidCallback onCta;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.antiqueGold),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Georgia',
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.mutedInk, fontSize: 13.5),
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: onCta, child: Text(ctaLabel)),
          ],
        ),
      ),
    );
  }
}
