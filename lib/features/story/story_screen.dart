import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/save/save_service.dart';
import '../../core/theme/app_theme.dart';
import '../../models/appearance_item.dart';
import '../../models/layer_type.dart';
import '../../models/player_character.dart';
import '../../models/story_models.dart';
import '../../shared/widgets/character_view.dart';
import '../styling/styling_screen.dart';

class StoryScreen extends ConsumerStatefulWidget {
  const StoryScreen({super.key, required this.chapterId});

  final String chapterId;

  @override
  ConsumerState<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends ConsumerState<StoryScreen>
    with TickerProviderStateMixin {
  String? _currentNodeId;
  String _currentBackground = 'assets/backgrounds/liman_kenti.webp';
  String? _leftSpeakerId;
  String? _rightSpeakerId;
  final Map<String, PlayerCharacter> _styledNpcs = {};

  // Typewriter state
  Timer? _typeTimer;
  String _fullText = '';
  String _visibleText = '';
  bool _textFinished = true;

  // Timed choice state
  Timer? _choiceTimer;
  double _choiceRemainingMs = 0;
  double _choiceTotalMs = 1;

  // Mirror transition state
  bool _inMirrorTransition = false;
  late final AnimationController _mirrorController;

  @override
  void initState() {
    super.initState();
    _mirrorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
  }

  @override
  void dispose() {
    _typeTimer?.cancel();
    _choiceTimer?.cancel();
    _mirrorController.dispose();
    super.dispose();
  }

  void _enterNode(ChapterData chapter, String nodeId) {
    _typeTimer?.cancel();
    _choiceTimer?.cancel();

    final node = chapter.nodes[nodeId];
    if (node == null) return;

    // Auto-save progress
    ref.read(gameStateProvider.notifier).setActiveStory(chapter.id, nodeId);

    // Handle silent control nodes immediately
    if (node.type == StoryNodeType.setFlag) {
      ref
          .read(gameStateProvider.notifier)
          .applyEffects(node.effects, chapterId: chapter.id);
      if (node.next != null) {
        _enterNode(chapter, node.next!);
      }
      return;
    }

    if (node.type == StoryNodeType.jump) {
      if (node.next != null) {
        _enterNode(chapter, node.next!);
      }
      return;
    }

    if (node.type == StoryNodeType.condition) {
      final state = ref.read(gameStateProvider);
      bool passed = true;
      if (node.conditionFlag != null) {
        passed = state.flags[node.conditionFlag!] == true;
      } else if (node.conditionTrait != null) {
        final val = state.traits[node.conditionTrait!] ?? 0;
        passed = val >= (node.conditionMinValue ?? 1);
      }
      final target = passed ? node.thenNext : node.elseNext;
      if (target != null) {
        _enterNode(chapter, target);
      }
      return;
    }

    // Apply any node-level effects (e.g., on end or dialogue)
    if (node.effects != null &&
        node.type != StoryNodeType.choice &&
        node.type != StoryNodeType.timedChoice) {
      ref
          .read(gameStateProvider.notifier)
          .applyEffects(node.effects, chapterId: chapter.id);
    }

    if (node.type == StoryNodeType.end) {
      ref.read(gameStateProvider.notifier).markChapterCompleted(chapter.id);
    }

    setState(() {
      _currentNodeId = nodeId;
      if (node.background != null) {
        _currentBackground = node.background!;
      }
      if (node.leftSpeaker != null) {
        _leftSpeakerId = node.leftSpeaker!.isEmpty ? null : node.leftSpeaker;
      }
      if (node.rightSpeaker != null) {
        _rightSpeakerId = node.rightSpeaker!.isEmpty ? null : node.rightSpeaker;
      }
      _inMirrorTransition = node.type == StoryNodeType.mirrorTransition;
    });

    // Start typewriter for dialogue / choice / timedChoice prompt text
    if (node.text != null && node.text!.isNotEmpty) {
      final playerName = ref.read(gameStateProvider).player.name;
      final resolved = node.text!.replaceAll(
        '{playerName}',
        playerName.isEmpty ? 'Alya' : playerName,
      );
      _startTypewriter(resolved);
    } else {
      _fullText = '';
      _visibleText = '';
      _textFinished = true;
    }

    if (node.type == StoryNodeType.timedChoice) {
      _startChoiceTimer(chapter, node);
    }

    if (node.type == StoryNodeType.mirrorTransition) {
      _mirrorController.forward(from: 0).then((_) {
        if (!mounted) return;
        if (node.targetBackground != null) {
          setState(() => _currentBackground = node.targetBackground!);
        }
        if (node.next != null) {
          _enterNode(chapter, node.next!);
        }
      });
    }
  }

  void _startTypewriter(String text) {
    _typeTimer?.cancel();
    _fullText = text;
    _visibleText = '';
    _textFinished = false;
    int idx = 0;

    _typeTimer = Timer.periodic(const Duration(milliseconds: 22), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (idx >= _fullText.length) {
        timer.cancel();
        setState(() {
          _visibleText = _fullText;
          _textFinished = true;
        });
        return;
      }
      idx++;
      setState(() => _visibleText = _fullText.substring(0, idx));
    });
  }

