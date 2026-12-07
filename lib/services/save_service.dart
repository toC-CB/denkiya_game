import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/job_category.dart';
import '../models/job_evaluation_model.dart';
import '../models/guild_rank.dart';
import '../models/player_model.dart';
import '../models/qualification_model.dart';

class SaveService {
  static Future<void> save(PlayerModel player) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt('money', player.money);
    await prefs.setInt('exp', player.exp);
    await prefs.setInt('level', player.level);
    await prefs.setInt('trust', player.trust);
    await prefs.setString('highestGuildRank', player.highestGuildRank.name);
    await prefs.setString('currentQualification', player.currentQualification);
    await prefs.setInt('ageDays', player.ageDays);
    await prefs.setInt('experienceDays', player.experienceDays);
    await prefs.setInt('stamina', player.stamina);
    await prefs.setInt('actionPoints', player.actionPoints);
    await prefs.setString(
      'qualificationProgress',
      jsonEncode({
        for (final entry in player.qualificationProgress.entries)
          entry.key: {
            'studyDays': entry.value.studyDays,
            'status': entry.value.status.name,
          },
      }),
    );
    await prefs.setStringList(
      'unlockedJobCategories',
      player.unlockedJobCategories.map((category) => category.name).toList(),
    );
    await prefs.setString(
      'toolProficiency',
      jsonEncode(player.toolProficiency),
    );
    await prefs.setInt('startAge', player.startAge);
    await prefs.setInt('ageWeeks', player.ageWeeks);
    await prefs.setInt('experienceWeeks', player.experienceWeeks);
    await prefs.setStringList('tools', player.tools);
    await prefs.setStringList('licenses', player.licenses);
    await prefs.setStringList('clearedMissions', player.clearedMissions);
    await prefs.setStringList('rewardedMissions', player.rewardedMissions);
    await prefs.setString(
      'evaluationHistory',
      jsonEncode(
        player.evaluationHistory.map((evaluation) {
          return evaluation.toJson();
        }).toList(),
      ),
    );
  }

  static Future<PlayerModel> load() async {
    final prefs = await SharedPreferences.getInstance();
    final exp = prefs.getInt('exp') ?? 0;
    final trust = (prefs.getInt('trust') ?? PlayerModel.initialTrust)
        .clamp(PlayerModel.minTrust, PlayerModel.maxTrust)
        .toInt();
    final currentQualification =
        prefs.getString('currentQualification') ?? PlayerModel.noQualification;
    final licenses =
        prefs.getStringList('licenses') ??
        (currentQualification == PlayerModel.noQualification
            ? const <String>[]
            : [currentQualification]);
    final ageDays =
        prefs.getInt('ageDays') ?? (prefs.getInt('ageWeeks') ?? 0) * 7;
    final experienceDays =
        prefs.getInt('experienceDays') ??
        (prefs.getInt('experienceWeeks') ?? 0) * 7;

    return PlayerModel(
      money: prefs.getInt('money') ?? 100000,
      exp: exp,
      level: levelForExperience(exp, licenses),
      trust: trust,
      highestGuildRank: _decodeHighestGuildRank(
        prefs.getString('highestGuildRank') ?? prefs.getString('guildRank'),
      ),
      currentQualification: currentQualification,
      startAge: prefs.getInt('startAge') ?? 18,
      ageDays: ageDays,
      experienceDays: experienceDays,
      stamina: prefs.getInt('stamina') ?? PlayerModel.maxStamina,
      actionPoints: prefs.getInt('actionPoints') ?? PlayerModel.maxActionPoints,
      qualificationProgress: _decodeQualificationProgress(
        prefs.getString('qualificationProgress'),
      ),
      toolProficiency: _decodeToolProficiency(
        prefs.getString('toolProficiency'),
      ),
      unlockedJobCategories: _decodeJobCategories(
        prefs.getStringList('unlockedJobCategories'),
      ),
      tools: prefs.getStringList('tools') ?? ['ドライバー', 'ペンチ'],
      licenses: licenses,
      clearedMissions: prefs.getStringList('clearedMissions') ?? const [],
      rewardedMissions: prefs.getStringList('rewardedMissions') ?? const [],
      evaluationHistory: _decodeEvaluationHistory(
        prefs.getString('evaluationHistory'),
      ),
    );
  }

  static GuildRank _decodeHighestGuildRank(String? value) {
    if (value == null) return GuildRank.apprentice;

    return GuildRank.values.firstWhere(
      (rank) => rank.name == value,
      orElse: () => throw FormatException('未知のギルドランクです: $value'),
    );
  }

  static List<JobEvaluation> _decodeEvaluationHistory(String? value) {
    if (value == null) return const [];

    final decoded = jsonDecode(value);
    if (decoded is! List) {
      throw const FormatException('案件評価履歴の保存形式が不正です。');
    }

    return List.unmodifiable(decoded.map(JobEvaluation.fromJson));
  }

  static Map<String, QualificationProgress> _decodeQualificationProgress(
    String? value,
  ) {
    if (value == null) return const {};

    final decoded = jsonDecode(value);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('資格進捗の保存形式が不正です。');
    }

    final progress = <String, QualificationProgress>{};
    for (final entry in decoded.entries) {
      final record = entry.value;
      if (record is! Map<String, dynamic>) {
        throw const FormatException('資格進捗の項目が不正です。');
      }

      final studyDays = record['studyDays'];
      final statusName = record['status'];
      if (studyDays is! int || studyDays < 0 || statusName is! String) {
        throw const FormatException('資格進捗の日数または状態が不正です。');
      }

      final status = QualificationStatus.values.firstWhere(
        (candidate) => candidate.name == statusName,
        orElse: () => throw FormatException('未知の資格状態です: $statusName'),
      );
      progress[entry.key] = QualificationProgress(
        studyDays: studyDays,
        status: status,
      );
    }

    return Map.unmodifiable(progress);
  }

  static Map<String, int> _decodeToolProficiency(String? value) {
    if (value == null) return const {};

    final decoded = jsonDecode(value);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('工具熟練度の保存形式が不正です。');
    }

    final proficiency = <String, int>{};
    for (final entry in decoded.entries) {
      final level = entry.value;
      if (level is! int ||
          level < 0 ||
          level > PlayerModel.maxToolProficiency) {
        throw FormatException('工具熟練度が不正です: ${entry.key}');
      }

      proficiency[entry.key] = level;
    }

    return Map.unmodifiable(proficiency);
  }

  static List<JobCategory> _decodeJobCategories(List<String>? values) {
    if (values == null) return const [];

    return List.unmodifiable(
      values.map((value) {
        for (final category in JobCategory.values) {
          if (category.name == value) return category;
        }

        throw FormatException('未知の案件カテゴリです: $value');
      }),
    );
  }
}
