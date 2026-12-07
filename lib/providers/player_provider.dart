import 'package:flutter/foundation.dart';

import '../data/exam_repository.dart';
import '../data/qualification_repository.dart';
import '../data/stage_repository.dart';
import '../models/job_category.dart';
import '../models/exam_question_model.dart';
import '../models/job_evaluation_model.dart';
import '../models/guild_rank.dart';
import '../models/player_model.dart';
import '../models/qualification_model.dart';
import '../models/stage_model.dart';
import '../services/tool_bonus_service.dart';
import '../services/guild_rank_service.dart';
import '../services/save_service.dart';
import '../services/tool_proficiency_service.dart';

class PlayerProvider extends ChangeNotifier {
  final ToolBonusService toolBonusService;

  PlayerModel _player = PlayerModel.initial();

  PlayerProvider({this.toolBonusService = const ToolBonusService()});

  PlayerModel get player => _player;

  int get money => _player.money;

  int get exp => _player.exp;

  int get level => _player.level;

  int get trust => _player.trust;

  GuildRank get highestGuildRank => _player.highestGuildRank;

  String get currentQualification => _player.currentQualification;

  List<QualificationModel> get qualifications =>
      QualificationRepository.qualifications;

  int get stamina => _player.stamina;

  int get actionPoints => _player.actionPoints;

  int get maxStamina => PlayerModel.maxStamina;

  int get maxActionPoints => PlayerModel.maxActionPoints;

  int get maxToolProficiency => PlayerModel.maxToolProficiency;

  String get ageDisplay => _player.ageDisplay;

  String get experienceDisplay => _player.experienceDisplay;

  List<String> get tools => List.unmodifiable(_player.tools);

  int toolProficiencyFor(String toolName) {
    return _player.toolProficiencyFor(toolName);
  }

  QualificationModel qualificationById(String qualificationId) {
    return QualificationRepository.byId(qualificationId);
  }

  List<ExamQuestionModel> examQuestionsFor(String qualificationId) {
    return switch (qualificationId) {
      QualificationRepository.secondClassElectricianId =>
        ExamRepository.secondClassElectricianQuestions,
      QualificationRepository.secondClassElectricalConstructionManagementId =>
        ExamRepository.secondClassElectricalConstructionManagementQuestions,
      QualificationRepository
          .secondClassTelecommunicationConstructionManagementId =>
        ExamRepository
            .secondClassTelecommunicationConstructionManagementQuestions,
      _ => const [],
    };
  }

  bool supportsQualificationExam(String qualificationId) {
    return examQuestionsFor(qualificationId).isNotEmpty;
  }

  List<JobCategory> categoriesUnlockedByQualification(
    String qualificationName,
  ) {
    return QualificationRepository.categoriesUnlockedBy([qualificationName]);
  }

  List<StageModel> get availableStages => StageRepository.stages
      .where((stage) => _player.unlockedJobCategories.contains(stage.category))
      .toList(growable: false);

  bool meetsRequiredGuildRank(StageModel stage) {
    return _player.highestGuildRank.index >= stage.requiredGuildRank.index;
  }

  bool canAccessStage(StageModel stage) {
    return meetsRequiredGuildRank(stage) &&
        _player.level >= stage.requiredLevel &&
        (stage.requiredTool == null ||
            _player.tools.contains(stage.requiredTool)) &&
        (stage.requiredQualification == null ||
            _player.licenses.contains(stage.requiredQualification));
  }

  Future<void> load() async {
    final savedPlayer = await SaveService.load();
    final restoredPlayer = savedPlayer.copyWith(
      highestGuildRank: GuildRankService.highestGuildRankAfterUpdate(
        highestGuildRank: savedPlayer.highestGuildRank,
        level: savedPlayer.level,
        trust: savedPlayer.trust,
      ),
      unlockedJobCategories: _unlockedCategoriesFor(
        savedPlayer.unlockedJobCategories,
        savedPlayer.licenses,
      ),
    );
    if (restoredPlayer.highestGuildRank != savedPlayer.highestGuildRank ||
        !listEquals(
          restoredPlayer.unlockedJobCategories,
          savedPlayer.unlockedJobCategories,
        )) {
      await SaveService.save(restoredPlayer);
    }
    _player = restoredPlayer;
    notifyListeners();
  }

  Future<void> save() async {
    await SaveService.save(_player);
  }

  bool hasTool(String toolName) {
    return _player.tools.contains(toolName);
  }

