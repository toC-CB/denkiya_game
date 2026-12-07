import 'package:denkiya_game/models/player_model.dart';
import 'package:denkiya_game/models/job_category.dart';
import 'package:denkiya_game/models/job_evaluation_model.dart';
import 'package:denkiya_game/models/guild_rank.dart';
import 'package:denkiya_game/models/qualification_model.dart';
import 'package:denkiya_game/providers/player_provider.dart';
import 'package:denkiya_game/services/save_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('mission reward updates and persists player state together', () async {
    final provider = PlayerProvider();
    var notifications = 0;
    provider.addListener(() => notifications++);

    await provider.awardReward(money: 250, exp: 100);

    expect(provider.money, 100250);
    expect(provider.exp, 100);
    expect(provider.level, 2);
    expect(provider.trust, 51);
    expect(notifications, 1);

    final restoredProvider = PlayerProvider();
    await restoredProvider.load();

    expect(restoredProvider.money, 100250);
    expect(restoredProvider.exp, 100);
    expect(restoredProvider.level, 2);
    expect(restoredProvider.trust, 51);
  });

  test('job evaluation rank is determined by incorrect attempts', () {
    expect(JobEvaluationRank.fromIncorrectAttempts(0), JobEvaluationRank.S);
    expect(JobEvaluationRank.fromIncorrectAttempts(1), JobEvaluationRank.A);
    expect(JobEvaluationRank.fromIncorrectAttempts(2), JobEvaluationRank.B);
    expect(JobEvaluationRank.fromIncorrectAttempts(3), JobEvaluationRank.C);
    expect(JobEvaluationRank.fromIncorrectAttempts(4), JobEvaluationRank.D);
    expect(JobEvaluationRank.fromIncorrectAttempts(10), JobEvaluationRank.D);
    expect(
      () => JobEvaluationRank.fromIncorrectAttempts(-1),
      throwsArgumentError,
    );
  });

  test(
    'job evaluation is added to history and restored after loading',
    () async {
      final provider = PlayerProvider();

      final evaluation = await provider.awardReward(
        money: 100,
        exp: 20,
        jobId: 'lighting',
        incorrectAttempts: 2,
      );

      expect(evaluation?.rank, JobEvaluationRank.B);
      final savedEvaluation = provider.player.evaluationHistory.single;
      expect(savedEvaluation.jobId, 'lighting');
      expect(savedEvaluation.rank, JobEvaluationRank.B);
      expect(savedEvaluation.incorrectAttempts, 2);

      final restoredProvider = PlayerProvider();
      await restoredProvider.load();

      final restoredEvaluation =
          restoredProvider.player.evaluationHistory.single;
      expect(restoredEvaluation.jobId, 'lighting');
      expect(restoredEvaluation.rank, JobEvaluationRank.B);
      expect(restoredEvaluation.incorrectAttempts, 2);
    },
  );

  test('trust starts at 50 and can be increased', () async {
    final provider = PlayerProvider();

    expect(provider.trust, 50);

    await provider.addTrust(10);

    expect(provider.trust, 60);
  });

  test('trust is clamped to the range 0 through 100', () async {
    await SaveService.save(PlayerModel.initial().copyWith(trust: 95));
    final upperProvider = PlayerProvider();
    await upperProvider.load();
    await upperProvider.addTrust(10);
    expect(upperProvider.trust, 100);

    await SaveService.save(PlayerModel.initial().copyWith(trust: 5));
    final lowerProvider = PlayerProvider();
    await lowerProvider.load();
    await lowerProvider.addTrust(-10);
    expect(lowerProvider.trust, 0);
  });

  test('trust persists and missing legacy data defaults to 50', () async {
    await SaveService.save(PlayerModel.initial().copyWith(trust: 73));

    final restoredProvider = PlayerProvider();
    await restoredProvider.load();

    expect(restoredProvider.trust, 73);

    SharedPreferences.setMockInitialValues({});
    final legacyProvider = PlayerProvider();
    await legacyProvider.load();

    expect(legacyProvider.trust, 50);
  });

  test(
    'legacy save promotes to eligible rank and earned rank is retained',
    () async {
      SharedPreferences.setMockInitialValues({
        'money': 100000,
        'exp': 400,
        'trust': 55,
        'tools': <String>['ドライバー', 'ペンチ'],
      });

      final provider = PlayerProvider();
      await provider.load();

      expect(provider.highestGuildRank, GuildRank.electrician);

      await provider.addTrust(-20);

      expect(provider.highestGuildRank, GuildRank.electrician);

      final restoredProvider = PlayerProvider();
      await restoredProvider.load();
      expect(restoredProvider.highestGuildRank, GuildRank.electrician);
    },
  );

  test('save service migrates the previous guild rank key', () async {
    SharedPreferences.setMockInitialValues({'guildRank': 'electrician'});

    final loadedPlayer = await SaveService.load();
    expect(loadedPlayer.highestGuildRank, GuildRank.electrician);

    await SaveService.save(loadedPlayer);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('highestGuildRank'), 'electrician');

    final restoredPlayer = await SaveService.load();
    expect(restoredPlayer.highestGuildRank, GuildRank.electrician);
  });

  test('tool purchase persists the deduction and ownership', () async {
    final provider = PlayerProvider();

    expect(await provider.buyTool(toolName: '絶縁抵抗計', price: 6000), isTrue);
    expect(provider.money, 94000);
    expect(provider.hasTool('絶縁抵抗計'), isTrue);

    final restoredProvider = PlayerProvider();
    await restoredProvider.load();

    expect(restoredProvider.money, 94000);
    expect(restoredProvider.hasTool('絶縁抵抗計'), isTrue);
  });

  test(
    'save service restores all player lists and recalculates level',
    () async {
      const player = PlayerModel(
        money: 123,
        exp: 250,
        level: 99,
        currentQualification: PlayerModel.secondClassElectrician,
        tools: ['ペンチ'],
        licenses: ['第二種電気工事士'],
        clearedMissions: ['lighting_001'],
        rewardedMissions: ['lighting_001'],
      );

      await SaveService.save(player);
      final restoredPlayer = await SaveService.load();

      expect(restoredPlayer.money, 123);
      expect(restoredPlayer.exp, 250);
      expect(restoredPlayer.level, 3);
      expect(
        restoredPlayer.currentQualification,
        PlayerModel.secondClassElectrician,
      );
      expect(restoredPlayer.tools, ['ペンチ']);
      expect(restoredPlayer.licenses, ['第二種電気工事士']);
      expect(restoredPlayer.clearedMissions, ['lighting_001']);
      expect(restoredPlayer.rewardedMissions, ['lighting_001']);
    },
  );

  test('advanceWeeks persists age and experience weeks', () async {
    final provider = PlayerProvider();
    var notifications = 0;
    provider.addListener(() => notifications++);

    await provider.advanceWeeks(weeks: 156);

    expect(provider.player.ageWeeks, 156);
    expect(provider.player.experienceWeeks, 156);
    expect(provider.player.ageDisplay, '21歳0か月');
    expect(provider.player.experienceDisplay, '3年0か月');
    expect(notifications, 1);

    final restoredProvider = PlayerProvider();
    await restoredProvider.load();

    expect(restoredProvider.player.ageWeeks, 156);
    expect(restoredProvider.player.experienceWeeks, 156);
    expect(restoredProvider.player.ageDisplay, '21歳0か月');
    expect(restoredProvider.player.experienceDisplay, '3年0か月');
  });

  test('advanceWeeks can advance age without adding work experience', () async {
    final provider = PlayerProvider();

    await provider.advanceWeeks(weeks: 52, addExperience: false);

    expect(provider.player.ageWeeks, 52);
    expect(provider.player.experienceWeeks, 0);
    expect(provider.player.ageDisplay, '19歳0か月');
    expect(provider.player.experienceDisplay, '0年0か月');
  });

  test('advanceWeeks rejects negative durations', () async {
    final provider = PlayerProvider();

    await expectLater(provider.advanceWeeks(weeks: -1), throwsArgumentError);
  });

  test('licenses determine the maximum level', () {
    expect(maxLevelForQualification(const []), 10);
    expect(
      maxLevelForQualification(const [PlayerModel.secondClassElectrician]),
      20,
    );
    expect(
      maxLevelForQualification(const [PlayerModel.firstClassElectrician]),
      30,
    );
    expect(
      maxLevelForQualification(const [
        PlayerModel.firstClassElectricalConstructionManagementEngineer,
      ]),
      50,
    );
    expect(
      maxLevelForQualification(const [
        PlayerModel.firstClassElectrician,
        PlayerModel.firstClassTelecommunicationConstructionManagementEngineer,
      ]),
      50,
    );
    expect(
      maxLevelForQualification(const [
        PlayerModel.secondClassElectrician,
        PlayerModel.secondClassElectricalConstructionManagementEngineer,
      ]),
      40,
    );
  });

  test('reward level is capped by the acquired licenses', () async {
    final provider = PlayerProvider();

    await provider.awardReward(money: 0, exp: 10000);

    expect(provider.exp, 10000);
    expect(provider.level, 10);
  });

  test(
    'legacy save migrates current qualification when licenses are missing',
    () async {
      SharedPreferences.setMockInitialValues({
        'money': 0,
        'exp': 10000,
        'currentQualification': PlayerModel.secondClassElectrician,
        'tools': <String>[],
      });
      final restoredPlayer = await SaveService.load();

      expect(
        restoredPlayer.currentQualification,
        PlayerModel.secondClassElectrician,
      );
      expect(restoredPlayer.licenses, [PlayerModel.secondClassElectrician]);
      expect(restoredPlayer.level, 20);
    },
  );

  test('saved licenses take precedence over current qualification', () async {
    const player = PlayerModel(
      money: 0,
      exp: 10000,
      level: 99,
      currentQualification: PlayerModel.firstClassElectrician,
      tools: [],
      licenses: [PlayerModel.secondClassElectrician],
      clearedMissions: [],
      rewardedMissions: [],
    );

    await SaveService.save(player);
    final restoredPlayer = await SaveService.load();

    expect(
      restoredPlayer.currentQualification,
      PlayerModel.firstClassElectrician,
    );
    expect(restoredPlayer.licenses, [PlayerModel.secondClassElectrician]);
    expect(restoredPlayer.level, 20);
  });

  test('unknown license does not raise the default level cap', () {
    expect(maxLevelForQualification(const ['未対応資格']), 10);
  });

  test('unknown license does not reduce a known license level cap', () {
    expect(
      maxLevelForQualification(const [
        PlayerModel.secondClassElectrician,
        '未対応資格',
      ]),
      20,
    );
  });

  test(
    'studying advances one day, consumes resources, and persists progress',
    () async {
      final provider = PlayerProvider();
      final qualificationId = 'second_class_electrician';
      var notifications = 0;
      provider.addListener(() => notifications++);

      expect(
        await provider.studyQualification(qualificationId: qualificationId),
        isTrue,
      );

      final progress = provider.player.progressFor(qualificationId);
      expect(progress.studyDays, 1);
      expect(progress.status, QualificationStatus.studying);
      expect(provider.player.ageDays, 1);
      expect(provider.player.experienceDays, 0);
      expect(provider.stamina, 95);
      expect(provider.actionPoints, 80);
      expect(notifications, 1);

      final restoredProvider = PlayerProvider();
      await restoredProvider.load();
      expect(restoredProvider.player.progressFor(qualificationId).studyDays, 1);
      expect(
        restoredProvider.player.progressFor(qualificationId).status,
        QualificationStatus.studying,
      );
      expect(restoredProvider.player.ageDays, 1);
      expect(restoredProvider.stamina, 95);
      expect(restoredProvider.actionPoints, 80);
    },
  );

  test('study requires sleep to restore both resources', () async {
    final provider = PlayerProvider();
    const qualificationId = 'second_class_electrician';

    for (var day = 0; day < 5; day++) {
      expect(
        await provider.studyQualification(qualificationId: qualificationId),
        isTrue,
      );
    }
    expect(
      await provider.studyQualification(qualificationId: qualificationId),
      isFalse,
    );
    expect(provider.player.progressFor(qualificationId).studyDays, 5);

    await provider.sleep();

    expect(provider.player.ageDays, 6);
    expect(provider.player.experienceDays, 0);
    expect(provider.stamina, PlayerModel.maxStamina);
    expect(provider.actionPoints, PlayerModel.maxActionPoints);

    for (var day = 0; day < 5; day++) {
      expect(
        await provider.studyQualification(qualificationId: qualificationId),
        isTrue,
      );
    }
    expect(
      provider.player.progressFor(qualificationId).status,
      QualificationStatus.examReady,
    );
    expect(provider.player.progressFor(qualificationId).studyDays, 10);
  });

  test(
    'exam registration charges the fee and preserves registered status',
    () async {
      final provider = PlayerProvider();
      const qualificationId = 'second_class_electrician';

      for (var day = 0; day < 5; day++) {
        await provider.studyQualification(qualificationId: qualificationId);
      }
      await provider.sleep();
      for (var day = 0; day < 5; day++) {
        await provider.studyQualification(qualificationId: qualificationId);
      }

      expect(
        await provider.registerQualificationExam(
          qualificationId: qualificationId,
        ),
        isTrue,
      );
      expect(provider.money, 87000);
      expect(
        provider.player.progressFor(qualificationId).status,
        QualificationStatus.registered,
      );

      await provider.sleep();
      await provider.studyQualification(qualificationId: qualificationId);
      expect(provider.player.progressFor(qualificationId).studyDays, 11);
      expect(
        provider.player.progressFor(qualificationId).status,
        QualificationStatus.registered,
      );
    },
  );

  test('exam requires registration and rejects out-of-range scores', () async {
    final provider = PlayerProvider();

    await expectLater(
      provider.submitSecondClassElectricianExam(correctAnswers: 10),
      throwsStateError,
    );

    await SaveService.save(
      PlayerModel.initial().copyWith(
        qualificationProgress: const {
          'second_class_electrician': QualificationProgress(
            studyDays: 10,
            status: QualificationStatus.registered,
          ),
        },
      ),
    );
    await provider.load();

    await expectLater(
      provider.submitSecondClassElectricianExam(correctAnswers: 11),
      throwsArgumentError,
    );
  });

  test('failed exam keeps registration and does not add a license', () async {
    await SaveService.save(
      PlayerModel.initial().copyWith(
        qualificationProgress: const {
          'second_class_electrician': QualificationProgress(
            studyDays: 10,
            status: QualificationStatus.registered,
          ),
        },
      ),
    );
    final provider = PlayerProvider();
    await provider.load();

    expect(
      await provider.submitSecondClassElectricianExam(correctAnswers: 6),
      isFalse,
    );
    expect(
      provider.player.progressFor('second_class_electrician').status,
      QualificationStatus.registered,
    );
    expect(provider.player.licenses, isEmpty);
  });

  test('passing exam persists acquired qualification and license', () async {
    await SaveService.save(
      PlayerModel.initial().copyWith(
        exp: 1500,
        level: 10,
        qualificationProgress: const {
          'second_class_electrician': QualificationProgress(
            studyDays: 30,
            status: QualificationStatus.registered,
          ),
        },
      ),
    );
    final provider = PlayerProvider();
    await provider.load();

    expect(
      await provider.submitSecondClassElectricianExam(correctAnswers: 7),
      isTrue,
    );
    expect(
      provider.player.progressFor('second_class_electrician').status,
      QualificationStatus.acquired,
    );
    expect(provider.player.licenses, ['第二種電気工事士']);
    expect(provider.player.currentQualification, '第二種電気工事士');
    expect(provider.player.unlockedJobCategories, [
      JobCategory.residentialElectrical,
    ]);
    expect(provider.level, 16);

    final restoredProvider = PlayerProvider();
    await restoredProvider.load();
    expect(
      restoredProvider.player.progressFor('second_class_electrician').status,
      QualificationStatus.acquired,
    );
    expect(restoredProvider.player.licenses, ['第二種電気工事士']);
    expect(restoredProvider.player.currentQualification, '第二種電気工事士');
    expect(restoredProvider.player.unlockedJobCategories, [
      JobCategory.residentialElectrical,
    ]);
    expect(restoredProvider.level, 16);
  });

  test('sleep advances age and restores stamina and action points', () async {
    final provider = PlayerProvider();
    await provider.studyQualification(
      qualificationId: 'second_class_electrician',
    );

    await provider.sleep();

    expect(provider.player.ageDays, 2);
    expect(provider.player.experienceDays, 0);
    expect(provider.stamina, 100);
    expect(provider.actionPoints, 100);
  });
}
