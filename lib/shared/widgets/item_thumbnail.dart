import 'package:flutter/material.dart';

import '../../models/layer_type.dart';

/// Displays a zoomed, properly framed preview of a full 1024x2048 layer PNG
/// so small items like shoes, accessories, eyes, or lips are crisp in cards.
class LayerThumbnail extends StatelessWidget {
  const LayerThumbnail({
    super.key,
    required this.layer,
    required this.assetPath,
    required this.tintColor,
  });

  final LayerType layer;
  final String assetPath;
  final Color tintColor;

  (double scale, Alignment alignment) _framingFor(LayerType layer) {
    return switch (layer) {
      LayerType.faceShape => (4.5, const Alignment(0, -0.72)),
      LayerType.eyes => (7.5, const Alignment(0, -0.71)),
      LayerType.eyebrows => (7.5, const Alignment(0, -0.74)),
      LayerType.nose => (8.5, const Alignment(0, -0.68)),
      LayerType.lips => (8.5, const Alignment(0, -0.64)),
      LayerType.makeup => (6.0, const Alignment(0, -0.70)),
      LayerType.hairFront || LayerType.hairBack => (2.5, const Alignment(0, -0.58)),
      LayerType.top => (3.0, const Alignment(0, -0.40)),
      LayerType.bottom => (2.1, const Alignment(0, 0.14)),
      LayerType.dress => (1.55, const Alignment(0, 0.16)),
      LayerType.shoes => (5.2, const Alignment(0, 0.88)),
      LayerType.accessory => (5.8, const Alignment(0, -0.55)),
      _ => (1.0, Alignment.center),
    };
  }

  @override
  Widget build(BuildContext context) {
    final (scale, alignment) = _framingFor(layer);
    return ClipRect(
      child: Transform.scale(
        scale: scale,
        alignment: alignment,
        child: ColorFiltered(
          colorFilter: ColorFilter.mode(tintColor, BlendMode.modulate),
          child: Image.asset(
            assetPath,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
          ),
        ),
      ),
    );
  }
}
