import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/appearance_item.dart';
import '../../models/game_state.dart';
import '../../models/player_character.dart';
import '../../models/story_models.dart';

const _saveKey = 'dikis_payi_save_v1';

/// SharedPreferences instance overridden in main().
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden in main()');
});

/// Loads appearance catalog from assets/data/items.json.
final itemCatalogProvider = FutureProvider<Map<String, AppearanceItem>>((ref) async {
  final raw = await rootBundle.loadString('assets/data/items.json');
  final list = jsonDecode(raw) as List<dynamic>;
  final map = <String, AppearanceItem>{};
  for (final entry in list) {
    final item = AppearanceItem.fromJson(entry as Map<String, dynamic>);
    map[item.id] = item;
  }
  return map;
});

/// Loads NPC definitions from assets/data/npcs.json.
final npcCatalogProvider = FutureProvider<Map<String, PlayerCharacter>>((ref) async {
  final raw = await rootBundle.loadString('assets/data/npcs.json');
  final list = jsonDecode(raw) as List<dynamic>;
  final map = <String, PlayerCharacter>{};
  for (final entry in list) {
    final npc = PlayerCharacter.fromJson(entry as Map<String, dynamic>);
    map[npc.id] = npc;
  }
  return map;
});

/// Loads a chapter JSON by id from `assets/story/<chapterId>.json`.
final chapterProvider = FutureProvider.family<ChapterData, String>((ref, chapterId) async {
  final raw = await rootBundle.loadString('assets/story/$chapterId.json');
  final map = jsonDecode(raw) as Map<String, dynamic>;
  return ChapterData.fromJson(map);
});

/// Chapter manifest (data-driven: add a new chapter JSON to register new chapters).
final chapterListProvider = FutureProvider<List<ChapterData>>((ref) async {
  const chapterIds = ['chapter_01'];
  final chapters = <ChapterData>[];
  for (final id in chapterIds) {
    chapters.add(await ref.watch(chapterProvider(id).future));
  }
  return chapters;
});

class GameStateNotifier extends StateNotifier<GameSaveState> {
  GameStateNotifier(this._prefs) : super(_load(_prefs)) {
    _refillKeysIfNeeded();
  }

  final SharedPreferences _prefs;

  static GameSaveState _load(SharedPreferences prefs) {
    final raw = prefs.getString(_saveKey);
    if (raw == null || raw.isEmpty) {
      return GameSaveState.initial();
    }
    try {
      return GameSaveState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return GameSaveState.initial();
    }
  }

  void _persist() {
    _prefs.setString(_saveKey, jsonEncode(state.toJson()));
  }

  void _refillKeysIfNeeded() {
    if (state.keys >= state.maxKeys) return;
    final last = DateTime.tryParse(state.lastKeyRefillIso) ?? DateTime.now();
    final elapsedMinutes = DateTime.now().difference(last).inMinutes;
    final gained = elapsedMinutes ~/ 30; // 1 key every 30 min
    if (gained > 0) {
      final newKeys = (state.keys + gained).clamp(0, state.maxKeys);
      state = state.copyWith(
        keys: newKeys,
        lastKeyRefillIso: DateTime.now().toIso8601String(),
      );
      _persist();
    }
  }

  void savePlayerCharacter(PlayerCharacter character, {bool markCreated = true}) {
    state = state.copyWith(
      player: character,
      hasCreatedCharacter: markCreated ? true : state.hasCreatedCharacter,
    );
    _persist();
  }

  bool spendKey(int cost) {
    _refillKeysIfNeeded();
    if (state.keys < cost) return false;
    state = state.copyWith(
      keys: state.keys - cost,
      lastKeyRefillIso: DateTime.now().toIso8601String(),
    );
    _persist();
    return true;
  }

  bool spendGems(int cost) {
    if (state.gems < cost) return false;
    state = state.copyWith(gems: state.gems - cost);
    _persist();
    return true;
  }

  bool unlockItemWithFabrics(String itemId, int cost) {
    if (state.unlockedItemIds.contains(itemId)) return true;
    if (state.fabrics < cost) return false;
    final updated = [...state.unlockedItemIds, itemId];
    state = state.copyWith(
      fabrics: state.fabrics - cost,
      unlockedItemIds: updated,
    );
    _persist();
    return true;
  }

  void setActiveStory(String chapterId, String nodeId) {
    state = state.copyWith(activeChapterId: chapterId, activeNodeId: nodeId);
    _persist();
  }

  void clearActiveStory() {
    state = state.copyWith(clearActiveStory: true);
    _persist();
  }

  void markChapterCompleted(String chapterId) {
    final list = List<String>.from(state.completedChapters);
    if (!list.contains(chapterId)) {
      list.add(chapterId);
    }
    state = state.copyWith(
      completedChapters: list,
      clearActiveStory: true,
    );
    _persist();
  }

  void applyEffects(StoryEffects? effects, {String chapterId = 'chapter_01'}) {
    if (effects == null) return;

    final traits = Map<String, int>.from(state.traits);
    for (final e in effects.traits.entries) {
      traits[e.key] = (traits[e.key] ?? 0) + e.value;
    }

    final affection = Map<String, int>.from(state.affection);
    for (final e in effects.affection.entries) {
      affection[e.key] = ((affection[e.key] ?? 0) + e.value).clamp(0, 100);
    }

    final flags = Map<String, bool>.from(state.flags)..addAll(effects.flags);
    final outcomes = Map<String, String>.from(state.clientOutcomes)
      ..addAll(effects.clientOutcome);

    final clues = List<ClueRecord>.from(state.clues);
    if (effects.clueId != null &&
        !clues.any((c) => c.id == effects.clueId)) {
      clues.add(
        ClueRecord(
          id: effects.clueId!,
          title: effects.clueTitle ?? 'Yeni İpucu',
          description: effects.clueDescription ?? '',
          chapterId: chapterId,
        ),
      );
    }

    state = state.copyWith(
      traits: traits,
      reputation: (state.reputation + effects.reputation).clamp(0, 999),
      affection: affection,
      flags: flags,
      clientOutcomes: outcomes,
      fabrics: (state.fabrics + effects.fabrics).clamp(0, 9999),
      gems: (state.gems + effects.gems).clamp(0, 9999),
      clues: clues,
    );
    _persist();
  }

  bool meetsRequirements(StoryRequirements? req) {
    if (req == null || req.isEmpty) return true;
    for (final e in req.minTraits.entries) {
      if ((state.traits[e.key] ?? 0) < e.value) return false;
    }
    for (final flag in req.requiredFlags) {
      if (state.flags[flag] != true) return false;
    }
    if (req.minReputation != null && state.reputation < req.minReputation!) {
      return false;
    }
    return true;
  }

  void resetAll() {
    state = GameSaveState.initial();
    _persist();
  }
}

final gameStateProvider = StateNotifierProvider<GameStateNotifier, GameSaveState>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return GameStateNotifier(prefs);
});
