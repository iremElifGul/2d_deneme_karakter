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
      LayerType.faceShape => (4.2, const Alignment(0, -0.64)),
      LayerType.eyes => (6.0, const Alignment(0, -0.65)),
      LayerType.eyebrows => (6.0, const Alignment(0, -0.69)),
      LayerType.nose => (7.0, const Alignment(0, -0.60)),
      LayerType.lips => (7.0, const Alignment(0, -0.54)),
      LayerType.makeup => (5.2, const Alignment(0, -0.63)),
      LayerType.hairFront || LayerType.hairBack => (2.6, const Alignment(0, -0.58)),
      LayerType.top => (3.0, const Alignment(0, -0.28)),
      LayerType.bottom => (2.4, const Alignment(0, 0.16)),
      LayerType.dress => (1.55, const Alignment(0, 0.18)),
      LayerType.shoes => (5.4, const Alignment(0, 0.82)),
      LayerType.accessory => (4.5, const Alignment(0, -0.45)),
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
