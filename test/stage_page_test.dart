import 'package:denkiya_game/data/stage_repository.dart';
import 'package:denkiya_game/data/mission_repository.dart';
import 'package:denkiya_game/models/guild_rank.dart';
import 'package:denkiya_game/models/job_category.dart';
import 'package:denkiya_game/models/player_model.dart';
import 'package:denkiya_game/providers/player_provider.dart';
import 'package:denkiya_game/services/save_service.dart';
import 'package:denkiya_game/stage_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('hides stages outside unlocked job categories', (tester) async {
    final provider = PlayerProvider();
    await provider.load();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(home: StagePage()),
      ),
    );

    expect(find.text('照明交換'), findsNothing);
    expect(find.text('三相モータ取付'), findsNothing);
    expect(find.text('資格を取得すると案件カテゴリが解放されます。'), findsOneWidget);

    await SaveService.save(
      PlayerModel.initial().copyWith(
        unlockedJobCategories: const [JobCategory.residentialElectrical],
      ),
    );
    await provider.load();
    await tester.pumpAndSettle();

    expect(find.text('照明交換'), findsOneWidget);
    expect(find.text('漏電調査'), findsOneWidget);
    expect(find.text('三相モータ取付'), findsNothing);
    expect(find.text('高圧受電設備点検'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
  });

  testWidgets('shows category labels and icons on stage cards', (tester) async {
    await SaveService.save(
      PlayerModel.initial().copyWith(
        licenses: const [
          PlayerModel.secondClassElectrician,
          PlayerModel.secondClassElectricalConstructionManagementEngineer,
          PlayerModel
              .secondClassTelecommunicationConstructionManagementEngineer,
        ],
      ),
    );
    final provider = PlayerProvider();
    await provider.load();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(home: StagePage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('照明交換'), 300);
    expect(find.text('住宅電気'), findsWidgets);
    expect(find.byIcon(Icons.home_rounded), findsWidgets);

    await tester.scrollUntilVisible(find.text('工程表作成'), 300);
    expect(find.text('施工管理'), findsWidgets);
    expect(find.byIcon(Icons.assignment_rounded), findsWidgets);

    await tester.scrollUntilVisible(find.text('LAN配線工事'), 300);
    expect(find.text('通信'), findsWidgets);
    expect(find.byIcon(Icons.settings_input_antenna_rounded), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
  });

  testWidgets(
    'second-class electrical construction management license lists its stages',
    (tester) async {
      await SaveService.save(
        PlayerModel.initial().copyWith(licenses: const ['2級電気工事施工管理技士']),
      );
      final provider = PlayerProvider();
      await provider.load();

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: const MaterialApp(home: StagePage()),
        ),
      );
      await tester.pumpAndSettle();

      for (final stageName in ['工程表作成', '安全パトロール', '施工計画書確認']) {
        expect(find.text(stageName), findsOneWidget);
      }
      expect(
        provider.availableStages
            .where(
              (stage) => stage.category == JobCategory.constructionManagement,
            )
            .map((stage) => stage.requiredQualification),
        everyElement('2級電気工事施工管理技士'),
      );

      await tester.pumpWidget(const SizedBox.shrink());
      provider.dispose();
    },
  );

  testWidgets('construction management stages can be completed for rewards', (
    tester,
  ) async {
    await SaveService.save(
      PlayerModel.initial().copyWith(licenses: const ['2級電気工事施工管理技士']),
    );
    final provider = PlayerProvider();
    await provider.load();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(home: StagePage()),
      ),
    );
    await tester.pumpAndSettle();

    const stageRewards = {
      '工程表作成': (6000, 200),
      '安全パトロール': (5000, 180),
      '施工計画書確認': (7000, 250),
    };

    for (final entry in stageRewards.entries) {
      await tester.tap(find.text(entry.key));
      await tester.pumpAndSettle();

      final stageId = StageRepository.stages
          .singleWhere((stage) => stage.name == entry.key)
          .id;
      final stageMissions = MissionRepository.missions.where(
        (mission) => mission.stageId == stageId,
      );
      final mission = stageMissions.firstWhere(
        (mission) => find.text(mission.question).evaluate().isNotEmpty,
      );

      await tester.tap(find.text(mission.answer));
      await tester.pump();
      await tester.tap(find.text('回答する！'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('${entry.value.$1}円と${entry.value.$2} EXPを獲得！'),
        findsOneWidget,
      );
      await tester.tap(find.text('次へ'));
      await tester.pumpAndSettle();
    }

    expect(provider.money, 100000 + 6000 + 5000 + 7000);
    expect(provider.exp, 200 + 180 + 250);

    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
  });

  testWidgets(
    'second-class telecommunication management license lists its stages',
    (tester) async {
      await SaveService.save(
        PlayerModel.initial().copyWith(licenses: const ['2級電気通信施工管理技士']),
      );
      final provider = PlayerProvider();
      await provider.load();

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: const MaterialApp(home: StagePage()),
        ),
      );
      await tester.pumpAndSettle();

      for (final stageName in ['LAN配線工事', '監視カメラ設置', '光ファイバー敷設']) {
        expect(find.text(stageName), findsOneWidget);
      }
      expect(
        provider.availableStages
            .where((stage) => stage.category == JobCategory.telecommunication)
            .map((stage) => stage.requiredQualification),
        everyElement('2級電気通信施工管理技士'),
      );

      await tester.pumpWidget(const SizedBox.shrink());
      provider.dispose();
    },
  );

  test('stage repository assigns categories to each job', () {
    final residentialStages = StageRepository.stages.where(
      (stage) => stage.category == JobCategory.residentialElectrical,
    );
    final industrialStages = StageRepository.stages.where(
      (stage) => stage.category == JobCategory.industrialElectrical,
    );
    final highVoltageStages = StageRepository.stages.where(
      (stage) => stage.category == JobCategory.highVoltageFacility,
    );

    expect(residentialStages.map((stage) => stage.id), contains('lighting'));
    expect(industrialStages.map((stage) => stage.id), contains('motor'));
    expect(
      highVoltageStages.map((stage) => stage.id),
      contains('high_voltage'),
    );
  });

  test('adds three fully configured stages for every guild rank', () {
    final addedStages = StageRepository.stages
        .where((stage) => stage.id.startsWith('rank_'))
        .toList();

    expect(addedStages, hasLength(GuildRank.values.length * 3));

    for (final rank in GuildRank.values) {
      final rankStages = addedStages
          .where((stage) => stage.requiredGuildRank == rank)
          .toList();

      expect(rankStages, hasLength(3), reason: '案件ランク: ${rank.label}');
      expect(
        rankStages.every(
          (stage) =>
              stage.reward > 0 &&
              stage.exp > 0 &&
              stage.requiredLevel >= rank.minimumLevel &&
              stage.requiredTool != null,
        ),
        isTrue,
        reason: '案件設定: ${rank.label}',
      );
    }

    expect(
      addedStages.any(
        (stage) => stage.requiredGuildRank == GuildRank.legendaryElectrician,
      ),
      isTrue,
    );
  });

  testWidgets('rank requirement unlocks a stage when reached', (tester) async {
    SharedPreferences.setMockInitialValues({
      'exp': 400,
      'trust': 55,
      'highestGuildRank': GuildRank.electrician.name,
      'unlockedJobCategories': [JobCategory.residentialElectrical.name],
      'tools': <String>['ドライバー', 'ペンチ', '絶縁抵抗計'],
    });
    final provider = PlayerProvider();
    await provider.load();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(home: StagePage()),
      ),
    );

    expect(find.text('漏電調査'), findsOneWidget);
    expect(find.text('必要ランク：電工士'), findsNothing);
    expect(find.text('報酬 5000円  ・  200 EXP'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
  });

  testWidgets('stage is locked and shows required rank when rank is too low', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'exp': 400,
      'trust': 50,
      'highestGuildRank': GuildRank.apprentice.name,
      'unlockedJobCategories': [JobCategory.residentialElectrical.name],
      'tools': <String>['ドライバー', 'ペンチ', '絶縁抵抗計'],
    });
    final provider = PlayerProvider();
    await provider.load();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(home: StagePage()),
      ),
    );

    expect(find.text('漏電調査'), findsOneWidget);
    expect(find.text('必要ランク：電工士'), findsNWidgets(2));
    expect(find.text('報酬 5000円  ・  200 EXP'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
  });

  testWidgets('legendary rank unlocks the highest-rank stage', (tester) async {
    SharedPreferences.setMockInitialValues({
      'exp': 4000,
      'trust': 95,
      'currentQualification':
          PlayerModel.secondClassConstructionManagementEngineer,
      'unlockedJobCategories': [JobCategory.highVoltageFacility.name],
      'tools': <String>['ドライバー', 'ペンチ', '高圧検電器'],
    });
    final provider = PlayerProvider();
    await provider.load();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(home: StagePage()),
      ),
    );

    expect(provider.highestGuildRank, GuildRank.legendaryElectrician);
    expect(find.text('高圧受電設備点検'), findsOneWidget);
    expect(find.text('必要ランク：伝説の電工士'), findsNothing);
    expect(find.text('報酬 500000円  ・  8000 EXP'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
  });
}
