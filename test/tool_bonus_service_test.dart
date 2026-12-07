import 'package:denkiya_game/models/job_category.dart';
import 'package:denkiya_game/models/job_evaluation_model.dart';
import 'package:denkiya_game/models/player_model.dart';
import 'package:denkiya_game/models/tool_effect_model.dart';
import 'package:denkiya_game/providers/player_provider.dart';
import 'package:denkiya_game/services/save_service.dart';
import 'package:denkiya_game/services/tool_bonus_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'awardReward applies no bonus when no synergy tools are owned',
    () async {
      final provider = await _providerWithTools([]);

      await provider.awardReward(money: 1000, exp: 1000, jobId: 'lighting');

      expect(provider.money, 101000);
      expect(provider.exp, 1000);
      provider.dispose();
    },
  );

  test('awardReward applies a matching category tool bonus', () async {
    final provider = await _providerWithTools(['絶縁抵抗計']);

    await provider.awardReward(money: 1000, exp: 1000, jobId: 'lighting');

    expect(provider.money, 101000);
    expect(provider.exp, 1200);
    provider.dispose();
  });

  test('awardReward adds effects from multiple owned tools', () async {
    final provider = await _providerWithTools(['検相器', '熱画像カメラ']);

    await provider.awardReward(money: 1000, exp: 1000, jobId: 'motor');

    expect(provider.money, 101000);
    expect(provider.exp, 1400);
    provider.dispose();
  });

  test('awardReward caps reward and EXP bonuses at 50 percent', () async {
    const tools = ['cap_reward_1', 'cap_reward_2', 'cap_exp_1', 'cap_exp_2'];
    const effects = [
      ToolEffect(
        toolName: 'cap_reward_1',
        category: JobCategory.residentialElectrical,
        rewardBonusPercent: 30,
      ),
      ToolEffect(
        toolName: 'cap_reward_2',
        category: JobCategory.residentialElectrical,
        rewardBonusPercent: 30,
      ),
      ToolEffect(
        toolName: 'cap_exp_1',
        category: JobCategory.residentialElectrical,
        expBonusPercent: 30,
      ),
      ToolEffect(
        toolName: 'cap_exp_2',
        category: JobCategory.residentialElectrical,
        expBonusPercent: 30,
      ),
    ];
    final provider = await _providerWithTools(
      tools,
      toolBonusService: const ToolBonusService(effects: effects),
    );

    final evaluation = await provider.awardReward(
      money: 1000,
      exp: 1000,
      jobId: 'lighting',
      incorrectAttempts: 2,
    );

    expect(provider.money, 101500);
    expect(provider.exp, 1500);
    expect(evaluation?.rank, JobEvaluationRank.B);
    provider.dispose();
  });
}

Future<PlayerProvider> _providerWithTools(
  List<String> tools, {
  ToolBonusService toolBonusService = const ToolBonusService(),
}) async {
  await SaveService.save(
    PlayerModel.initial().copyWith(
      tools: [...PlayerModel.initial().tools, ...tools],
    ),
  );
  final provider = PlayerProvider(toolBonusService: toolBonusService);
  await provider.load();
  return provider;
}
