import 'dart:ui';

import 'layer_type.dart';

class ItemSelection {
  const ItemSelection({
    required this.itemId,
    this.color,
  });

  final String itemId;
  final Color? color;

  ItemSelection copyWith({
    String? itemId,
    Color? color,
    bool clearColor = false,
  }) {
    return ItemSelection(
      itemId: itemId ?? this.itemId,
      color: clearColor ? null : (color ?? this.color),
    );
  }

  factory ItemSelection.fromJson(Map<String, dynamic> json) {
    final colorValue = json['color'];
    Color? parsedColor;
    if (colorValue is int) {
      parsedColor = Color(colorValue);
    } else if (colorValue is String && colorValue.isNotEmpty) {
      parsedColor = colorFromHex(colorValue);
    }
    return ItemSelection(
      itemId: json['itemId'] as String,
      color: parsedColor,
    );
  }

  Map<String, dynamic> toJson() => {
        'itemId': itemId,
        if (color != null) 'color': color!.toARGB32(),
      };
}

class PlayerCharacter {
  const PlayerCharacter({
    this.id = 'player',
    required this.name,
    required this.skinColor,
    required this.selections,
    this.expression = Expression.neutral,
    this.roleTitle,
    this.bio,
  });

  final String id;
  final String name;
  final Color skinColor;
  final Map<LayerType, ItemSelection> selections;
  final Expression expression;
  final String? roleTitle;
  final String? bio;

  /// Neutral bald mannequin base: ONLY body + modest underwear, no hair/face/makeup/outfit.
  factory PlayerCharacter.neutralBase({String name = ''}) {
    return PlayerCharacter(
      id: 'player',
      name: name,
      skinColor: const Color(0xFFE6C2A8),
      selections: const {
        LayerType.body: ItemSelection(itemId: 'body_base'),
        LayerType.underwear: ItemSelection(itemId: 'underwear_base'),
      },
      expression: Expression.neutral,
    );
  }

  PlayerCharacter copyWith({
    String? id,
    String? name,
    Color? skinColor,
    Map<LayerType, ItemSelection>? selections,
    Expression? expression,
    String? roleTitle,
    String? bio,
  }) {
    return PlayerCharacter(
      id: id ?? this.id,
      name: name ?? this.name,
      skinColor: skinColor ?? this.skinColor,
      selections: selections ?? Map<LayerType, ItemSelection>.from(this.selections),
      expression: expression ?? this.expression,
      roleTitle: roleTitle ?? this.roleTitle,
      bio: bio ?? this.bio,
    );
  }

  factory PlayerCharacter.fromJson(Map<String, dynamic> json) {
    final rawSkin = json['skinColor'];
    final skinColor = rawSkin is int
        ? Color(rawSkin)
        : (rawSkin is String ? colorFromHex(rawSkin) : const Color(0xFFE6C2A8));

    final rawSelections = json['selections'] as Map<String, dynamic>? ?? {};
    final selections = <LayerType, ItemSelection>{};
    for (final entry in rawSelections.entries) {
      if (entry.value is Map<String, dynamic>) {
        selections[LayerType.fromKey(entry.key)] =
            ItemSelection.fromJson(entry.value as Map<String, dynamic>);
      }
    }

    return PlayerCharacter(
      id: json['id'] as String? ?? 'player',
      name: json['name'] as String? ?? '',
      skinColor: skinColor,
      selections: selections,
      expression: Expression.fromKey(json['expression'] as String?),
      roleTitle: json['roleTitle'] as String?,
      bio: json['bio'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'skinColor': skinColor.toARGB32(),
        'selections': {
          for (final entry in selections.entries) entry.key.key: entry.value.toJson(),
        },
        'expression': expression.key,
        if (roleTitle != null) 'roleTitle': roleTitle,
        if (bio != null) 'bio': bio,
      };
}

Color colorFromHex(String hex) {
  final cleaned = hex.replaceAll('#', '').trim();
  if (cleaned.length == 6) {
    return Color(int.parse('FF$cleaned', radix: 16));
  }
  if (cleaned.length == 8) {
    return Color(int.parse(cleaned, radix: 16));
  }
  return const Color(0xFFE6C2A8);
}
