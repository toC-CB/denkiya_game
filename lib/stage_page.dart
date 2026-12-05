import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/mission_repository.dart';
import 'data/stage_repository.dart';
import 'game_theme.dart';
import 'mission_page.dart';
import 'providers/player_provider.dart';

class StagePage extends StatelessWidget {
  const StagePage({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();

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
          ...StageRepository.stages.map((stage) {
            final levelOk = player.level >= stage.requiredLevel;
            final toolOk =
                stage.requiredTool == null ||
                player.tools.contains(stage.requiredTool);
            final unlocked = levelOk && toolOk;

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
                            unlocked
                                ? Icons.electrical_services_rounded
                                : Icons.lock_rounded,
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
