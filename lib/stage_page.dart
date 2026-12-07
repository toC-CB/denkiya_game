import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/mission_repository.dart';
import 'game_theme.dart';
import 'mission_page.dart';
import 'models/job_category.dart';
import 'providers/player_provider.dart';

class StagePage extends StatelessWidget {
  const StagePage({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final availableStages = player.availableStages;

    return Scaffold(
      appBar: AppBar(title: const Text('現場クエスト')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [GameTheme.ink, Color(0xFF514778)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Row(
              children: [
                Icon(Icons.assignment_rounded, color: GameTheme.gold, size: 34),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'クエストボード',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '条件を満たして、次の現場へ！',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (availableStages.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text(
                '資格を取得すると案件カテゴリが解放されます。',
                textAlign: TextAlign.center,
              ),
            ),
          ...availableStages.map((stage) {
            final rankOk = player.meetsRequiredGuildRank(stage);
            final unlocked = player.canAccessStage(stage);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: unlocked
                      ? () async {
                          final matchingMissions = MissionRepository.missions
                              .where((mission) => mission.stageId == stage.id)
                              .toList();

                          if (matchingMissions.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('この案件は準備中です')),
                            );
                            return;
                          }

                          final mission =
                              matchingMissions[Random().nextInt(
                                matchingMissions.length,
                              )];
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MissionPage(mission: mission),
                            ),
                          );
                        }
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: unlocked
                                  ? const [GameTheme.aqua, GameTheme.violet]
                                  : const [
                                      Color(0xFFE0DEEA),
                                      Color(0xFFBDB9CC),
                                    ],
                            ),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Icon(
                            _iconForCategory(stage.category),
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _labelForCategory(stage.category),
                                style: const TextStyle(
                                  color: GameTheme.muted,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                stage.name,
                                style: const TextStyle(
                                  color: GameTheme.ink,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 7),
                              Text(
                                unlocked
                                    ? '報酬 ${stage.reward}円  ・  ${stage.exp} EXP'
                                    : !rankOk
                                    ? '必要ランク：${stage.requiredGuildRank.label}'
                                    : '必要 Lv.${stage.requiredLevel}'
                                          '${stage.requiredTool == null ? '' : '  ・  ${stage.requiredTool}'}',
                                style: const TextStyle(
                                  color: GameTheme.muted,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          unlocked
                              ? Icons.chevron_right_rounded
                              : Icons.lock_outline_rounded,
                          color: unlocked ? GameTheme.violet : GameTheme.muted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

String _labelForCategory(JobCategory category) => switch (category) {
  JobCategory.residentialElectrical => '住宅電気',
  JobCategory.constructionManagement => '施工管理',
  JobCategory.telecommunication ||
  JobCategory.telecommunicationManagement => '通信',
  JobCategory.industrialElectrical => '工場電気',
  JobCategory.highVoltageFacility => '高圧設備',
};

IconData _iconForCategory(JobCategory category) => switch (category) {
  JobCategory.residentialElectrical => Icons.home_rounded,
  JobCategory.constructionManagement => Icons.assignment_rounded,
  JobCategory.telecommunication || JobCategory.telecommunicationManagement =>
    Icons.settings_input_antenna_rounded,
  JobCategory.industrialElectrical ||
  JobCategory.highVoltageFacility => Icons.electrical_services_rounded,
};