  Future<bool> buyTool({required String toolName, required int price}) async {
    if (price < 0 ||
        _player.money < price ||
        _player.tools.contains(toolName)) {
      return false;
    }

    final updatedPlayer = _player.copyWith(
      money: _player.money - price,
      tools: [..._player.tools, toolName],
    );

    await _savePlayer(updatedPlayer);
    return true;
  }

  Future<JobEvaluation?> awardReward({
    required int money,
    required int exp,
    String? jobId,
    int incorrectAttempts = 0,
  }) async {
    if (money < 0 || exp < 0) {
      throw ArgumentError('報酬は0以上で指定してください。');
    }
    if (incorrectAttempts < 0) {
      throw ArgumentError.value(
        incorrectAttempts,
        'incorrectAttempts',
        '誤答回数は0以上で指定してください。',
      );
    }
    if (jobId == null && incorrectAttempts != 0) {
      throw ArgumentError('誤答回数を記録する場合は案件IDが必要です。');
    }
    if (jobId != null && jobId.trim().isEmpty) {
      throw ArgumentError.value(jobId, 'jobId', '案件IDを指定してください。');
    }

    final evaluation = jobId == null
        ? null
        : JobEvaluation(
            jobId: jobId,
            rank: JobEvaluationRank.fromIncorrectAttempts(incorrectAttempts),
            incorrectAttempts: incorrectAttempts,
          );

    final stage = jobId == null ? null : StageRepository.byId(jobId);
    final toolBonus = toolBonusService.calculate(
      ownedTools: _player.tools,
      toolProficiency: _player.toolProficiency,
      stage: stage,
    );
    final rewardedMoney = toolBonus.applyToReward(money);
    final rewardedExp = toolBonus.applyToExp(exp);
    final toolProficiency = ToolProficiencyService.afterStageClear(
      currentProficiency: _player.toolProficiency,
      ownedTools: _player.tools,
      requiredTool: stage?.requiredTool,
    );
    final totalExp = _player.exp + rewardedExp;
    final updatedPlayer = _player.copyWith(
      money: _player.money + rewardedMoney,
      exp: totalExp,
      toolProficiency: toolProficiency,
      trust: _clampTrust(_player.trust + 1),
      level: levelForExperience(totalExp, _player.licenses),
      evaluationHistory: evaluation == null
          ? _player.evaluationHistory
          : [..._player.evaluationHistory, evaluation],
    );

    await _savePlayer(updatedPlayer);
    return evaluation;
  }

  Future<void> addTrust(int value) async {
    final updatedPlayer = _player.copyWith(
      trust: _clampTrust(_player.trust + value),
    );

    await _savePlayer(updatedPlayer);
  }

  Future<void> advanceWeeks({
    required int weeks,
    bool addExperience = true,
  }) async {
    if (weeks < 0) {
      throw ArgumentError.value(weeks, 'weeks', '0以上を指定してください。');
    }

    await advanceDays(days: weeks * 7, addExperience: addExperience);
  }

  Future<void> advanceDays({
    required int days,
    bool addExperience = true,
  }) async {
    if (days < 0) {
      throw ArgumentError.value(days, 'days', '0以上を指定してください。');
    }
    if (days == 0) return;

    final updatedPlayer = _player.copyWith(
      ageDays: _player.ageDays + days,
      experienceDays: _player.experienceDays + (addExperience ? days : 0),
    );

    await _savePlayer(updatedPlayer);
  }

  Future<bool> studyQualification({required String qualificationId}) async {
    final qualification = QualificationRepository.byId(qualificationId);
    final progress = _player.progressFor(qualificationId);
    if (progress.status == QualificationStatus.acquired ||
        _player.stamina < PlayerModel.studyStaminaCost ||
        _player.actionPoints < PlayerModel.studyActionPointCost) {
      return false;
    }

    final studyDays = progress.studyDays + 1;
    final status = switch (progress.status) {
      QualificationStatus.registered => QualificationStatus.registered,
      QualificationStatus.acquired => QualificationStatus.acquired,
      _ =>
        studyDays >= qualification.minimumStudyDays
            ? QualificationStatus.examReady
            : QualificationStatus.studying,
    };
    final updatedProgress = {
      ..._player.qualificationProgress,
      qualificationId: QualificationProgress(
        studyDays: studyDays,
        status: status,
      ),
    };
    final updatedPlayer = _player.copyWith(
      ageDays: _player.ageDays + 1,
      stamina: _player.stamina - PlayerModel.studyStaminaCost,
      actionPoints: _player.actionPoints - PlayerModel.studyActionPointCost,
      qualificationProgress: updatedProgress,
    );

    await _savePlayer(updatedPlayer);
    return true;
  }

