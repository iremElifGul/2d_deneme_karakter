import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/save/save_service.dart';
import '../../core/theme/app_theme.dart';
import '../../models/appearance_item.dart';
import '../../models/layer_type.dart';
import '../../models/player_character.dart';
import '../../shared/widgets/character_view.dart';
import '../../shared/widgets/color_palette_picker.dart';
import '../../shared/widgets/item_thumbnail.dart';

enum _CreatorCategory {
  skin('Ten', Icons.palette_outlined, false),
  face('Yüz', Icons.face_retouching_natural, true),
  eyes('Gözler', Icons.visibility_outlined, true),
  eyebrows('Kaşlar', Icons.remove_red_eye_outlined, true),
  nose('Burun', Icons.face_outlined, true),
  lips('Dudak', Icons.favorite_border, true),
  hair('Saç', Icons.auto_awesome, false),
  makeup('Makyaj', Icons.brush_outlined, true),
  outfit('Kıyafet', Icons.checkroom_outlined, false);

  const _CreatorCategory(this.label, this.icon, this.zoomToFace);
  final String label;
  final IconData icon;
  final bool zoomToFace;
}

class CharacterCreatorScreen extends ConsumerStatefulWidget {
  const CharacterCreatorScreen({super.key, this.isEditingExisting = false});

  final bool isEditingExisting;

  @override
  ConsumerState<CharacterCreatorScreen> createState() =>
      _CharacterCreatorScreenState();
}

