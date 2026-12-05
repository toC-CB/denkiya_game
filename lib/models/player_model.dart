class PlayerModel {
  final int money;
  final int exp;
  final int level;

  final List<String> tools;

  final List<String> licenses;

  final List<String> clearedMissions;

  final List<String> rewardedMissions;

  const PlayerModel({
    required this.money,
    required this.exp,
    required this.level,
    required this.tools,
    required this.licenses,
    required this.clearedMissions,
    required this.rewardedMissions,
  });

  factory PlayerModel.initial() {
    return const PlayerModel(
      money: 100000,
      exp: 0,
      level: 1,
      tools: [
        'ドライバー',
        'ペンチ',
      ],
      licenses: [],
      clearedMissions: [],
      rewardedMissions: [],
    );
  }
}