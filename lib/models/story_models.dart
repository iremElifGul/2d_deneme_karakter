import 'layer_type.dart';

class StoryRequirements {
  const StoryRequirements({
    this.minTraits = const {},
    this.requiredFlags = const [],
    this.minReputation,
  });

  final Map<String, int> minTraits;
  final List<String> requiredFlags;
  final int? minReputation;

  factory StoryRequirements.fromJson(Map<String, dynamic> json) {
    return StoryRequirements(
      minTraits: (json['traits'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(k, (v as num).toInt())),
      requiredFlags: (json['flags'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      minReputation: (json['minReputation'] as num?)?.toInt(),
    );
  }

  bool get isEmpty =>
      minTraits.isEmpty && requiredFlags.isEmpty && minReputation == null;
}

class StoryEffects {
  const StoryEffects({
    this.traits = const {},
    this.reputation = 0,
    this.affection = const {},
    this.flags = const {},
    this.clientOutcome = const {},
    this.fabrics = 0,
    this.gems = 0,
    this.clueId,
    this.clueTitle,
    this.clueDescription,
  });

  final Map<String, int> traits;
  final int reputation;
  final Map<String, int> affection;
  final Map<String, bool> flags;
  final Map<String, String> clientOutcome;
  final int fabrics;
  final int gems;
  final String? clueId;
  final String? clueTitle;
  final String? clueDescription;

  factory StoryEffects.fromJson(Map<String, dynamic> json) {
    final clue = json['clue'] as Map<String, dynamic>?;
    return StoryEffects(
      traits: (json['traits'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(k, (v as num).toInt())),
      reputation: (json['reputation'] as num?)?.toInt() ?? 0,
      affection: (json['affection'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(k, (v as num).toInt())),
      flags: (json['flags'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(k, v == true)),
      clientOutcome: (json['clientOutcome'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(k, v.toString())),
      fabrics: (json['fabrics'] as num?)?.toInt() ?? 0,
      gems: (json['gems'] as num?)?.toInt() ?? 0,
      clueId: clue?['id'] as String?,
      clueTitle: clue?['title'] as String?,
      clueDescription: clue?['description'] as String?,
    );
  }
}

class ChoiceOption {
  const ChoiceOption({
    required this.id,
    required this.text,
    required this.next,
    this.requires,
    this.isPremium = false,
    this.gemCost = 0,
    this.effects,
  });

  final String id;
  final String text;
  final String next;
  final StoryRequirements? requires;
  final bool isPremium;
  final int gemCost;
  final StoryEffects? effects;

  factory ChoiceOption.fromJson(Map<String, dynamic> json) {
    return ChoiceOption(
      id: json['id'] as String,
      text: json['text'] as String,
      next: json['next'] as String,
      requires: json['requires'] is Map<String, dynamic>
          ? StoryRequirements.fromJson(json['requires'] as Map<String, dynamic>)
          : null,
      isPremium: json['isPremium'] as bool? ?? false,
      gemCost: (json['gemCost'] as num?)?.toInt() ?? 0,
      effects: json['effects'] is Map<String, dynamic>
          ? StoryEffects.fromJson(json['effects'] as Map<String, dynamic>)
          : null,
    );
  }
}

class StylingBranch {
  const StylingBranch({
    required this.minScore,
    required this.next,
    this.effects,
  });

  final int minScore;
  final String next;
  final StoryEffects? effects;

  factory StylingBranch.fromJson(Map<String, dynamic> json) {
    return StylingBranch(
      minScore: (json['minScore'] as num?)?.toInt() ?? 0,
      next: json['next'] as String,
      effects: json['effects'] is Map<String, dynamic>
          ? StoryEffects.fromJson(json['effects'] as Map<String, dynamic>)
          : null,
    );
  }
}

enum StoryNodeType {
  dialogue,
  choice,
  timedChoice,
  clientStyling,
  selfStyling,
  mirrorTransition,
  condition,
  jump,
  setFlag,
  end;

  static StoryNodeType fromString(String value) {
    return StoryNodeType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => StoryNodeType.dialogue,
    );
  }
}

class StoryNode {
  const StoryNode({
    required this.id,
    required this.type,
    this.background,
    this.leftSpeaker,
    this.rightSpeaker,
    this.speaker,
    this.speakerName,
    this.text,
    this.expression = Expression.neutral,
    this.next,
    this.options = const [],
    this.durationSeconds = 10,
    this.timeoutNext,
    this.clientId,
    this.brief,
    this.targetTags = const [],
    this.stylingBranches = const [],
    this.transitionTitle,
    this.transitionSubtitle,
    this.targetBackground,
    this.conditionFlag,
    this.conditionTrait,
    this.conditionMinValue,
    this.thenNext,
    this.elseNext,
    this.effects,
    this.endingTitle,
    this.endingSummary,
  });

  final String id;
  final StoryNodeType type;
  final String? background;
  final String? leftSpeaker;
  final String? rightSpeaker;
  final String? speaker; // 'player', npcId, or 'narrator'
  final String? speakerName;
  final String? text;
  final Expression expression;
  final String? next;
  final List<ChoiceOption> options;
  final int durationSeconds;
  final String? timeoutNext;
  final String? clientId;
  final String? brief;
  final List<StyleTag> targetTags;
  final List<StylingBranch> stylingBranches;
  final String? transitionTitle;
  final String? transitionSubtitle;
  final String? targetBackground;
  final String? conditionFlag;
  final String? conditionTrait;
  final int? conditionMinValue;
  final String? thenNext;
  final String? elseNext;
  final StoryEffects? effects;
  final String? endingTitle;
  final String? endingSummary;

  factory StoryNode.fromJson(Map<String, dynamic> json) {
    return StoryNode(
      id: json['id'] as String,
      type: StoryNodeType.fromString(json['type'] as String),
      background: json['background'] as String?,
      leftSpeaker: json['leftSpeaker'] as String?,
      rightSpeaker: json['rightSpeaker'] as String?,
      speaker: json['speaker'] as String?,
      speakerName: json['speakerName'] as String?,
      text: json['text'] as String?,
      expression: Expression.fromKey(json['expression'] as String?),
      next: json['next'] as String?,
      options: (json['options'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ChoiceOption.fromJson)
          .toList(),
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 10,
      timeoutNext: json['timeoutNext'] as String?,
      clientId: json['clientId'] as String?,
      brief: json['brief'] as String?,
      targetTags: (json['targetTags'] as List<dynamic>? ?? [])
          .map((e) => StyleTag.fromKey(e.toString()))
          .toList(),
      stylingBranches: (json['branches'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(StylingBranch.fromJson)
          .toList(),
      transitionTitle: json['transitionTitle'] as String?,
      transitionSubtitle: json['transitionSubtitle'] as String?,
      targetBackground: json['targetBackground'] as String?,
      conditionFlag: json['flag'] as String?,
      conditionTrait: json['trait'] as String?,
      conditionMinValue: (json['minValue'] as num?)?.toInt(),
      thenNext: json['then'] as String?,
      elseNext: json['else'] as String?,
      effects: json['effects'] is Map<String, dynamic>
          ? StoryEffects.fromJson(json['effects'] as Map<String, dynamic>)
          : null,
      endingTitle: json['endingTitle'] as String?,
      endingSummary: json['endingSummary'] as String?,
    );
  }
}

class ChapterData {
  const ChapterData({
    required this.id,
    required this.number,
    required this.title,
    required this.subtitle,
    required this.synopsis,
    required this.coverBackground,
    required this.startNodeId,
    required this.nodes,
    this.keyCost = 1,
    this.isAvailable = true,
  });

  final String id;
  final int number;
  final String title;
  final String subtitle;
  final String synopsis;
  final String coverBackground;
  final String startNodeId;
  final Map<String, StoryNode> nodes;
  final int keyCost;
  final bool isAvailable;

  factory ChapterData.fromJson(Map<String, dynamic> json) {
    final rawNodes = json['nodes'] as List<dynamic>? ?? [];
    final map = <String, StoryNode>{};
    for (final raw in rawNodes) {
      if (raw is Map<String, dynamic>) {
        final node = StoryNode.fromJson(raw);
        map[node.id] = node;
      }
    }
    return ChapterData(
      id: json['id'] as String,
      number: (json['number'] as num?)?.toInt() ?? 1,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String? ?? '',
      synopsis: json['synopsis'] as String? ?? '',
      coverBackground: json['coverBackground'] as String? ?? 'assets/backgrounds/atolye_13.webp',
      startNodeId: json['startNodeId'] as String,
      nodes: map,
      keyCost: (json['keyCost'] as num?)?.toInt() ?? 1,
      isAvailable: json['isAvailable'] as bool? ?? true,
    );
  }
}