class _CharacterCreatorScreenState extends ConsumerState<CharacterCreatorScreen>
    with SingleTickerProviderStateMixin {
  late PlayerCharacter _character;
  final List<PlayerCharacter> _undoStack = [];
  final List<PlayerCharacter> _redoStack = [];
  final TextEditingController _nameController = TextEditingController();
  final TransformationController _transformController = TransformationController();

  _CreatorCategory _selectedCategory = _CreatorCategory.skin;
  LayerType _activeOutfitLayer = LayerType.dress;
  Expression _previewExpression = Expression.neutral;
  double _pulse = 1.0;
  bool _precached = false;

  @override
  void initState() {
    super.initState();
    final saved = ref.read(gameStateProvider);
    _character = saved.hasCreatedCharacter
        ? saved.player
        : PlayerCharacter.neutralBase();
    _nameController.text = _character.name;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _transformController.dispose();
    super.dispose();
  }

  void _triggerPulse() {
    setState(() => _pulse = 1.03);
    Future.delayed(const Duration(milliseconds: 170), () {
      if (mounted) setState(() => _pulse = 1.0);
    });
  }

  void _updateCharacter(PlayerCharacter next) {
    _undoStack.add(_character);
    if (_undoStack.length > 40) _undoStack.removeAt(0);
    _redoStack.clear();
    setState(() => _character = next);
    _triggerPulse();
  }

  void _undo() {
    if (_undoStack.isEmpty) return;
    _redoStack.add(_character);
    setState(() => _character = _undoStack.removeLast());
    _triggerPulse();
  }

  void _redo() {
    if (_redoStack.isEmpty) return;
    _undoStack.add(_character);
    setState(() => _character = _redoStack.removeLast());
    _triggerPulse();
  }

  void _setCategory(_CreatorCategory category) {
    setState(() => _selectedCategory = category);
    _animateZoom(category.zoomToFace);
  }

  void _animateZoom(bool toFace) {
    if (toFace) {
      // Smoothly frame the upper head/face region
      _transformController.value = Matrix4.identity()
        ..translateByDouble(-115.0, -28.0, 0.0, 1.0)
        ..scaleByDouble(2.15, 2.15, 1.0, 1.0);
    } else {
      _transformController.value = Matrix4.identity();
    }
  }

  void _randomize(Map<String, AppearanceItem> catalog) {
    final rng = Random();
    final skin = AtelierPalettes.skin[rng.nextInt(AtelierPalettes.skin.length)];
    final hairColor = AtelierPalettes.hair[rng.nextInt(AtelierPalettes.hair.length)];
    final eyeColor = AtelierPalettes.eyes[rng.nextInt(AtelierPalettes.eyes.length)];
    final lipColor = AtelierPalettes.lips[rng.nextInt(AtelierPalettes.lips.length)];
    final makeupColor =
        AtelierPalettes.makeup[rng.nextInt(AtelierPalettes.makeup.length)];
    final fabric1 =
        AtelierPalettes.fabrics[rng.nextInt(AtelierPalettes.fabrics.length)].color;
    final fabric2 =
        AtelierPalettes.fabrics[rng.nextInt(AtelierPalettes.fabrics.length)].color;
    final shoeColor =
        AtelierPalettes.fabrics[rng.nextInt(AtelierPalettes.fabrics.length)].color;

    final useDress = rng.nextBool();
    final selections = <LayerType, ItemSelection>{
      LayerType.body: const ItemSelection(itemId: 'body_base'),
      LayerType.underwear: const ItemSelection(itemId: 'underwear_base'),
      LayerType.faceShape: const ItemSelection(itemId: 'face_base'),
      LayerType.eyes: ItemSelection(itemId: 'eyes_base', color: eyeColor),
      LayerType.eyebrows: ItemSelection(itemId: 'eyebrows_base', color: hairColor),
      LayerType.nose: const ItemSelection(itemId: 'nose_base'),
      LayerType.lips: ItemSelection(itemId: 'lips_base', color: lipColor),
      LayerType.makeup: ItemSelection(itemId: 'makeup_base', color: makeupColor),
      LayerType.hairBack: ItemSelection(itemId: 'hair_back_base', color: hairColor),
      LayerType.hairFront: ItemSelection(itemId: 'hair_base', color: hairColor),
      LayerType.shoes: ItemSelection(itemId: 'shoes_base', color: shoeColor),
    };

    if (useDress) {
      selections[LayerType.dress] =
          ItemSelection(itemId: 'dress_base', color: fabric1);
    } else {
      selections[LayerType.top] = ItemSelection(itemId: 'top_base', color: fabric1);
      selections[LayerType.bottom] =
          ItemSelection(itemId: 'bottom_base', color: fabric2);
    }

    if (rng.nextBool()) {
      selections[LayerType.accessory] = const ItemSelection(
        itemId: 'accessory_base',
        color: Color(0xFFE6C98C),
      );
    }

    _updateCharacter(
      _character.copyWith(skinColor: skin, selections: selections),
    );
  }

  void _finish() {
    final name = _nameController.text.trim().isEmpty
        ? 'Alya'
        : _nameController.text.trim();
    final finalChar = _character.copyWith(name: name, expression: Expression.neutral);
    ref
        .read(gameStateProvider.notifier)
        .savePlayerCharacter(finalChar, markCreated: true);

    if (widget.isEditingExisting) {
      context.pop();
    } else {
      context.go('/menu');
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalogAsync = ref.watch(itemCatalogProvider);

    return Scaffold(
      backgroundColor: AppColors.parchment,
      appBar: AppBar(
        title: const Text('Karakterini Yarat'),
        leading: widget.isEditingExisting
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(),
              )
            : null,
        actions: [
          IconButton(
            tooltip: 'Geri Al',
            color: AppColors.parchment,
            disabledColor: AppColors.parchment.withValues(alpha: 0.35),
            onPressed: _undoStack.isEmpty ? null : _undo,
            icon: const Icon(Icons.undo),
          ),
          IconButton(
            tooltip: 'İleri Al',
            color: AppColors.parchment,
            disabledColor: AppColors.parchment.withValues(alpha: 0.35),
            onPressed: _redoStack.isEmpty ? null : _redo,
            icon: const Icon(Icons.redo),
          ),
          catalogAsync.maybeWhen(
            data: (catalog) => IconButton(
              tooltip: 'Rastgele',
              color: AppColors.antiqueGoldLight,
              onPressed: () => _randomize(catalog),
              icon: const Icon(Icons.casino_outlined),
            ),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: catalogAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Katalog yüklenemedi: $e')),
        data: (catalog) {
          if (!_precached) {
            _precached = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) precacheCharacterAssets(context, catalog);
            });
          }

          return Column(
            children: [
              // Upper: Character preview with pinch-zoom + expression strip
              Expanded(
                flex: 52,
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: const Alignment(0, -0.2),
                          radius: 0.95,
                          colors: [
                            AppColors.parchment,
                            AppColors.parchmentDark,
                            AppColors.antiqueGold.withValues(alpha: 0.25),
                          ],
                        ),
                      ),
                      child: InteractiveViewer(
                        transformationController: _transformController,
                        minScale: 0.9,
                        maxScale: 3.0,
                        boundaryMargin: const EdgeInsets.all(60),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: CharacterView(
                              character: _character,
                              catalog: catalog,
                              expression: _previewExpression,
                              highlightPulse: _pulse,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Zoom reset & expression preview pills
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Column(
                        children: [
                          _MiniIconBadge(
                            icon: Icons.center_focus_strong,
                            tooltip: 'Tam Boy',
                            onTap: () => _animateZoom(false),
                          ),
                          const SizedBox(height: 6),
                          _MiniIconBadge(
                            icon: Icons.face,
                            tooltip: 'Yüze Yakınlaş',
                            onTap: () => _animateZoom(true),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.midnightNavy.withValues(alpha: 0.78),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.antiqueGold.withValues(alpha: 0.6),
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<Expression>(
                            value: _previewExpression,
                            isDense: true,
                            dropdownColor: AppColors.midnightNavy,
                            iconEnabledColor: AppColors.antiqueGold,
                            style: const TextStyle(
                              color: AppColors.parchment,
                              fontSize: 12,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: Expression.neutral,
                                child: Text('Nötr'),
                              ),
                              DropdownMenuItem(
                                value: Expression.happy,
                                child: Text('Mutlu'),
                              ),
                              DropdownMenuItem(
                                value: Expression.sad,
                                child: Text('Üzgün'),
                              ),
                              DropdownMenuItem(
                                value: Expression.angry,
                                child: Text('Kızgın'),
                              ),
                              DropdownMenuItem(
                                value: Expression.surprised,
                                child: Text('Şaşkın'),
                              ),
                              DropdownMenuItem(
                                value: Expression.flirty,
                                child: Text('Flörtöz'),
                              ),
                            ],
                            onChanged: (v) {
                              if (v != null) {
                                setState(() => _previewExpression = v);
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Lower: Category tabs + Item grid + Color row + Name & Ready bar
              Expanded(
                flex: 48,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.94),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(22),
                    ),
                    border: Border(
                      top: BorderSide(
                        color: AppColors.antiqueGold.withValues(alpha: 0.7),
                        width: 1.5,
                      ),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.midnightNavy.withValues(alpha: 0.12),
                        blurRadius: 12,
                        offset: const Offset(0, -3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      // Category tab strip
                      SizedBox(
                        height: 44,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: _CreatorCategory.values.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 6),
                          itemBuilder: (_, idx) {
                            final cat = _CreatorCategory.values[idx];
                            final selected = cat == _selectedCategory;
                            return ChoiceChip(
                              selected: selected,
                              onSelected: (_) => _setCategory(cat),
                              selectedColor: AppColors.velvetBurgundy,
                              backgroundColor: AppColors.parchment,
                              side: BorderSide(
                                color: selected
                                    ? AppColors.antiqueGold
                                    : AppColors.antiqueGold.withValues(alpha: 0.4),
                              ),
                              avatar: Icon(
                                cat.icon,
                                size: 16,
                                color: selected
                                    ? AppColors.antiqueGoldLight
                                    : AppColors.velvetBurgundy,
                              ),
                              label: Text(
                                cat.label,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: selected
                                      ? AppColors.parchment
                                      : AppColors.charcoalInk,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Horizontal item grid for active category
                      Expanded(child: _buildItemSelector(catalog)),
                      // Color palette row
                      _buildColorRow(),
                      const SizedBox(height: 6),
                      // Name input + "Hazırım" button
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 2, 14, 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 44,
                                child: TextField(
                                  controller: _nameController,
                                  decoration: InputDecoration(
                                    hintText: 'Karakterinin adı...',
                                    filled: true,
                                    fillColor: AppColors.parchment,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                        color: AppColors.antiqueGold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            ElevatedButton.icon(
                              onPressed: _finish,
                              icon: const Icon(Icons.check, size: 18),
                              label: const Text('Hazırım'),
                            ),
                          ],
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

  Widget _buildItemSelector(Map<String, AppearanceItem> catalog) {
    if (_selectedCategory == _CreatorCategory.skin) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Aşağıdaki ten renklerinden veya serbest renk seçiciden karakterinin ten tonunu belirle.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.mutedInk, fontSize: 13),
          ),
        ),
      );
    }

    if (_selectedCategory == _CreatorCategory.outfit) {
      final outfitLayers = [
        (LayerType.dress, 'dress_base', 'Elbise'),
        (LayerType.top, 'top_base', 'Bluz'),
        (LayerType.bottom, 'bottom_base', 'Etek'),
        (LayerType.shoes, 'shoes_base', 'Ayakkabı'),
        (LayerType.accessory, 'accessory_base', 'Aksesuar'),
      ];
      return ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: outfitLayers.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, idx) {
          final (layer, itemId, label) = outfitLayers[idx];
          final item = catalog[itemId];
          final isEquipped = _character.selections[layer]?.itemId == itemId;
          final isActiveForColor = _activeOutfitLayer == layer;
          final tint = _character.selections[layer]?.color ??
              (item?.defaultColorHex != null
                  ? colorFromHex(item!.defaultColorHex!)
                  : AppColors.velvetBurgundy);

          return _ItemCard(
            layer: layer,
            label: label,
            assetPath: item?.assetPath,
            tintColor: tint,
            isSelected: isEquipped,
            isFocused: isActiveForColor,
            onTap: () {
              final next = Map<LayerType, ItemSelection>.from(_character.selections);
              if (isEquipped && isActiveForColor) {
                next.remove(layer);
              } else {
                // Dress and Top/Bottom are mutually exclusive
                if (layer == LayerType.dress) {
                  next.remove(LayerType.top);
                  next.remove(LayerType.bottom);
                } else if (layer == LayerType.top || layer == LayerType.bottom) {
                  next.remove(LayerType.dress);
                }
                next[layer] = ItemSelection(
                  itemId: itemId,
                  color: next[layer]?.color ?? tint,
                );
              }
              setState(() => _activeOutfitLayer = layer);
              _updateCharacter(_character.copyWith(selections: next));
            },
          );
        },
      );
    }

    // Single-layer categories (face, eyes, eyebrows, nose, lips, hair, makeup)
    final (layer, itemId, label) = switch (_selectedCategory) {
      _CreatorCategory.face => (LayerType.faceShape, 'face_base', 'Oval Yüz'),
      _CreatorCategory.eyes => (LayerType.eyes, 'eyes_base', 'Badem Gözler'),
      _CreatorCategory.eyebrows =>
        (LayerType.eyebrows, 'eyebrows_base', 'Kavisli Kaş'),
      _CreatorCategory.nose => (LayerType.nose, 'nose_base', 'Zarif Burun'),
      _CreatorCategory.lips => (LayerType.lips, 'lips_base', 'Dolgun Dudak'),
      _CreatorCategory.hair => (LayerType.hairFront, 'hair_base', 'Dalgalı Saç'),
      _CreatorCategory.makeup =>
        (LayerType.makeup, 'makeup_base', 'Kadife Makyaj'),
      _ => (LayerType.faceShape, 'face_base', 'Oval Yüz'),
    };

    final item = catalog[itemId];
    final isEquipped = _character.selections.containsKey(layer);
    final previewTint = (layer == LayerType.faceShape || layer == LayerType.nose)
        ? _character.skinColor
        : (_character.selections[layer]?.color ??
            (item?.defaultColorHex != null
                ? colorFromHex(item!.defaultColorHex!)
                : AppColors.charcoalInk));

    return ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      children: [
        _RemoveCard(
          isSelected: !isEquipped,
          onTap: () {
            final next = Map<LayerType, ItemSelection>.from(_character.selections);
            next.remove(layer);
            if (layer == LayerType.hairFront) {
              next.remove(LayerType.hairBack);
            }
            _updateCharacter(_character.copyWith(selections: next));
          },
        ),
        const SizedBox(width: 10),
        _ItemCard(
          layer: layer,
          label: label,
          assetPath: item?.assetPath,
          tintColor: previewTint,
          isSelected: isEquipped,
          isFocused: isEquipped,
          onTap: () {
            final next = Map<LayerType, ItemSelection>.from(_character.selections);
            next[layer] = ItemSelection(
              itemId: itemId,
              color: (layer == LayerType.faceShape || layer == LayerType.nose)
                  ? null
                  : previewTint,
            );
            if (layer == LayerType.hairFront) {
              next[LayerType.hairBack] = ItemSelection(
                itemId: 'hair_back_base',
                color: previewTint,
              );
            }
            _updateCharacter(_character.copyWith(selections: next));
          },
        ),
      ],
    );
  }

  Widget _buildColorRow() {
    switch (_selectedCategory) {
      case _CreatorCategory.skin:
      case _CreatorCategory.face:
      case _CreatorCategory.nose:
        return ColorSwatchRow(
          colors: AtelierPalettes.skin,
          selectedColor: _character.skinColor,
          onColorSelected: (c) =>
              _updateCharacter(_character.copyWith(skinColor: c)),
        );
      case _CreatorCategory.hair:
        final current = _character.selections[LayerType.hairFront]?.color;
        return ColorSwatchRow(
          colors: AtelierPalettes.hair,
          selectedColor: current,
          onColorSelected: (c) {
            final next = Map<LayerType, ItemSelection>.from(_character.selections);
            next[LayerType.hairFront] =
                ItemSelection(itemId: 'hair_base', color: c);
            next[LayerType.hairBack] =
                ItemSelection(itemId: 'hair_back_base', color: c);
            _updateCharacter(_character.copyWith(selections: next));
          },
        );
      case _CreatorCategory.eyes:
        return ColorSwatchRow(
          colors: AtelierPalettes.eyes,
          selectedColor: _character.selections[LayerType.eyes]?.color,
          onColorSelected: (c) => _setLayerColor(LayerType.eyes, 'eyes_base', c),
        );
      case _CreatorCategory.eyebrows:
        return ColorSwatchRow(
          colors: AtelierPalettes.hair,
          selectedColor: _character.selections[LayerType.eyebrows]?.color,
          onColorSelected: (c) =>
              _setLayerColor(LayerType.eyebrows, 'eyebrows_base', c),
        );
      case _CreatorCategory.lips:
        return ColorSwatchRow(
          colors: AtelierPalettes.lips,
          selectedColor: _character.selections[LayerType.lips]?.color,
          onColorSelected: (c) => _setLayerColor(LayerType.lips, 'lips_base', c),
        );
      case _CreatorCategory.makeup:
        return ColorSwatchRow(
          colors: AtelierPalettes.makeup,
          selectedColor: _character.selections[LayerType.makeup]?.color,
          onColorSelected: (c) =>
              _setLayerColor(LayerType.makeup, 'makeup_base', c),
        );
      case _CreatorCategory.outfit:
        final current = _character.selections[_activeOutfitLayer]?.color;
        final defaultItemId = switch (_activeOutfitLayer) {
          LayerType.dress => 'dress_base',
          LayerType.top => 'top_base',
          LayerType.bottom => 'bottom_base',
          LayerType.shoes => 'shoes_base',
          _ => 'accessory_base',
        };
        return ColorSwatchRow(
          colors: AtelierPalettes.fabrics.map((e) => e.color).toList(),
          selectedColor: current,
          onColorSelected: (c) {
            final next = Map<LayerType, ItemSelection>.from(_character.selections);
            if (_activeOutfitLayer == LayerType.dress) {
              next.remove(LayerType.top);
              next.remove(LayerType.bottom);
            } else if (_activeOutfitLayer == LayerType.top ||
                _activeOutfitLayer == LayerType.bottom) {
              next.remove(LayerType.dress);
            }
            next[_activeOutfitLayer] =
                ItemSelection(itemId: defaultItemId, color: c);
            _updateCharacter(_character.copyWith(selections: next));
          },
        );
    }
  }

  void _setLayerColor(LayerType layer, String itemId, Color color) {
    final next = Map<LayerType, ItemSelection>.from(_character.selections);
    next[layer] = ItemSelection(itemId: itemId, color: color);
    _updateCharacter(_character.copyWith(selections: next));
  }
}

class _MiniIconBadge extends StatelessWidget {
  const _MiniIconBadge({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.midnightNavy.withValues(alpha: 0.78),
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.antiqueGold.withValues(alpha: 0.7),
            ),
          ),
          child: Icon(icon, size: 18, color: AppColors.parchment),
        ),
      ),
    );
  }
}

class _RemoveCard extends StatelessWidget {
  const _RemoveCard({required this.isSelected, required this.onTap});

  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 82,
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.parchment,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppColors.velvetBurgundy
                : AppColors.antiqueGold.withValues(alpha: 0.45),
            width: isSelected ? 2.2 : 1,
          ),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.block, color: AppColors.mutedInk, size: 26),
            SizedBox(height: 6),
            Text(
              'Kaldır',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({
    required this.layer,
    required this.label,
    required this.assetPath,
    required this.tintColor,
    required this.isSelected,
    required this.isFocused,
    required this.onTap,
  });

  final LayerType layer;
  final String label;
  final String? assetPath;
  final Color tintColor;
  final bool isSelected;
  final bool isFocused;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 86,
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.velvetBurgundy.withValues(alpha: 0.1)
              : AppColors.parchment,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isFocused
                ? AppColors.velvetBurgundy
                : (isSelected
                    ? AppColors.antiqueGold
                    : AppColors.antiqueGold.withValues(alpha: 0.4)),
            width: isFocused ? 2.4 : 1.2,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: assetPath == null
                  ? const Icon(Icons.checkroom)
                  : LayerThumbnail(
                      layer: layer,
                      assetPath: assetPath!,
                      tintColor: tintColor,
                    ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: AppColors.charcoalInk,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
