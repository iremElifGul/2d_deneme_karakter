import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/save/save_service.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/character_view.dart';

class MainMenuScreen extends ConsumerWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final save = ref.watch(gameStateProvider);
    final catalogAsync = ref.watch(itemCatalogProvider);

    return Scaffold(
      backgroundColor: AppColors.midnightNavy,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/backgrounds/atolye_13.webp',
            fit: BoxFit.cover,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.midnightNavy.withValues(alpha: 0.72),
                  AppColors.midnightNavy.withValues(alpha: 0.45),
                  AppColors.midnightNavy.withValues(alpha: 0.92),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: Column(
                children: [
                  // Economy bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _EconomyBadge(
                        icon: Icons.diamond_outlined,
                        value: '${save.gems}',
                        label: 'Elmas',
                      ),
                      _EconomyBadge(
                        icon: Icons.vpn_key_outlined,
                        value: '${save.keys}/${save.maxKeys}',
                        label: 'Anahtar',
                      ),
                      _EconomyBadge(
                        icon: Icons.texture,
                        value: '${save.fabrics}',
                        label: 'Kumaş',
                      ),
                      _EconomyBadge(
                        icon: Icons.workspace_premium_outlined,
                        value: '${save.reputation}',
                        label: 'İtibar',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Title
                  const Text(
                    'DİKİŞ PAYI',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 3.2,
                      color: AppColors.antiqueGoldLight,
                    ),
                  ),
                  Text(
                    'Atölye 13 • ${save.player.name.isEmpty ? "Alya" : save.player.name}',
                    style: TextStyle(
                      color: AppColors.parchment.withValues(alpha: 0.85),
                      fontSize: 13,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Player full-body preview
                  Expanded(
                    child: catalogAsync.when(
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (_, __) => const SizedBox.shrink(),
                      data: (catalog) => Center(
                        child: CharacterView(
                          character: save.player,
                          catalog: catalog,
                        ),
                      ),
                    ),
                  ),

                  // Primary Play CTA
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => context.push('/story/chapter_01'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        backgroundColor: AppColors.velvetBurgundy,
                      ),
                      icon: const Icon(Icons.auto_stories),
                      label: Text(
                        save.activeChapterId != null
                            ? 'Hikayeye Devam Et'
                            : 'Bölüm 1: Kaçak Gelin\'i Oyna',
                        style: const TextStyle(fontSize: 15),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Feature navigation grid
                  Row(
                    children: [
                      Expanded(
                        child: _MenuTile(
                          icon: Icons.storefront_outlined,
                          label: 'Atölye 13',
                          onTap: () => context.push('/atelier'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MenuTile(
                          icon: Icons.checkroom_outlined,
                          label: 'Gardırop',
                          onTap: () => context.push('/wardrobe'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MenuTile(
                          icon: Icons.menu_book_outlined,
                          label: 'Bölümler',
                          onTap: () => context.push('/episodes'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _MenuTile(
                          icon: Icons.favorite_outline,
                          label: 'İlişkiler',
                          onTap: () => context.push('/relationships'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MenuTile(
                          icon: Icons.face_retouching_natural,
                          label: 'Karakteri Düzenle',
                          onTap: () => context.push('/creator?edit=1'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EconomyBadge extends StatelessWidget {
  const _EconomyBadge({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.midnightNavy.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.antiqueGold.withValues(alpha: 0.7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.antiqueGoldLight),
          const SizedBox(width: 5),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.parchment,
              fontWeight: FontWeight.bold,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.parchment.withValues(alpha: 0.93),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.antiqueGold.withValues(alpha: 0.75),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: AppColors.velvetBurgundy, size: 22),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.charcoalInk,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
