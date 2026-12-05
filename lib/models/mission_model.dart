enum MissionType {
  select,
  drag,
  measurement,
}

class MissionModel {
  final String id;

  final String stageId;

  final MissionType type;

  final String title;

  final String question;

  final List<String> choices;

  final String answer;

  final int rewardMoney;

  final int rewardExp;

  final Map<String, String>?
      measurementValues;

  final List<String>? dragTargets;

  const MissionModel({
    required this.id,
    required this.stageId,
    required this.type,
    required this.title,
    required this.question,
    required this.choices,
    required this.answer,
    required this.rewardMoney,
    required this.rewardExp,
    this.measurementValues,
    this.dragTargets,
  });
}