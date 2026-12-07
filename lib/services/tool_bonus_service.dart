import '../data/tool_effect_repository.dart';
import '../models/player_model.dart';
import '../models/stage_model.dart';
import '../models/tool_effect_model.dart';

class ToolBonusService {
  static const maxRewardBonusPercent = 50;
  static const maxExpBonusPercent = 50;

  final List<ToolEffect> effects;

  const ToolBonusService({this.effects = ToolEffectRepository.effects});

  ToolBonus calculate({
    required Iterable<String> ownedTools,
    required Map<String, int> toolProficiency,
    required StageModel? stage,
  }) {
    if (stage == null) return ToolBonus.none;

    final ownedToolNames = ownedTools.toSet();
    var rewardBonusPercent = 0;
    var expBonusPercent = 0;

    for (final effect in effects) {
      if (!ownedToolNames.contains(effect.toolName) ||
          !_appliesToStage(effect, stage)) {
        continue;
      }

      final proficiency = (toolProficiency[effect.toolName] ?? 0)
          .clamp(0, PlayerModel.maxToolProficiency)
          .toInt();
      rewardBonusPercent += _amplify(effect.rewardBonusPercent, proficiency);
      expBonusPercent += _amplify(effect.expBonusPercent, proficiency);
    }

    return ToolBonus(
      rewardBonusPercent: rewardBonusPercent
          .clamp(0, maxRewardBonusPercent)
          .toInt(),
      expBonusPercent: expBonusPercent.clamp(0, maxExpBonusPercent).toInt(),
    );
  }

  bool _appliesToStage(ToolEffect effect, StageModel stage) {
    final effectStageId = effect.stageId;
    if (effectStageId != null) return effectStageId == stage.id;

    return effect.category == stage.category;
  }

  int _amplify(int basePercent, int proficiency) {
    return basePercent +
        basePercent * proficiency ~/ (PlayerModel.maxToolProficiency * 2);
  }
}
