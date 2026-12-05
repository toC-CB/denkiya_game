import 'package:shared_preferences/shared_preferences.dart';

import '../models/player_model.dart';

class SaveService {
  static Future<void> save(PlayerModel player) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt('money', player.money);
    await prefs.setInt('exp', player.exp);
    await prefs.setInt('level', player.level);
    await prefs.setStringList('tools', player.tools);
    await prefs.setStringList('licenses', player.licenses);
    await prefs.setStringList('clearedMissions', player.clearedMissions);
    await prefs.setStringList('rewardedMissions', player.rewardedMissions);
  }

  static Future<PlayerModel> load() async {
    final prefs = await SharedPreferences.getInstance();
    final exp = prefs.getInt('exp') ?? 0;

    return PlayerModel(
      money: prefs.getInt('money') ?? 100000,
      exp: exp,
      level: exp ~/ 100 + 1,
      tools: prefs.getStringList('tools') ?? ['ドライバー', 'ペンチ'],
      licenses: prefs.getStringList('licenses') ?? const [],
      clearedMissions: prefs.getStringList('clearedMissions') ?? const [],
      rewardedMissions: prefs.getStringList('rewardedMissions') ?? const [],
    );
  }
}
