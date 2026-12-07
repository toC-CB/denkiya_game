import 'package:denkiya_game/game_theme.dart';
import 'package:denkiya_game/main.dart';
import 'package:denkiya_game/providers/player_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<PlayerProvider> _createPlayerProvider(int exp, {int trust = 50}) async {
  SharedPreferences.setMockInitialValues({
    'money': 100000,
    'exp': exp,
    'trust': trust,
    'tools': <String>['ドライバー', 'ペンチ'],
  });

  final provider = PlayerProvider();
  await provider.load();
  return provider;
}

Widget _buildHome(PlayerProvider provider) {
  return ChangeNotifierProvider.value(
    value: provider,
    child: const MaterialApp(home: HomePage()),
  );
}

Container _expFill(WidgetTester tester) {
  return tester.widget<Container>(find.byKey(const Key('exp-progress-fill')));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'shows EXP, animates progress, glows, and changes threshold colors',
    (tester) async {
      final provider = await _createPlayerProvider(70);
      await tester.pumpWidget(_buildHome(provider));
      await tester.pumpAndSettle();

      expect(find.text('年齢'), findsOneWidget);
      expect(find.text('18歳0か月'), findsOneWidget);
      expect(find.text('経験'), findsOneWidget);
      expect(find.text('0年0か月'), findsOneWidget);
      expect(find.text('資格'), findsOneWidget);
      expect(find.text('資格なし'), findsOneWidget);
      expect(find.text('信頼度'), findsOneWidget);
      expect(find.text('50'), findsOneWidget);
      expect(find.text('30 EXP'), findsOneWidget);
      expect(find.text('70 / 100 EXP'), findsOneWidget);
      expect(find.text('70%'), findsOneWidget);
      expect(
        (_expFill(tester).decoration! as BoxDecoration).gradient,
        GameTheme.expGradientFor(0.7),
      );
      final widthBeforeReward = tester
          .getSize(find.byKey(const Key('exp-progress-fill')))
          .width;

      await provider.awardReward(money: 0, exp: 10);
      await tester.pump();

      expect(find.text('20 EXP'), findsOneWidget);
      expect(find.text('80 / 100 EXP'), findsOneWidget);
      expect(find.text('80%'), findsOneWidget);
      expect(
        (_expFill(tester).decoration! as BoxDecoration).gradient,
        GameTheme.expGradientFor(0.8),
      );
      expect(
        (_expFill(tester).decoration! as BoxDecoration).boxShadow,
        isNotEmpty,
      );

      await tester.pump(const Duration(milliseconds: 450));
      final widthDuringAnimation = tester
          .getSize(find.byKey(const Key('exp-progress-fill')))
          .width;
      final trackWidth = tester
          .getSize(find.byKey(const Key('exp-progress-track')))
          .width;
      expect(widthDuringAnimation, greaterThan(widthBeforeReward));
      expect(widthDuringAnimation, lessThan(trackWidth * 0.8));

      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 750));
      expect((_expFill(tester).decoration! as BoxDecoration).boxShadow, isNull);

      await provider.awardReward(money: 0, exp: 15);
      await tester.pump();
      expect(find.text('5 EXP'), findsOneWidget);
      expect(find.text('95 / 100 EXP'), findsOneWidget);
      expect(find.text('95%'), findsOneWidget);
      expect(
        (_expFill(tester).decoration! as BoxDecoration).gradient,
        GameTheme.expGradientFor(0.95),
      );

      await tester.pumpWidget(const SizedBox.shrink());
      provider.dispose();
    },
  );

  testWidgets('shows profile progression and inventory counts', (tester) async {
    SharedPreferences.setMockInitialValues({
      'money': 12345,
      'exp': 70,
      'trust': 50,
      'licenses': <String>['第二種電気工事士', '2級電気工事施工管理技士'],
      'tools': <String>['ドライバー', 'ペンチ', '絶縁抵抗計'],
    });
    final provider = PlayerProvider();
    await provider.load();

    await tester.pumpWidget(_buildHome(provider));
    await tester.pumpAndSettle();

    expect(find.text('レベル'), findsOneWidget);
    expect(find.text('Lv 1'), findsOneWidget);
    expect(find.text('経験値'), findsOneWidget);
    expect(find.text('70 EXP'), findsOneWidget);
    expect(find.text('所持金'), findsOneWidget);
    expect(find.text('12345円'), findsOneWidget);
    expect(find.text('ギルドランク'), findsOneWidget);
    expect(find.text('見習い電工士'), findsOneWidget);
    expect(find.text('取得資格数'), findsOneWidget);
    expect(find.text('2件'), findsOneWidget);
    expect(find.text('所持工具数'), findsOneWidget);
    expect(find.text('3個'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
  });

  testWidgets('shows rank promotion before level-up dialog', (tester) async {
    final provider = await _createPlayerProvider(300, trust: 54);
    await tester.pumpWidget(_buildHome(provider));
    await tester.pumpAndSettle();

    await provider.awardReward(money: 0, exp: 100);
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('🛡⚡ ギルド昇格 ⚡🛡'), findsOneWidget);
    expect(find.text('見習い電工士'), findsOneWidget);
    expect(find.text('電工士'), findsNWidgets(2));
    expect(find.text('基礎訓練を修了した'), findsOneWidget);
    expect(find.text('⚡ LEVEL UP ⚡'), findsNothing);

    await tester.tap(find.text('昇格を受ける'));
    await tester.pumpAndSettle();

    expect(find.text('⚡ LEVEL UP ⚡'), findsOneWidget);
    expect(find.text('Lv 4  →  Lv 5'), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('⚡ LEVEL UP ⚡'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
  });

  testWidgets('promotes when trust reaches the threshold without a level up', (
    tester,
  ) async {
    final provider = await _createPlayerProvider(400, trust: 54);
    await tester.pumpWidget(_buildHome(provider));
    await tester.pumpAndSettle();

    await provider.awardReward(money: 0, exp: 0);
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('🛡⚡ ギルド昇格 ⚡🛡'), findsOneWidget);
    expect(find.text('⚡ LEVEL UP ⚡'), findsNothing);
    expect(provider.highestGuildRank.label, '電工士');

    await tester.tap(find.text('昇格を受ける'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
  });
}
