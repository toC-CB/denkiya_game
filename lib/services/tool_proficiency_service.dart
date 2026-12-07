import '../models/player_model.dart';

class ToolProficiencyService {
  static const proficiencyGainPerClear = 1;

  static Map<String, int> afterStageClear({
    required Map<String, int> currentProficiency,
    required Iterable<String> ownedTools,
    required String? requiredTool,
  }) {
    if (requiredTool == null || !ownedTools.contains(requiredTool)) {
      return currentProficiency;
    }

    final currentLevel = currentProficiency[requiredTool] ?? 0;
    final updatedLevel = (currentLevel + proficiencyGainPerClear)
        .clamp(0, PlayerModel.maxToolProficiency)
        .toInt();
    if (updatedLevel == currentLevel) return currentProficiency;

    return Map.unmodifiable({
      ...currentProficiency,
      requiredTool: updatedLevel,
    });
  }
}
