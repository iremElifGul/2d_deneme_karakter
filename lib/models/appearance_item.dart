import 'layer_type.dart';

class AppearanceItem {
  const AppearanceItem({
    required this.id,
    required this.name,
    required this.category,
    required this.assetPath,
    this.tintable = true,
    this.isPremium = false,
    this.price = 0,
    this.tags = const [],
    this.defaultColorHex,
  });

  final String id;
  final String name;
  final LayerType category;
  final String assetPath;
  final bool tintable;
  final bool isPremium;
  final int price;
  final List<StyleTag> tags;
  final String? defaultColorHex;

  factory AppearanceItem.fromJson(Map<String, dynamic> json) {
    return AppearanceItem(
      id: json['id'] as String,
      name: json['name'] as String? ?? json['id'] as String,
      category: LayerType.fromKey(json['category'] as String),
      assetPath: json['assetPath'] as String,
      tintable: json['tintable'] as bool? ?? true,
      isPremium: json['isPremium'] as bool? ?? false,
      price: (json['price'] as num?)?.toInt() ?? 0,
      tags: (json['tags'] as List<dynamic>? ?? [])
          .map((e) => StyleTag.fromKey(e as String))
          .toList(),
      defaultColorHex: json['defaultColorHex'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category.key,
        'assetPath': assetPath,
        'tintable': tintable,
        'isPremium': isPremium,
        'price': price,
        'tags': tags.map((e) => e.key).toList(),
        if (defaultColorHex != null) 'defaultColorHex': defaultColorHex,
      };
}
