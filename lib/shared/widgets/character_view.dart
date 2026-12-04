import 'package:flutter/material.dart';

import '../../models/appearance_item.dart';
import '../../models/layer_type.dart';
import '../../models/player_character.dart';

/// Cache for ColorFilters to keep 60 FPS without reallocating filters every frame.
final Map<int, ColorFilter> _modulateFilterCache = <int, ColorFilter>{};

ColorFilter _cachedModulateFilter(Color color) {
  final key = color.toARGB32();
  return _modulateFilterCache.putIfAbsent(
    key,
    () => ColorFilter.mode(color, BlendMode.modulate),
  );
}

/// Preloads all character layer PNGs into Flutter's image cache for zero-jank swaps.
Future<void> precacheCharacterAssets(
  BuildContext context,
  Map<String, AppearanceItem> catalog,
) async {
  final futures = <Future<void>>[];
  for (final item in catalog.values) {
    futures.add(
      precacheImage(AssetImage(item.assetPath), context).catchError((_) {}),
    );
  }
  await Future.wait(futures);
}

/// Single reusable layered character renderer used for the player, NPCs, and clients.
/// All PNG assets share an identical 1024x2048 transparent canvas and stack via Positioned.fill.
class CharacterView extends StatelessWidget {
  const CharacterView({
    super.key,
    required this.character,
    required this.catalog,
    this.expression,
    this.mirrorHorizontally = false,
    this.highlightPulse = 1.0,
  });

  final PlayerCharacter character;
  final Map<String, AppearanceItem> catalog;
  final Expression? expression;
  final bool mirrorHorizontally;
  final double highlightPulse;

  @override
  Widget build(BuildContext context) {
    final activeExpression = expression ?? character.expression;
    final layers = <Widget>[];

    for (final layerType in LayerType.ordered) {
      final selection = character.selections[layerType];
      if (selection == null) continue;

      final item = catalog[selection.itemId];
      if (item == null) continue;

      Widget layerImage = Image.asset(
        item.assetPath,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
      );

      // Apply grayscale tinting via cached BlendMode.modulate ColorFilter
      if (item.tintable) {
        final tintColor = _resolveLayerColor(layerType, selection, item);
        if (tintColor != null) {
          layerImage = ColorFiltered(
            colorFilter: _cachedModulateFilter(tintColor),
            child: layerImage,
          );
        }
      }

      if (layerType == LayerType.makeup) {
        layerImage = Opacity(opacity: 0.42, child: layerImage);
      }

      // Subtle expression modulation on eyes / eyebrows / lips without changing base pose
      if (activeExpression != Expression.neutral &&
          (layerType == LayerType.eyes ||
              layerType == LayerType.eyebrows ||
              layerType == LayerType.lips)) {
        layerImage = _applyExpressionTransform(layerType, activeExpression, layerImage);
      }

      layers.add(Positioned.fill(child: layerImage));
    }

    Widget stacked = AspectRatio(
      aspectRatio: 1024 / 2048,
      child: Stack(
        fit: StackFit.expand,
        children: layers,
      ),
    );

    if (mirrorHorizontally) {
      stacked = Transform.flip(flipX: true, child: stacked);
    }

    if (highlightPulse != 1.0) {
      stacked = AnimatedScale(
        scale: highlightPulse,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutBack,
        child: stacked,
      );
    }

    return RepaintBoundary(child: stacked);
  }

  Color? _resolveLayerColor(
    LayerType layerType,
    ItemSelection selection,
    AppearanceItem item,
  ) {
    if (layerType == LayerType.body ||
        layerType == LayerType.faceShape ||
        layerType == LayerType.nose) {
      return character.skinColor;
    }
    if (selection.color != null) {
      return selection.color;
    }
    if (item.defaultColorHex != null) {
      return colorFromHex(item.defaultColorHex!);
    }
    return null;
  }

  Widget _applyExpressionTransform(
    LayerType layerType,
    Expression expr,
    Widget child,
  ) {
    double dy = 0;
    double scaleY = 1.0;
    double scaleX = 1.0;
    double angle = 0;

    switch (expr) {
      case Expression.neutral:
        break;
      case Expression.happy:
        if (layerType == LayerType.eyebrows) dy = -3;
        if (layerType == LayerType.lips) {
          scaleX = 1.06;
          dy = -1.5;
        }
      case Expression.sad:
        if (layerType == LayerType.eyebrows) {
          dy = 2.5;
          scaleY = 0.92;
        }
        if (layerType == LayerType.lips) {
          scaleX = 0.92;
          dy = 2;
        }
      case Expression.angry:
        if (layerType == LayerType.eyebrows) {
          dy = 4.5;
          scaleY = 1.08;
        }
        if (layerType == LayerType.lips) {
          scaleY = 0.88;
        }
      case Expression.surprised:
        if (layerType == LayerType.eyebrows) dy = -5;
        if (layerType == LayerType.eyes) scaleY = 1.08;
        if (layerType == LayerType.lips) {
          scaleX = 0.86;
          scaleY = 1.18;
        }
      case Expression.flirty:
        if (layerType == LayerType.eyebrows) {
          angle = -0.025;
          dy = -2;
        }
        if (layerType == LayerType.lips) {
          angle = 0.03;
          scaleX = 1.04;
        }
    }

    return Transform(
      alignment: const Alignment(0, -0.62),
      transform: Matrix4.identity()
        ..translateByDouble(0.0, dy, 0.0, 1.0)
        ..rotateZ(angle)
        ..scaleByDouble(scaleX, scaleY, 1.0, 1.0),
      child: child,
    );
  }
}
