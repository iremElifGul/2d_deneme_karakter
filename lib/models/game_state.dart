import 'player_character.dart';

class ClueRecord {
  const ClueRecord({
    required this.id,
    required this.title,
    required this.description,
    required this.chapterId,
  });

  final String id;
  final String title;
  final String description;
  final String chapterId;

  factory ClueRecord.fromJson(Map<String, dynamic> json) => ClueRecord(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        chapterId: json['chapterId'] as String? ?? 'chapter_01',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'chapterId': chapterId,
      };
}

class GameSaveState {
  const GameSaveState({
    required this.hasCreatedCharacter,
    required this.player,
    required this.gems,
    required this.keys,
    required this.maxKeys,
    required this.lastKeyRefillIso,
    required this.fabrics,
    required this.traits,
    required this.reputation,
    required this.affection,
    required this.flags,
    required this.clientOutcomes,
    required this.completedChapters,
    required this.unlockedItemIds,
    required this.clues,
    this.activeChapterId,
    this.activeNodeId,
  });

  final bool hasCreatedCharacter;
  final PlayerCharacter player;
  final int gems;
  final int keys;
  final int maxKeys;
  final String lastKeyRefillIso;
  final int fabrics;
  final Map<String, int> traits; // brave, elegant, rebel
  final int reputation;
  final Map<String, int> affection; // aras, deniz, lale
  final Map<String, bool> flags;
  final Map<String, String> clientOutcomes; // selin -> ...
  final List<String> completedChapters;
  final List<String> unlockedItemIds;
  final List<ClueRecord> clues;
  final String? activeChapterId;
  final String? activeNodeId;

  factory GameSaveState.initial() {
    return GameSaveState(
      hasCreatedCharacter: false,
      player: PlayerCharacter.neutralBase(),
      gems: 35,
      keys: 3,
      maxKeys: 3,
      lastKeyRefillIso: DateTime.now().toIso8601String(),
      fabrics: 20,
      traits: const {'brave': 1, 'elegant': 1, 'rebel': 1},
      reputation: 10,
      affection: const {'aras': 5, 'deniz': 5, 'lale': 5},
      flags: const {},
      clientOutcomes: const {},
      completedChapters: const [],
      unlockedItemIds: const [
        'body_base',
        'underwear_base',
        'face_base',
        'eyes_base',
        'eyebrows_base',
        'nose_base',
        'lips_base',
        'makeup_base',
        'hair_base',
        'top_base',
        'bottom_base',
        'dress_base',
        'shoes_base',
        'accessory_base',
      ],
      clues: const [],
    );
  }

  GameSaveState copyWith({
    bool? hasCreatedCharacter,
    PlayerCharacter? player,
    int? gems,
    int? keys,
    int? maxKeys,
    String? lastKeyRefillIso,
    int? fabrics,
    Map<String, int>? traits,
    int? reputation,
    Map<String, int>? affection,
    Map<String, bool>? flags,
    Map<String, String>? clientOutcomes,
    List<String>? completedChapters,
    List<String>? unlockedItemIds,
    List<ClueRecord>? clues,
    String? activeChapterId,
    String? activeNodeId,
    bool clearActiveStory = false,
  }) {
    return GameSaveState(
      hasCreatedCharacter: hasCreatedCharacter ?? this.hasCreatedCharacter,
      player: player ?? this.player,
      gems: gems ?? this.gems,
      keys: keys ?? this.keys,
      maxKeys: maxKeys ?? this.maxKeys,
      lastKeyRefillIso: lastKeyRefillIso ?? this.lastKeyRefillIso,
      fabrics: fabrics ?? this.fabrics,
      traits: traits ?? Map<String, int>.from(this.traits),
      reputation: reputation ?? this.reputation,
      affection: affection ?? Map<String, int>.from(this.affection),
      flags: flags ?? Map<String, bool>.from(this.flags),
      clientOutcomes: clientOutcomes ?? Map<String, String>.from(this.clientOutcomes),
      completedChapters: completedChapters ?? List<String>.from(this.completedChapters),
      unlockedItemIds: unlockedItemIds ?? List<String>.from(this.unlockedItemIds),
      clues: clues ?? List<ClueRecord>.from(this.clues),
      activeChapterId: clearActiveStory ? null : (activeChapterId ?? this.activeChapterId),
      activeNodeId: clearActiveStory ? null : (activeNodeId ?? this.activeNodeId),
    );
  }

  factory GameSaveState.fromJson(Map<String, dynamic> json) {
    return GameSaveState(
      hasCreatedCharacter: json['hasCreatedCharacter'] as bool? ?? false,
      player: json['player'] is Map<String, dynamic>
          ? PlayerCharacter.fromJson(json['player'] as Map<String, dynamic>)
          : PlayerCharacter.neutralBase(),
      gems: (json['gems'] as num?)?.toInt() ?? 35,
      keys: (json['keys'] as num?)?.toInt() ?? 3,
      maxKeys: (json['maxKeys'] as num?)?.toInt() ?? 3,
      lastKeyRefillIso:
          json['lastKeyRefillIso'] as String? ?? DateTime.now().toIso8601String(),
      fabrics: (json['fabrics'] as num?)?.toInt() ?? 20,
      traits: (json['traits'] as Map<String, dynamic>? ?? {'brave': 1, 'elegant': 1, 'rebel': 1})
          .map((k, v) => MapEntry(k, (v as num).toInt())),
      reputation: (json['reputation'] as num?)?.toInt() ?? 10,
      affection: (json['affection'] as Map<String, dynamic>? ?? {'aras': 5, 'deniz': 5, 'lale': 5})
          .map((k, v) => MapEntry(k, (v as num).toInt())),
      flags: (json['flags'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(k, v == true)),
      clientOutcomes: (json['clientOutcomes'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(k, v.toString())),
      completedChapters: (json['completedChapters'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      unlockedItemIds: (json['unlockedItemIds'] as List<dynamic>? ?? GameSaveState.initial().unlockedItemIds)
          .map((e) => e.toString())
          .toList(),
      clues: (json['clues'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ClueRecord.fromJson)
          .toList(),
      activeChapterId: json['activeChapterId'] as String?,
      activeNodeId: json['activeNodeId'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'hasCreatedCharacter': hasCreatedCharacter,
        'player': player.toJson(),
        'gems': gems,
        'keys': keys,
        'maxKeys': maxKeys,
        'lastKeyRefillIso': lastKeyRefillIso,
        'fabrics': fabrics,
        'traits': traits,
        'reputation': reputation,
        'affection': affection,
        'flags': flags,
        'clientOutcomes': clientOutcomes,
        'completedChapters': completedChapters,
        'unlockedItemIds': unlockedItemIds,
        'clues': clues.map((c) => c.toJson()).toList(),
        'activeChapterId': activeChapterId,
        'activeNodeId': activeNodeId,
      };
}
