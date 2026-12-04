import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/layer_type.dart';

class TaggedColor {
  const TaggedColor(this.color, this.label, this.tag);

  final Color color;
  final String label;
  final StyleTag tag;
}

class AtelierPalettes {
  static const List<Color> skin = [
    Color(0xFFF9E5D8),
    Color(0xFFF2D3BE),
    Color(0xFFE6C2A8),
    Color(0xFFD8A887),
    Color(0xFFC48E6A),
    Color(0xFFA8704E),
    Color(0xFF885539),
    Color(0xFF633B27),
  ];

  static const List<Color> hair = [
    Color(0xFF1E1B20),
    Color(0xFF3A2520),
    Color(0xFF5D3A26),
    Color(0xFF8C5535),
    Color(0xFFC4925A),
    Color(0xFFE3C996),
    Color(0xFF8B2E2B),
    Color(0xFF4A2545),
    Color(0xFF28435C),
    Color(0xFFC8C2CC),
  ];

  static const List<Color> eyes = [
    Color(0xFF4A3528),
    Color(0xFF7B5738),
    Color(0xFF5E7B68),
    Color(0xFF467862),
    Color(0xFF4C6E8A),
    Color(0xFF33527A),
    Color(0xFF6D5A82),
    Color(0xFF7E858C),
  ];

  static const List<Color> lips = [
    Color(0xFFD69A96),
    Color(0xFFC47A80),
    Color(0xFFB85C68),
    Color(0xFF9B293C),
    Color(0xFF6E1C2C),
    Color(0xFFD98773),
    Color(0xFFA86454),
    Color(0xFF8A435D),
  ];

  static const List<Color> makeup = [
    Color(0xFFDCA1A6),
    Color(0xFFC86B78),
    Color(0xFFB67E66),
    Color(0xFF9C5D7A),
    Color(0xFF6E4B6E),
    Color(0xFFC59B6D),
    Color(0xFF8E3B46),
  ];

  static const List<TaggedColor> fabrics = [
    TaggedColor(Color(0xFFF8F2E7), 'Fildişi', StyleTag.classic),
    TaggedColor(Color(0xFFE6D7C3), 'Krem', StyleTag.minimal),
    TaggedColor(Color(0xFFE8BFC4), 'Pudra Gül', StyleTag.romantic),
    TaggedColor(Color(0xFF6B1D2F), 'Kadife Bordo', StyleTag.bold),
    TaggedColor(Color(0xFF1F2A44), 'Gece Lacivert', StyleTag.classic),
    TaggedColor(Color(0xFF262328), 'Obsidyen', StyleTag.edgy),
    TaggedColor(Color(0xFF2E5C4E), 'Zümrüt', StyleTag.bold),
    TaggedColor(Color(0xFFC9A25B), 'Antik Altın', StyleTag.romantic),
    TaggedColor(Color(0xFF7A5678), 'Mürdüm', StyleTag.edgy),
    TaggedColor(Color(0xFF8FA39A), 'Adaçayı', StyleTag.minimal),
  ];

  static StyleTag inferColorTag(Color? color) {
    if (color == null) return StyleTag.minimal;
    TaggedColor closest = fabrics.first;
    int bestDist = 1 << 30;
    for (final tc in fabrics) {
      final dr = ((color.r * 255) - (tc.color.r * 255)).round();
      final dg = ((color.g * 255) - (tc.color.g * 255)).round();
      final db = ((color.b * 255) - (tc.color.b * 255)).round();
      final d = dr * dr + dg * dg + db * db;
      if (d < bestDist) {
        bestDist = d;
        closest = tc;
      }
    }
    return closest.tag;
  }
}

class ColorSwatchRow extends StatelessWidget {
  const ColorSwatchRow({
    super.key,
    required this.colors,
    required this.selectedColor,
    required this.onColorSelected,
    this.allowCustomPicker = true,
  });

  final List<Color> colors;
  final Color? selectedColor;
  final ValueChanged<Color> onColorSelected;
  final bool allowCustomPicker;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        children: [
          if (allowCustomPicker)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: GestureDetector(
                onTap: () => _openCustomColorDialog(context),
                child: Container(
                  width: 36,
                  height: 36,
                  margin: const EdgeInsets.symmetric(vertical: 5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const SweepGradient(
                      colors: [
                        Colors.red,
                        Colors.amber,
                        Colors.green,
                        Colors.cyan,
                        Colors.blue,
                        Colors.purple,
                        Colors.red,
                      ],
                    ),
                    border: Border.all(color: AppColors.antiqueGold, width: 2),
                  ),
                  child: const Icon(Icons.colorize, size: 17, color: Colors.white),
                ),
              ),
            ),
          ...colors.map((c) {
            final isSelected = selectedColor != null &&
                selectedColor!.toARGB32() == c.toARGB32();
            return Padding(
              padding: const EdgeInsets.only(right: 10),
              child: GestureDetector(
                onTap: () => onColorSelected(c),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: isSelected ? 40 : 34,
                  height: isSelected ? 40 : 34,
                  margin: EdgeInsets.symmetric(vertical: isSelected ? 3 : 6),
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.velvetBurgundy
                          : AppColors.antiqueGold.withValues(alpha: 0.7),
                      width: isSelected ? 3 : 1.5,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.velvetBurgundy.withValues(alpha: 0.35),
                              blurRadius: 6,
                            ),
                          ]
                        : null,
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Future<void> _openCustomColorDialog(BuildContext context) async {
    HSVColor hsv = HSVColor.fromColor(selectedColor ?? AppColors.velvetBurgundy);
    final result = await showDialog<Color>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            final current = hsv.toColor();
            return AlertDialog(
              backgroundColor: AppColors.parchment,
              title: const Text('Serbest Renk Seçici'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 54,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: current,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.antiqueGold, width: 1.5),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _LabeledSlider(
                    label: 'Ton',
                    value: hsv.hue,
                    max: 360,
                    activeColor: HSVColor.fromAHSV(1, hsv.hue, 1, 1).toColor(),
                    onChanged: (v) => setState(() => hsv = hsv.withHue(v)),
                  ),
                  _LabeledSlider(
                    label: 'Doygunluk',
                    value: hsv.saturation,
                    max: 1,
                    activeColor: current,
                    onChanged: (v) => setState(() => hsv = hsv.withSaturation(v)),
                  ),
                  _LabeledSlider(
                    label: 'Parlaklık',
                    value: hsv.value,
                    max: 1,
                    activeColor: current,
                    onChanged: (v) => setState(() => hsv = hsv.withValue(v)),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Vazgeç'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, current),
                  child: const Text('Uygula'),
                ),
              ],
            );
          },
        );
      },
    );
    if (result != null) {
      onColorSelected(result);
    }
  }
}

class _LabeledSlider extends StatelessWidget {
  const _LabeledSlider({
    required this.label,
    required this.value,
    required this.max,
    required this.activeColor,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double max;
  final Color activeColor;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 74,
          child: Text(label, style: const TextStyle(fontSize: 12)),
        ),
        Expanded(
          child: Slider(
            value: value,
            min: 0,
            max: max,
            activeColor: activeColor,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
