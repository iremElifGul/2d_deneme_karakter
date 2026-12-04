import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/save/save_service.dart';
import '../../core/theme/app_theme.dart';
import '../../models/layer_type.dart';
import '../../models/player_character.dart';
import '../../shared/widgets/character_view.dart';
import '../../shared/widgets/color_palette_picker.dart';
import '../../shared/widgets/item_thumbnail.dart';

class WardrobeScreen extends ConsumerStatefulWidget {
  const WardrobeScreen({super.key});

  @override
  ConsumerState<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends ConsumerState<WardrobeScreen> {
  late PlayerCharacter _draft;
  LayerType _activeLayer = LayerType.dress;
  double _pulse = 1.0;

  static const _wardrobeSlots = [
    (LayerType.dress, 'dress_base', 'Elbise'),
    (LayerType.top, 'top_base', 'Bluz'),
    (LayerType.bottom, 'bottom_base', 'Etek'),
    (LayerType.shoes, 'shoes_base', 'Ayakkabı'),
    (LayerType.accessory, 'accessory_base', 'Aksesuar'),
    (LayerType.makeup, 'makeup_base', 'Makyaj'),
  ];

  @override
  void initState() {
    super.initState();
    _draft = ref.read(gameStateProvider).player;
  }

  void _bump() {
    setState(() => _pulse = 1.03);
    Future.delayed(const Duration(milliseconds: 160), () {
      if (mounted) setState(() => _pulse = 1.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final catalogAsync = ref.watch(itemCatalogProvider);

    return Scaffold(
      backgroundColor: AppColors.parchment,
      appBar: AppBar(
        title: const Text('Gardırop'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop() ? context.pop() : context.go('/menu'),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              ref.read(gameStateProvider.notifier).savePlayerCharacter(_draft);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Görünüm kaydedildi!'),
                  backgroundColor: AppColors.emeraldSuccess,
                ),
              );
            },
            icon: const Icon(Icons.save_outlined, color: AppColors.antiqueGoldLight),
            label: const Text(
              'Kaydet',
              style: TextStyle(color: AppColors.antiqueGoldLight),
            ),
          ),
        ],
      ),
      body: catalogAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (catalog) {
          return Column(
            children: [
              Expanded(
                flex: 58,
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(0, -0.1),
                      radius: 0.9,
                      colors: [AppColors.parchment, AppColors.parchmentDark],
                    ),
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: CharacterView(
                        character: _draft,
                        catalog: catalog,
                        highlightPulse: _pulse,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 42,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.94),
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(22)),
                    border: Border(
                      top: BorderSide(
                        color: AppColors.antiqueGold.withValues(alpha: 0.7),
                        width: 1.5,
                      ),
                    ),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 86,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          itemCount: _wardrobeSlots.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (_, idx) {
                            final (layer, itemId, label) = _wardrobeSlots[idx];
                            final equipped = _draft.selections.containsKey(layer);
                            final active = _activeLayer == layer;
                            final item = catalog[itemId];
                            final tint = _draft.selections[layer]?.color ??
                                AppColors.velvetBurgundy;

                            return GestureDetector(
                              onTap: () {
                                final next = Map<LayerType, ItemSelection>.from(
                                  _draft.selections,
                                );
                                if (equipped && active) {
                                  next.remove(layer);
                                } else {
                                  if (layer == LayerType.dress) {
                                    next.remove(LayerType.top);
                                    next.remove(LayerType.bottom);
                                  } else if (layer == LayerType.top ||
                                      layer == LayerType.bottom) {
                                    next.remove(LayerType.dress);
                                  }
                                  next[layer] = ItemSelection(
                                    itemId: itemId,
                                    color: next[layer]?.color ?? tint,
                                  );
                                }
                                setState(() {
                                  _activeLayer = layer;
                                  _draft = _draft.copyWith(selections: next);
                                });
                                _bump();
                              },
                              child: Container(
                                width: 80,
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: equipped
                                      ? AppColors.velvetBurgundy
                                          .withValues(alpha: 0.1)
                                      : AppColors.parchment,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: active
                                        ? AppColors.velvetBurgundy
                                        : AppColors.antiqueGold
                                            .withValues(alpha: 0.5),
                                    width: active ? 2.2 : 1.1,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Expanded(
                                      child: item == null
                                          ? const Icon(Icons.checkroom)
                                          : LayerThumbnail(
                                              layer: layer,
                                              assetPath: item.assetPath,
                                              tintColor: tint,
                                            ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      label,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      ColorSwatchRow(
                        colors:
                            AtelierPalettes.fabrics.map((e) => e.color).toList(),
                        selectedColor: _draft.selections[_activeLayer]?.color,
                        onColorSelected: (c) {
                          final slot = _wardrobeSlots
                              .firstWhere((e) => e.$1 == _activeLayer);
                          final next = Map<LayerType, ItemSelection>.from(
                            _draft.selections,
                          );
                          if (_activeLayer == LayerType.dress) {
                            next.remove(LayerType.top);
                            next.remove(LayerType.bottom);
                          } else if (_activeLayer == LayerType.top ||
                              _activeLayer == LayerType.bottom) {
                            next.remove(LayerType.dress);
                          }
                          next[_activeLayer] =
                              ItemSelection(itemId: slot.$2, color: c);
                          setState(() => _draft = _draft.copyWith(selections: next));
                          _bump();
                        },
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              ref
                                  .read(gameStateProvider.notifier)
                                  .savePlayerCharacter(_draft);
                              context.pop();
                            },
                            icon: const Icon(Icons.check),
                            label: const Text('Görünümü Kaydet'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