  Future<bool> registerQualificationExam({
    required String qualificationId,
  }) async {
    final qualification = QualificationRepository.byId(qualificationId);
    final progress = _player.progressFor(qualificationId);
    if (progress.status != QualificationStatus.examReady ||
        progress.studyDays < qualification.minimumStudyDays ||
        _player.money < qualification.examFee) {
      return false;
    }

    final updatedProgress = {
      ..._player.qualificationProgress,
      qualificationId: QualificationProgress(
        studyDays: progress.studyDays,
        status: QualificationStatus.registered,
      ),
    };
    final updatedPlayer = _player.copyWith(
      money: _player.money - qualification.examFee,
      qualificationProgress: updatedProgress,
    );

    await _savePlayer(updatedPlayer);
    return true;
  }

  Future<bool> submitQualificationExam({
    required String qualificationId,
    required int correctAnswers,
  }) async {
    final qualification = QualificationRepository.byId(qualificationId);
    final questions = examQuestionsFor(qualificationId);
    if (questions.isEmpty) {
      throw ArgumentError.value(
        qualificationId,
        'qualificationId',
        'この資格の試験は登録されていません。',
      );
    }

    final progress = _player.progressFor(qualificationId);
    if (progress.status != QualificationStatus.registered) {
      throw StateError('受験申込済みの場合のみ試験を受けられます。');
    }
    if (correctAnswers < 0 || correctAnswers > questions.length) {
      throw ArgumentError.value(
        correctAnswers,
        'correctAnswers',
        '正解数は0から${questions.length}の範囲で指定してください。',
      );
    }
    if (correctAnswers < ExamRepository.passingScore) return false;

    final updatedProgress = {
      ..._player.qualificationProgress,
      qualificationId: QualificationProgress(
        studyDays: progress.studyDays,
        status: QualificationStatus.acquired,
      ),
    };
    final updatedPlayer = _grantQualification(
      _player.copyWith(qualificationProgress: updatedProgress),
      qualification,
    );

    await _savePlayer(updatedPlayer);
    return true;
  }

  Future<bool> submitSecondClassElectricianExam({required int correctAnswers}) {
    return submitQualificationExam(
      qualificationId: QualificationRepository.secondClassElectricianId,
      correctAnswers: correctAnswers,
    );
  }

  Future<void> sleep() async {
    final updatedPlayer = _player.copyWith(
      ageDays: _player.ageDays + 1,
      stamina: PlayerModel.maxStamina,
      actionPoints: PlayerModel.maxActionPoints,
    );

    await _savePlayer(updatedPlayer);
  }

  Future<void> _savePlayer(PlayerModel updatedPlayer) async {
    final promotedPlayer = updatedPlayer.copyWith(
      highestGuildRank: GuildRankService.highestGuildRankAfterUpdate(
        highestGuildRank: updatedPlayer.highestGuildRank,
        level: updatedPlayer.level,
        trust: updatedPlayer.trust,
      ),
    );
    await SaveService.save(promotedPlayer);
    _player = promotedPlayer;
    notifyListeners();
  }

  int _clampTrust(int value) {
    return value.clamp(PlayerModel.minTrust, PlayerModel.maxTrust).toInt();
  }

  PlayerModel _grantQualification(
    PlayerModel player,
    QualificationModel qualification,
  ) {
    final licenses = player.licenses.contains(qualification.name)
        ? player.licenses
        : [...player.licenses, qualification.name];

    return player.copyWith(
      licenses: licenses,
      currentQualification: qualification.name,
      unlockedJobCategories: _unlockedCategoriesFor(
        player.unlockedJobCategories,
        licenses,
      ),
      level: levelForExperience(player.exp, licenses),
    );
  }

  List<JobCategory> _unlockedCategoriesFor(
    Iterable<JobCategory> currentCategories,
    Iterable<String> licenses,
  ) {
    final unlockedCategories = currentCategories.toSet();
    unlockedCategories.addAll(
      QualificationRepository.categoriesUnlockedBy(licenses),
    );
    return List.unmodifiable(unlockedCategories);
  }
}
