import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/appearance_item.dart';
import '../../models/layer_type.dart';
import '../../models/player_character.dart';
import '../../shared/widgets/character_view.dart';
import '../../shared/widgets/color_palette_picker.dart';
import '../../shared/widgets/item_thumbnail.dart';

class StylingResult {
  const StylingResult({
    required this.character,
    required this.score,
    required this.matchedTags,
  });

  final PlayerCharacter character;
  final int score;
  final List<StyleTag> matchedTags;
}

/// Used for both `clientStyling` (dressing a client NPC) and `selfStyling` (dressing the player).
class StylingOverlay extends StatefulWidget {
  const StylingOverlay({
    super.key,
    required this.targetCharacter,
    required this.catalog,
    required this.brief,
    required this.targetTags,
    required this.isSelfStyling,
    required this.onConfirm,
  });

  final PlayerCharacter targetCharacter;
  final Map<String, AppearanceItem> catalog;
  final String brief;
  final List<StyleTag> targetTags;
  final bool isSelfStyling;
  final ValueChanged<StylingResult> onConfirm;

  @override
  State<StylingOverlay> createState() => _StylingOverlayState();
}

class _StylingOverlayState extends State<StylingOverlay> {
  late PlayerCharacter _working;
  LayerType _activeLayer = LayerType.dress;
  double _pulse = 1.0;

  static const _editableLayers = [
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
    _working = widget.targetCharacter;
  }

  void _bump() {
    setState(() => _pulse = 1.03);
    Future.delayed(const Duration(milliseconds: 160), () {
      if (mounted) setState(() => _pulse = 1.0);
    });
  }

  (int score, List<StyleTag> matched) _evaluateScore() {
    int score = 0;
    final matched = <StyleTag>{};

    for (final entry in _working.selections.entries) {
      final layer = entry.key;
      if (layer != LayerType.dress &&
          layer != LayerType.top &&
          layer != LayerType.bottom &&
          layer != LayerType.shoes &&
          layer != LayerType.accessory &&
          layer != LayerType.makeup) {
        continue;
      }
      final item = widget.catalog[entry.value.itemId];
      if (item != null) {
        for (final tag in item.tags) {
          if (widget.targetTags.contains(tag)) {
            score += 15;
            matched.add(tag);
          } else {
            score += 4;
          }
        }
      }
      final colorTag = AtelierPalettes.inferColorTag(entry.value.color);
      if (widget.targetTags.contains(colorTag)) {
        score += 20;
        matched.add(colorTag);
      } else {
        score += 5;
      }
    }

    return (score.clamp(0, 100), matched.toList());
  }

  void _toggleOrSelectLayer(LayerType layer, String itemId) {
    final next = Map<LayerType, ItemSelection>.from(_working.selections);
    final isEquipped = next.containsKey(layer);

    if (isEquipped && _activeLayer == layer) {
      next.remove(layer);
    } else {
      if (layer == LayerType.dress) {
        next.remove(LayerType.top);
        next.remove(LayerType.bottom);
      } else if (layer == LayerType.top || layer == LayerType.bottom) {
        next.remove(LayerType.dress);
      }
      final item = widget.catalog[itemId];
      final defaultColor = item?.defaultColorHex != null
          ? colorFromHex(item!.defaultColorHex!)
          : AppColors.parchment;
      next[layer] = ItemSelection(
        itemId: itemId,
        color: next[layer]?.color ?? defaultColor,
      );
    }

    setState(() {
      _activeLayer = layer;
      _working = _working.copyWith(selections: next);
    });
    _bump();
  }

  void _applyColor(Color color) {
    final entry = _editableLayers.firstWhere((e) => e.$1 == _activeLayer);
    final next = Map<LayerType, ItemSelection>.from(_working.selections);
    if (_activeLayer == LayerType.dress) {
      next.remove(LayerType.top);
      next.remove(LayerType.bottom);
    } else if (_activeLayer == LayerType.top || _activeLayer == LayerType.bottom) {
      next.remove(LayerType.dress);
    }
    next[_activeLayer] = ItemSelection(itemId: entry.$2, color: color);
    setState(() => _working = _working.copyWith(selections: next));
    _bump();
  }

  @override
  Widget build(BuildContext context) {
    final (score, matched) = _evaluateScore();

    return Scaffold(
      backgroundColor: AppColors.midnightNavy,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          widget.isSelfStyling
              ? 'Kendi Stilini Seç'
              : '${widget.targetCharacter.name} İçin Tasarla',
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Chip(
              backgroundColor: AppColors.velvetBurgundy,
              side: const BorderSide(color: AppColors.antiqueGold),
              label: Text(
                'Uyum: $score%',
                style: const TextStyle(
                  color: AppColors.parchment,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Brief & target style tags banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            color: AppColors.midnightNavySoft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.brief,
                  style: const TextStyle(
                    color: AppColors.parchment,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: widget.targetTags.map((tag) {
                    final hit = matched.contains(tag);
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: hit
                            ? AppColors.emeraldSuccess
                            : AppColors.velvetBurgundy.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.antiqueGold),
                      ),
                      child: Text(
                        hit ? '✓ ${tag.labelTr}' : '#${tag.labelTr}',
                        style: const TextStyle(
                          color: AppColors.parchment,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          // Character preview
          Expanded(
            flex: 52,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.15),
                  radius: 0.9,
                  colors: [
                    AppColors.parchment.withValues(alpha: 0.95),
                    AppColors.parchmentDark,
                  ],
                ),
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: CharacterView(
                    character: _working,
                    catalog: widget.catalog,
                    expression: score >= 65
                        ? Expression.happy
                        : _working.expression,
                    highlightPulse: _pulse,
                  ),
                ),
              ),
            ),
          ),

          // Controls panel
          Expanded(
            flex: 42,
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.parchment,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  // Layer picker
                  SizedBox(
                    height: 82,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      itemCount: _editableLayers.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, idx) {
                        final (layer, itemId, label) = _editableLayers[idx];
                        final equipped = _working.selections.containsKey(layer);
                        final active = _activeLayer == layer;
                        final item = widget.catalog[itemId];
                        final tint = _working.selections[layer]?.color ??
                            AppColors.velvetBurgundy;

                        return GestureDetector(
                          onTap: () => _toggleOrSelectLayer(layer, itemId),
                          child: Container(
                            width: 78,
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: equipped
                                  ? AppColors.velvetBurgundy.withValues(alpha: 0.12)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: active
                                    ? AppColors.velvetBurgundy
                                    : AppColors.antiqueGold.withValues(alpha: 0.5),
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
                                const SizedBox(height: 3),
                                Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: equipped
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Kumaş & Ton Seç (Her tonun stil etkisi vardır)',
                    style: TextStyle(fontSize: 11, color: AppColors.mutedInk),
                  ),
                  const SizedBox(height: 4),
                  ColorSwatchRow(
                    colors: AtelierPalettes.fabrics.map((e) => e.color).toList(),
                    selectedColor: _working.selections[_activeLayer]?.color,
                    onColorSelected: _applyColor,
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => widget.onConfirm(
                          StylingResult(
                            character: _working,
                            score: score,
                            matchedTags: matched,
                          ),
                        ),
                        icon: const Icon(Icons.auto_fix_high),
                        label: const Text('Tasarımı Onayla ve Aynaya Tut'),
                      ),
                    ),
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
