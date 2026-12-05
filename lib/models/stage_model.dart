class StageModel {
  final String id;

  final String name;

  final int reward;

  final int exp;

  final int requiredLevel;

  final String? requiredTool;

  const StageModel({
    required this.id,
    required this.name,
    required this.reward,
    required this.exp,
    required this.requiredLevel,
    this.requiredTool,
  });
}