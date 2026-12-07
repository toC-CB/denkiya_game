import 'package:denkiya_game/main.dart';
import 'package:denkiya_game/providers/player_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<PlayerProvider> _createPlayerProvider() async {
  SharedPreferences.setMockInitialValues({
    'money': 24680,
    'exp': 350,
    'stamina': 74,
    'trust': 50,
    'licenses': <String>['第二種電気工事士', '2級電気工事施工管理技士'],
    'tools': <String>[],
  });

  final provider = PlayerProvider();
  await provider.load();
  return provider;
}

Widget _buildTitlePage(PlayerProvider provider) {
  return ChangeNotifierProvider.value(
    value: provider,
    child: const DenkiyaApp(),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows title, status bar, shortcuts, and bottom navigation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 650);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final provider = await _createPlayerProvider();
    for (final incorrectAttempts in [1, 0, 2]) {
      await provider.awardReward(
        money: 0,
        exp: 0,
        jobId: 'lighting',
        incorrectAttempts: incorrectAttempts,
      );
    }
    await tester.pumpWidget(_buildTitlePage(provider));

    expect(find.text('町の電気屋さん物語'), findsNWidgets(2));
    expect(find.byKey(const ValueKey('title-brand-gradient')), findsOneWidget);
    expect(find.text('電気工事士から伝説の電工へ'), findsOneWidget);
    expect(find.text('Lv'), findsOneWidget);
    expect(find.text('Lv 4'), findsOneWidget);
    expect(find.text('所持金'), findsOneWidget);
    expect(find.text('24680円'), findsOneWidget);
    expect(find.text('体力'), findsOneWidget);
    expect(find.text('74/100'), findsOneWidget);
    expect(find.text('保有資格'), findsNothing);
    expect(find.text('資格一覧'), findsOneWidget);
    expect(find.text('施工管理'), findsOneWidget);
    expect(find.text('工具ショップ'), findsOneWidget);
    expect(find.text('通信案件'), findsOneWidget);
    expect(find.text('最近の出来事'), findsOneWidget);
    expect(find.text('ホーム'), findsOneWidget);
    expect(find.text('案件'), findsOneWidget);
    expect(find.text('資格'), findsOneWidget);
    expect(find.text('工具'), findsOneWidget);
    expect(find.text('プロフィール'), findsOneWidget);
    expect(find.text('作業報告書'), findsOneWidget);
    expect(find.text('資格を取得'), findsNWidgets(2));
    expect(find.text('案件クリア'), findsNWidgets(3));
    expect(find.text('評価Aを獲得'), findsOneWidget);

    final background = tester.widget<Image>(
      find.byKey(const ValueKey('home-background')),
    );
    expect(
      (background.image as AssetImage).assetName,
      'assets/images/home_background.png',
    );
    expect(background.fit, BoxFit.cover);

    final character = tester.widget<Image>(
      find.byKey(const ValueKey('home-character-image')),
    );
    expect(
      (character.image as AssetImage).assetName,
      'assets/images/home_character.png',
    );
    final characterFrame = tester.widget<FittedBox>(
      find
          .ancestor(
            of: find.byKey(const ValueKey('home-character-image')),
            matching: find.byType(FittedBox),
          )
          .first,
    );
    expect(characterFrame.fit, BoxFit.cover);
    expect(characterFrame.alignment, Alignment.topCenter);

    final stageButtonImage = tester.widget<Image>(
      find.byKey(const ValueKey('stage-button-image')),
    );
    expect(
      (stageButtonImage.image as AssetImage).assetName,
      'assets/images/stage_button.png',
    );
    expect(stageButtonImage.fit, BoxFit.contain);

    final titleRect = tester.getRect(
      find.byKey(const ValueKey('title-brand-gradient')),
    );
    final characterStageStackRect = tester.getRect(
      find.byKey(const ValueKey('home-character-stage-stack')),
    );
    final characterRect = tester.getRect(
      find.byKey(const ValueKey('home-character-frame')),
    );
    final characterViewport = tester.widget<SizedBox>(
      find.byKey(const ValueKey('home-character-image-viewport')),
    );
    final buttonRect = tester.getRect(
      find.byKey(const ValueKey('title-main-stage-button')),
    );
    expect(buttonRect.width, closeTo((400 - 24) * 0.34, 0.5));
    expect(buttonRect.height, closeTo(buttonRect.width, 0.5));
    expect(titleRect.bottom, lessThan(characterRect.top));
    expect(characterRect.top, closeTo(characterStageStackRect.top, 0.5));
    expect(
      characterViewport.width! / characterViewport.height!,
      closeTo(1.20, 0.01),
    );
    expect(buttonRect.top, closeTo(characterRect.bottom, 0.5));
    expect(buttonRect.bottom, greaterThan(characterRect.top));
    expect(buttonRect.bottom, closeTo(characterStageStackRect.bottom, 0.5));

    final qualificationRect = tester.getRect(find.text('資格一覧'));
    final constructionRect = tester.getRect(find.text('施工管理'));
    final toolRect = tester.getRect(find.text('工具ショップ'));
    final telecomRect = tester.getRect(find.text('通信案件'));
    expect(qualificationRect.center.dx, lessThan(200));
    expect(toolRect.center.dx, greaterThan(200));
    expect(constructionRect.center.dx, lessThan(200));
    expect(telecomRect.center.dx, greaterThan(200));
    expect(buttonRect.bottom, lessThan(qualificationRect.top));
    expect(qualificationRect.center.dy, lessThan(constructionRect.center.dy));

    final reportRect = tester.getRect(
      find.byKey(const ValueKey('recent-activity-report')),
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('home-character-stage-stack')),
        matching: find.byKey(const ValueKey('recent-activity-report')),
      ),
      findsOneWidget,
    );
    expect(reportRect.right, closeTo(characterStageStackRect.right, 0.5));
    expect(reportRect.width, inInclusiveRange(120, 150));
    expect(reportRect.height, inInclusiveRange(180, 240));
    expect(reportRect.height, lessThan(characterRect.height));
    expect(reportRect.bottom, lessThan(buttonRect.top));
    final reportPaper = tester.widget<Container>(
      find.byKey(const ValueKey('recent-activity-paper')),
    );
    expect(
      (reportPaper.decoration! as BoxDecoration).color,
      const Color(0xFFFFFDF7),
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('recent-activity-binder-rings')),
        matching: find.byType(Container),
      ),
      findsNWidgets(4),
    );

    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
  });

  testWidgets('main action opens StagePage', (tester) async {
    final provider = await _createPlayerProvider();
    await tester.pumpWidget(_buildTitlePage(provider));

    await tester.ensureVisible(
      find.byKey(const ValueKey('title-main-stage-button')),
    );
    await tester.tap(find.byKey(const ValueKey('title-main-stage-button')));
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('現場クエスト')),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
  });

  testWidgets('side shortcuts open the existing feature pages', (tester) async {
    final provider = await _createPlayerProvider();
    await tester.pumpWidget(_buildTitlePage(provider));

    await tester.ensureVisible(find.text('資格一覧'));
    await tester.tap(find.text('資格一覧'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('資格一覧')),
      findsOneWidget,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('施工管理'));
    await tester.tap(find.text('施工管理'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('現場クエスト')),
      findsOneWidget,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('工具ショップ'));
    await tester.tap(find.text('工具ショップ'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('工具ショップ')),
      findsOneWidget,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('通信案件'));
    await tester.tap(find.text('通信案件'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('現場クエスト')),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
  });

  testWidgets('profile navigation opens the existing HomePage', (tester) async {
    final provider = await _createPlayerProvider();
    await tester.pumpWidget(_buildTitlePage(provider));

    await tester.tap(find.text('プロフィール'));
    await tester.pumpAndSettle();

    expect(find.text('電工ギルド'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
  });
}