  void _startChoiceTimer(ChapterData chapter, StoryNode node) {
    _choiceTimer?.cancel();
    _choiceTotalMs = (node.durationSeconds * 1000).toDouble();
    _choiceRemainingMs = _choiceTotalMs;

    _choiceTimer = Timer.periodic(const Duration(milliseconds: 60), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _choiceRemainingMs -= 60);
      if (_choiceRemainingMs <= 0) {
        timer.cancel();
        final fallback = node.timeoutNext ??
            (node.options.isNotEmpty ? node.options.last.next : node.next);
        if (fallback != null) {
          _enterNode(chapter, fallback);
        }
      }
    });
  }

  void _onDialogueTap(ChapterData chapter, StoryNode node) {
    if (!_textFinished) {
      _typeTimer?.cancel();
      setState(() {
        _visibleText = _fullText;
        _textFinished = true;
      });
      return;
    }
    if (node.type == StoryNodeType.dialogue && node.next != null) {
      _enterNode(chapter, node.next!);
    }
  }

  void _selectChoice(ChapterData chapter, ChoiceOption option) {
    final notifier = ref.read(gameStateProvider.notifier);
    if (!notifier.meetsRequirements(option.requires)) return;

    if (option.isPremium && option.gemCost > 0) {
      final paid = notifier.spendGems(option.gemCost);
      if (!paid) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Yeterli elmasın yok!'),
            backgroundColor: AppColors.dangerCrimson,
          ),
        );
        return;
      }
    }

    _choiceTimer?.cancel();
    notifier.applyEffects(option.effects, chapterId: chapter.id);
    _enterNode(chapter, option.next);
  }

  PlayerCharacter? _resolveCharacter(
    String? id,
    PlayerCharacter player,
    Map<String, PlayerCharacter> npcs,
  ) {
    if (id == null || id.isEmpty || id == 'narrator') return null;
    if (id == 'player') return player;
    return _styledNpcs[id] ?? npcs[id];
  }

  @override
  Widget build(BuildContext context) {
    final chapterAsync = ref.watch(chapterProvider(widget.chapterId));
    final catalogAsync = ref.watch(itemCatalogProvider);
    final npcsAsync = ref.watch(npcCatalogProvider);
    final save = ref.watch(gameStateProvider);

    return Scaffold(
      backgroundColor: AppColors.midnightNavy,
      body: chapterAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Text('Bölüm yüklenemedi: $e',
              style: const TextStyle(color: Colors.white)),
        ),
        data: (chapter) {
          return catalogAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('$e')),
            data: (catalog) {
              return npcsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('$e')),
                data: (npcs) {
                  if (_currentNodeId == null) {
                    final resumeId = (save.activeChapterId == chapter.id &&
                            save.activeNodeId != null &&
                            chapter.nodes.containsKey(save.activeNodeId))
                        ? save.activeNodeId!
                        : chapter.startNodeId;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted && _currentNodeId == null) {
                        _enterNode(chapter, resumeId);
                      }
                    });
                    return const Center(child: CircularProgressIndicator());
                  }

                  final node = chapter.nodes[_currentNodeId!]!;

                  // Styling screens take over cleanly
                  if (node.type == StoryNodeType.clientStyling ||
                      node.type == StoryNodeType.selfStyling) {
                    final isSelf = node.type == StoryNodeType.selfStyling;
                    final target = isSelf
                        ? save.player
                        : (_styledNpcs[node.clientId] ??
                            npcs[node.clientId] ??
                            PlayerCharacter.neutralBase(name: 'Müşteri'));
                    return StylingOverlay(
                      targetCharacter: target,
                      catalog: catalog,
                      brief: node.brief ?? 'Müşterin için unutulmaz bir tasarım yap.',
                      targetTags: node.targetTags,
                      isSelfStyling: isSelf,
                      onConfirm: (result) {
                        if (isSelf) {
                          ref
                              .read(gameStateProvider.notifier)
                              .savePlayerCharacter(result.character);
                        } else if (node.clientId != null) {
                          _styledNpcs[node.clientId!] = result.character;
                        }
                        // Pick best matching branch by score
                        final branches = List<StylingBranch>.from(node.stylingBranches)
                          ..sort((a, b) => b.minScore.compareTo(a.minScore));
                        StylingBranch? chosen;
                        for (final b in branches) {
                          if (result.score >= b.minScore) {
                            chosen = b;
                            break;
                          }
                        }
                        chosen ??= branches.isNotEmpty ? branches.last : null;
                        if (chosen != null) {
                          ref
                              .read(gameStateProvider.notifier)
                              .applyEffects(chosen.effects, chapterId: chapter.id);
                          _enterNode(chapter, chosen.next);
                        } else if (node.next != null) {
                          _enterNode(chapter, node.next!);
                        }
                      },
                    );
                  }

                  return _buildScene(
                    context: context,
                    chapter: chapter,
                    node: node,
                    catalog: catalog,
                    npcs: npcs,
                    save: save,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildScene({
    required BuildContext context,
    required ChapterData chapter,
    required StoryNode node,
    required Map<String, AppearanceItem> catalog,
    required Map<String, PlayerCharacter> npcs,
    required dynamic save,
  }) {
    final leftChar = _resolveCharacter(_leftSpeakerId, save.player, npcs);
    final rightChar = _resolveCharacter(_rightSpeakerId, save.player, npcs);
    final leftActive = node.speaker != null && node.speaker == _leftSpeakerId;
    final rightActive = node.speaker != null && node.speaker == _rightSpeakerId;

    String speakerLabel = '';
    if (node.speakerName != null && node.speakerName!.isNotEmpty) {
      speakerLabel = node.speakerName!;
    } else if (node.speaker == 'player') {
      speakerLabel = save.player.name.isEmpty ? 'Alya' : save.player.name;
    } else if (node.speaker != null && node.speaker != 'narrator') {
      speakerLabel = npcs[node.speaker]?.name ?? node.speaker!;
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. Background with smooth crossfade
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 550),
          child: Image.asset(
            _currentBackground,
            key: ValueKey(_currentBackground),
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
        ),

        // Atmospheric vignette
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.midnightNavy.withValues(alpha: 0.55),
                Colors.transparent,
                AppColors.midnightNavy.withValues(alpha: 0.78),
              ],
              stops: const [0.0, 0.4, 1.0],
            ),
          ),
        ),

        // 2. Characters (Left & Right, active speaker highlighted)
        if (!_inMirrorTransition && node.type != StoryNodeType.end)
          Positioned.fill(
            top: 86,
            bottom: 130,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (leftChar != null)
                  Expanded(
                    child: AnimatedScale(
                      scale: leftActive ? 1.05 : 0.94,
                      duration: const Duration(milliseconds: 240),
                      child: AnimatedOpacity(
                        opacity: leftActive || !rightActive ? 1.0 : 0.55,
                        duration: const Duration(milliseconds: 240),
                        child: CharacterView(
                          character: leftChar,
                          catalog: catalog,
                          expression: leftActive
                              ? node.expression
                              : Expression.neutral,
                        ),
                      ),
                    ),
                  ),
                if (rightChar != null)
                  Expanded(
                    child: AnimatedScale(
                      scale: rightActive ? 1.05 : 0.94,
                      duration: const Duration(milliseconds: 240),
                      child: AnimatedOpacity(
                        opacity: rightActive || !leftActive ? 1.0 : 0.55,
                        duration: const Duration(milliseconds: 240),
                        child: CharacterView(
                          character: rightChar,
                          catalog: catalog,
                          expression: rightActive
                              ? node.expression
                              : Expression.neutral,
                          mirrorHorizontally: true,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

        // 3. Top HUD: Back button + Traits + Reputation + Gems
        SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                children: [
                  IconButton(
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.midnightNavy.withValues(alpha: 0.72),
                    ),
                    icon: const Icon(Icons.home_outlined, color: AppColors.parchment),
                    onPressed: () => context.go('/menu'),
                  ),
                  const Spacer(),
                  _HudPill(
                    icon: Icons.local_fire_department,
                    label: '${save.traits['brave'] ?? 0}',
                    tooltip: 'Cesur',
                  ),
                  const SizedBox(width: 5),
                  _HudPill(
                    icon: Icons.auto_awesome,
                    label: '${save.traits['elegant'] ?? 0}',
                    tooltip: 'Zarif',
                  ),
                  const SizedBox(width: 5),
                  _HudPill(
                    icon: Icons.bolt,
                    label: '${save.traits['rebel'] ?? 0}',
                    tooltip: 'Asi',
                  ),
                  const SizedBox(width: 5),
                  _HudPill(
                    icon: Icons.workspace_premium,
                    label: '${save.reputation}',
                    tooltip: 'İtibar',
                    highlight: true,
                  ),
                  const SizedBox(width: 5),
                  _HudPill(
                    icon: Icons.diamond_outlined,
                    label: '${save.gems}',
                    tooltip: 'Elmas',
                  ),
                ],
              ),
            ),
          ),
        ),

        // 4. Mirror Transition Overlay
        if (_inMirrorTransition)
          AnimatedBuilder(
            animation: _mirrorController,
            builder: (context, _) {
              final t = _mirrorController.value;
              final opacity = t < 0.5 ? t * 2 : (1 - t) * 2;
              return Container(
                color: AppColors.midnightNavy.withValues(alpha: 0.85 * opacity.clamp(0.25, 1.0)),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Transform.scale(
                        scale: 0.8 + t * 0.4,
                        child: Container(
                          width: 140,
                          height: 220,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(70),
                            border: Border.all(color: AppColors.antiqueGold, width: 4),
                            gradient: RadialGradient(
                              colors: [
                                AppColors.mirrorGlow.withValues(alpha: 0.9),
                                AppColors.velvetBurgundy.withValues(alpha: 0.5),
                                Colors.transparent,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.mirrorGlow.withValues(alpha: 0.7),
                                blurRadius: 40,
                                spreadRadius: 8,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.auto_fix_high,
                            size: 48,
                            color: AppColors.parchment,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        node.transitionTitle ?? 'Ayna Uyanıyor...',
                        style: const TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.antiqueGoldLight,
                        ),
                      ),
                      if (node.transitionSubtitle != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          node.transitionSubtitle!,
                          style: const TextStyle(
                            color: AppColors.parchment,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),

        // 5. Chapter End Card
        if (node.type == StoryNodeType.end)
          Center(
            child: Container(
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.parchment,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.antiqueGold, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.45),
                    blurRadius: 24,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.auto_awesome,
                    color: AppColors.velvetBurgundy,
                    size: 40,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    node.endingTitle ?? 'Bölüm Tamamlandı',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.velvetBurgundy,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    node.endingSummary ?? '',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14, height: 1.5),
                  ),
                  if (node.effects?.clueTitle != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.midnightNavy,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.antiqueGold),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search, color: AppColors.antiqueGoldLight),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'İpucu Kazanıldı: ${node.effects!.clueTitle}',
                                  style: const TextStyle(
                                    color: AppColors.antiqueGoldLight,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                if (node.effects?.clueDescription != null)
                                  Text(
                                    node.effects!.clueDescription!,
                                    style: const TextStyle(
                                      color: AppColors.parchment,
                                      fontSize: 12,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => context.go('/atelier'),
                      icon: const Icon(Icons.storefront_outlined),
                      label: const Text('Atölye 13\'e Dön'),
                    ),
                  ),
                ],
              ),
            ),
          ),

        // 6. Bottom Dialogue & Choices Box
        if (!_inMirrorTransition && node.type != StoryNodeType.end)
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Choice buttons above dialogue box
                    if (node.type == StoryNodeType.choice ||
                        node.type == StoryNodeType.timedChoice) ...[
                      if (node.type == StoryNodeType.timedChoice)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: (_choiceRemainingMs / _choiceTotalMs)
                                  .clamp(0.0, 1.0),
                              minHeight: 8,
                              backgroundColor: Colors.black54,
                              color: _choiceRemainingMs < 3500
                                  ? AppColors.dangerCrimson
                                  : AppColors.antiqueGold,
                            ),
                          ),
                        ),
                      ...node.options.map((opt) {
                        final unlocked = ref
                            .read(gameStateProvider.notifier)
                            .meetsRequirements(opt.requires);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _ChoiceButton(
                            option: opt,
                            unlocked: unlocked,
                            onTap: () => _selectChoice(chapter, opt),
                          ),
                        );
                      }),
                    ],

                    // Dialogue card
                    GestureDetector(
                      onTap: () => _onDialogueTap(chapter, node),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        decoration: BoxDecoration(
                          color: AppColors.parchment.withValues(alpha: 0.96),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.antiqueGold,
                            width: 1.6,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.35),
                              blurRadius: 16,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (speakerLabel.isNotEmpty)
                              Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.velvetBurgundy,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  speakerLabel,
                                  style: const TextStyle(
                                    color: AppColors.parchment,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            Text(
                              _visibleText,
                              style: const TextStyle(
                                fontSize: 15,
                                height: 1.45,
                                color: AppColors.charcoalInk,
                              ),
                            ),
                            if (node.type == StoryNodeType.dialogue &&
                                _textFinished)
                              const Align(
                                alignment: Alignment.bottomRight,
                                child: Padding(
                                  padding: EdgeInsets.only(top: 6),
                                  child: Text(
                                    'Devam etmek için dokun ▸',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.velvetBurgundy,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _HudPill extends StatelessWidget {
  const _HudPill({
    required this.icon,
    required this.label,
    required this.tooltip,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final String tooltip;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: highlight
              ? AppColors.velvetBurgundy.withValues(alpha: 0.9)
              : AppColors.midnightNavy.withValues(alpha: 0.78),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.antiqueGold.withValues(alpha: 0.7),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: AppColors.antiqueGoldLight),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.parchment,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({
    required this.option,
    required this.unlocked,
    required this.onTap,
  });

  final ChoiceOption option;
  final bool unlocked;
  final VoidCallback onTap;

  String? _requirementBadge() {
    final req = option.requires;
    if (req == null || req.isEmpty) return null;
    if (req.minTraits.isNotEmpty) {
      final e = req.minTraits.entries.first;
      final label = switch (e.key) {
        'brave' => 'Cesur',
        'elegant' => 'Zarif',
        'rebel' => 'Asi',
        _ => e.key,
      };
      return '$label ${e.value}+';
    }
    if (req.minReputation != null) {
      return 'İtibar ${req.minReputation}+';
    }
    return 'Özel Koşul';
  }

  @override
  Widget build(BuildContext context) {
    final reqBadge = _requirementBadge();
    final isPremium = option.isPremium && option.gemCost > 0;

    return Material(
      color: !unlocked
          ? Colors.grey.shade700.withValues(alpha: 0.85)
          : (isPremium
              ? AppColors.velvetBurgundy
              : AppColors.midnightNavy.withValues(alpha: 0.92)),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: unlocked ? onTap : null,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: !unlocked
                  ? Colors.grey.shade500
                  : (isPremium
                      ? AppColors.antiqueGoldLight
                      : AppColors.antiqueGold.withValues(alpha: 0.75)),
              width: isPremium ? 1.8 : 1.1,
            ),
          ),
          child: Row(
            children: [
              if (!unlocked)
                const Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: Icon(Icons.lock_outline, size: 18, color: Colors.white70),
                ),
              Expanded(
                child: Text(
                  option.text,
                  style: TextStyle(
                    color: unlocked ? AppColors.parchment : Colors.white60,
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
              ),
              if (reqBadge != null)
                Container(
                  margin: const EdgeInsets.only(left: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: unlocked
                        ? AppColors.emeraldSuccess
                        : Colors.black45,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    reqBadge,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              if (isPremium)
                Container(
                  margin: const EdgeInsets.only(left: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.antiqueGold,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.diamond,
                        size: 12,
                        color: AppColors.midnightNavy,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${option.gemCost}',
                        style: const TextStyle(
                          color: AppColors.midnightNavy,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
