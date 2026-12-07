import 'job_category.dart';
import 'job_evaluation_model.dart';
import 'guild_rank.dart';
import 'qualification_model.dart';

class PlayerModel {
  static const String noQualification = '資格なし';
  static const String secondClassElectrician = '第二種電気工事士';
  static const String firstClassElectrician = '第一種電気工事士';
  static const String secondClassConstructionManagementEngineer = '2級施工管理技士';
  static const String firstClassConstructionManagementEngineer = '1級施工管理技士';
  static const String secondClassElectricalConstructionManagementEngineer =
      '2級電気工事施工管理技士';
  static const String firstClassElectricalConstructionManagementEngineer =
      '1級電気工事施工管理技士';
  static const String
  secondClassTelecommunicationConstructionManagementEngineer = '2級電気通信施工管理技士';
  static const String
  firstClassTelecommunicationConstructionManagementEngineer = '1級電気通信施工管理技士';
  static const int maxStamina = 100;
  static const int maxActionPoints = 100;
  static const int initialTrust = 50;
  static const int minTrust = 0;
  static const int maxTrust = 100;
  static const int maxToolProficiency = 100;
  static const int studyStaminaCost = 5;
  static const int studyActionPointCost = 20;

  final int money;
  final int exp;
  final int level;
  final int trust;
  final GuildRank highestGuildRank;
  final String currentQualification;
  final int startAge;
  final int ageDays;
  final int experienceDays;
  final int stamina;
  final int actionPoints;
  final Map<String, QualificationProgress> qualificationProgress;
  final List<JobCategory> unlockedJobCategories;
  final Map<String, int> toolProficiency;

  final List<String> tools;

  final List<String> licenses;

  final List<String> clearedMissions;

  final List<String> rewardedMissions;

  final List<JobEvaluation> evaluationHistory;

  int get ageWeeks => ageDays ~/ 7;

  int get experienceWeeks => experienceDays ~/ 7;

  int get ageYears => startAge + ageWeeks ~/ 52;

  int get ageMonths => (ageWeeks % 52) * 12 ~/ 52;

  int get experienceYears => experienceWeeks ~/ 52;

  int get experienceMonths => (experienceWeeks % 52) * 12 ~/ 52;

  String get ageDisplay => '$ageYears歳$ageMonthsか月';

  String get experienceDisplay => '$experienceYears年$experienceMonthsか月';

  int get levelCap => maxLevelForQualification(licenses);

  const PlayerModel({
    required this.money,
    required this.exp,
    required this.level,
    this.trust = initialTrust,
    this.highestGuildRank = GuildRank.apprentice,
    this.currentQualification = noQualification,
    this.startAge = 18,
    int ageWeeks = 0,
    int? ageDays,
    int experienceWeeks = 0,
    int? experienceDays,
    this.stamina = maxStamina,
    this.actionPoints = maxActionPoints,
    this.qualificationProgress = const {},
    this.unlockedJobCategories = const [],
    this.toolProficiency = const {},
    required this.tools,
    required this.licenses,
    required this.clearedMissions,
    required this.rewardedMissions,
    this.evaluationHistory = const [],
  }) : ageDays = ageDays ?? ageWeeks * 7,
       experienceDays = experienceDays ?? experienceWeeks * 7;

  QualificationProgress progressFor(String qualificationId) {
    return qualificationProgress[qualificationId] ??
        const QualificationProgress();
  }

  int toolProficiencyFor(String toolName) {
    return toolProficiency[toolName] ?? 0;
  }

  PlayerModel copyWith({
    int? money,
    int? exp,
    int? level,
    int? trust,
    GuildRank? highestGuildRank,
    String? currentQualification,
    int? startAge,
    int? ageDays,
    int? experienceDays,
    int? stamina,
    int? actionPoints,
    Map<String, QualificationProgress>? qualificationProgress,
    List<JobCategory>? unlockedJobCategories,
    Map<String, int>? toolProficiency,
    List<String>? tools,
    List<String>? licenses,
    List<String>? clearedMissions,
    List<String>? rewardedMissions,
    List<JobEvaluation>? evaluationHistory,
  }) {
    return PlayerModel(
      money: money ?? this.money,
      exp: exp ?? this.exp,
      level: level ?? this.level,
      trust: trust ?? this.trust,
      highestGuildRank: highestGuildRank ?? this.highestGuildRank,
      currentQualification: currentQualification ?? this.currentQualification,
      startAge: startAge ?? this.startAge,
      ageDays: ageDays ?? this.ageDays,
      experienceDays: experienceDays ?? this.experienceDays,
      stamina: stamina ?? this.stamina,
      actionPoints: actionPoints ?? this.actionPoints,
      qualificationProgress:
          qualificationProgress ?? this.qualificationProgress,
      unlockedJobCategories:
          unlockedJobCategories ?? this.unlockedJobCategories,
      toolProficiency: toolProficiency ?? this.toolProficiency,
      tools: tools ?? this.tools,
      licenses: licenses ?? this.licenses,
      clearedMissions: clearedMissions ?? this.clearedMissions,
      rewardedMissions: rewardedMissions ?? this.rewardedMissions,
      evaluationHistory: evaluationHistory ?? this.evaluationHistory,
    );
  }

  factory PlayerModel.initial() {
    return const PlayerModel(
      money: 100000,
      exp: 0,
      level: 1,
      trust: initialTrust,
      highestGuildRank: GuildRank.apprentice,
      currentQualification: noQualification,
      toolProficiency: {},
      tools: ['ドライバー', 'ペンチ'],
      licenses: [],
      clearedMissions: [],
      rewardedMissions: [],
      evaluationHistory: [],
    );
  }
}

int maxLevelForQualification(Iterable<String> licenses) {
  var levelCap = 10;

  for (final license in licenses) {
    final licenseLevelCap = switch (license) {
      PlayerModel.secondClassElectrician => 20,
      PlayerModel.firstClassElectrician => 30,
      PlayerModel.secondClassConstructionManagementEngineer ||
      PlayerModel.secondClassElectricalConstructionManagementEngineer ||
      PlayerModel.secondClassTelecommunicationConstructionManagementEngineer =>
        40,
      PlayerModel.firstClassConstructionManagementEngineer ||
      PlayerModel.firstClassElectricalConstructionManagementEngineer ||
      PlayerModel.firstClassTelecommunicationConstructionManagementEngineer =>
        50,
      _ => null,
    };
    if (licenseLevelCap != null && licenseLevelCap > levelCap) {
      levelCap = licenseLevelCap;
    }
  }

  return levelCap;
}

int levelForExperience(int exp, Iterable<String> licenses) {
  final calculatedLevel = exp ~/ 100 + 1;
  final levelCap = maxLevelForQualification(licenses);
  return calculatedLevel > levelCap ? levelCap : calculatedLevel;
}
