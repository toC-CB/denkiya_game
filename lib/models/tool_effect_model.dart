import 'job_category.dart';

class ToolEffect {
  final String toolName;
  final JobCategory? category;
  final String? stageId;
  final int rewardBonusPercent;
  final int expBonusPercent;

  const ToolEffect({
    required this.toolName,
    this.category,
    this.stageId,
    this.rewardBonusPercent = 0,
    this.expBonusPercent = 0,
  }) : assert((category == null) != (stageId == null)),
       assert(rewardBonusPercent >= 0),
       assert(expBonusPercent >= 0);
}

class ToolBonus {
  static const none = ToolBonus();

  final int rewardBonusPercent;
  final int expBonusPercent;

  const ToolBonus({this.rewardBonusPercent = 0, this.expBonusPercent = 0});

  int applyToReward(int amount) {
    return amount + amount * rewardBonusPercent ~/ 100;
  }

  int applyToExp(int amount) {
    return amount + amount * expBonusPercent ~/ 100;
  }
}
