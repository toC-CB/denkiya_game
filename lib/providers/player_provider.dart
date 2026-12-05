import 'package:flutter/foundation.dart';

import '../models/player_model.dart';
import '../services/save_service.dart';

class PlayerProvider extends ChangeNotifier {
  PlayerModel _player = PlayerModel.initial();

  PlayerModel get player => _player;

  int get money => _player.money;

  int get exp => _player.exp;

  int get level => _player.level;

  List<String> get tools => List.unmodifiable(_player.tools);

  Future<void> load() async {
    _player = await SaveService.load();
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

    final updatedPlayer = PlayerModel(
      money: _player.money - price,
      exp: _player.exp,
      level: _player.level,
      tools: [..._player.tools, toolName],
      licenses: _player.licenses,
      clearedMissions: _player.clearedMissions,
      rewardedMissions: _player.rewardedMissions,
    );

    await SaveService.save(updatedPlayer);
    _player = updatedPlayer;
    notifyListeners();
    return true;
  }

  Future<void> awardReward({required int money, required int exp}) async {
    if (money < 0 || exp < 0) {
      throw ArgumentError('報酬は0以上で指定してください。');
    }

    final totalExp = _player.exp + exp;
    final updatedPlayer = PlayerModel(
      money: _player.money + money,
      exp: totalExp,
      level: totalExp ~/ 100 + 1,
      tools: _player.tools,
      licenses: _player.licenses,
      clearedMissions: _player.clearedMissions,
      rewardedMissions: _player.rewardedMissions,
    );

    await SaveService.save(updatedPlayer);
    _player = updatedPlayer;
    notifyListeners();
  }
}
