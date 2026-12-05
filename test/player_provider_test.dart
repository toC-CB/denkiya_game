import 'package:denkiya_game/models/player_model.dart';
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
    expect(notifications, 1);

    final restoredProvider = PlayerProvider();
    await restoredProvider.load();

    expect(restoredProvider.money, 100250);
    expect(restoredProvider.exp, 100);
    expect(restoredProvider.level, 2);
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
      expect(restoredPlayer.tools, ['ペンチ']);
      expect(restoredPlayer.licenses, ['第二種電気工事士']);
      expect(restoredPlayer.clearedMissions, ['lighting_001']);
      expect(restoredPlayer.rewardedMissions, ['lighting_001']);
    },
  );
}
