import 'package:denkiya_game/models/player_model.dart';
import 'package:denkiya_game/providers/player_provider.dart';
import 'package:denkiya_game/services/save_service.dart';
import 'package:denkiya_game/tool_shop_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('stage clear increases only its required owned tool by one', () async {
    final provider = await _providerWith(
      tools: ['絶縁抵抗計', 'トルクレンチ'],
      toolProficiency: const {'絶縁抵抗計': 12, 'トルクレンチ': 8},
    );

    await provider.awardReward(money: 1000, exp: 1000, jobId: 'leakage');

    expect(provider.player.toolProficiencyFor('絶縁抵抗計'), 13);
    expect(provider.player.toolProficiencyFor('トルクレンチ'), 8);
    provider.dispose();
  });

  test('stage without a required tool does not increase proficiency', () async {
    final provider = await _providerWith(
      tools: ['絶縁抵抗計'],
      toolProficiency: const {'絶縁抵抗計': 12},
    );

    await provider.awardReward(money: 1000, exp: 1000, jobId: 'lighting');

    expect(provider.player.toolProficiencyFor('絶縁抵抗計'), 12);
    provider.dispose();
  });

  test('tool proficiency is capped at 100', () async {
    final provider = await _providerWith(
      tools: ['絶縁抵抗計'],
      toolProficiency: const {'絶縁抵抗計': PlayerModel.maxToolProficiency},
    );

    await provider.awardReward(money: 1000, exp: 1000, jobId: 'leakage');

    expect(
      provider.player.toolProficiencyFor('絶縁抵抗計'),
      PlayerModel.maxToolProficiency,
    );
    provider.dispose();
  });

  test(
    'tool proficiency is saved and missing legacy data defaults to zero',
    () async {
      await SaveService.save(
        PlayerModel.initial().copyWith(toolProficiency: const {'絶縁抵抗計': 37}),
      );

      final loadedPlayer = await SaveService.load();
      expect(loadedPlayer.toolProficiencyFor('絶縁抵抗計'), 37);

      SharedPreferences.setMockInitialValues({
        'tools': <String>['絶縁抵抗計'],
      });
      final legacyPlayer = await SaveService.load();
      expect(legacyPlayer.toolProficiency, isEmpty);
      expect(legacyPlayer.toolProficiencyFor('絶縁抵抗計'), 0);
    },
  );

  test(
    'mastery 100 increases a base 20 percent synergy to 30 percent',
    () async {
      final provider = await _providerWith(
        tools: ['絶縁抵抗計'],
        toolProficiency: const {'絶縁抵抗計': PlayerModel.maxToolProficiency},
      );

      await provider.awardReward(money: 1000, exp: 1000, jobId: 'lighting');

      expect(provider.exp, 1300);
      provider.dispose();
    },
  );

  testWidgets('tool shop shows proficiency for owned tools', (tester) async {
    final provider = await _providerWith(
      tools: ['絶縁抵抗計'],
      toolProficiency: const {'絶縁抵抗計': 37},
    );

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(home: ToolShopPage()),
      ),
    );

    expect(find.text('熟練度 37/100'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
  });
}

Future<PlayerProvider> _providerWith({
  required List<String> tools,
  Map<String, int> toolProficiency = const {},
}) async {
  final initialPlayer = PlayerModel.initial();
  await SaveService.save(
    initialPlayer.copyWith(
      tools: [...initialPlayer.tools, ...tools],
      toolProficiency: toolProficiency,
    ),
  );
  final provider = PlayerProvider();
  await provider.load();
  return provider;
}
