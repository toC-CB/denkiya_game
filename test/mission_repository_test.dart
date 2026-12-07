import 'package:denkiya_game/data/mission_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('missions are grouped into five missions for each supported stage', () {
    const supportedStageIds = [
      'lighting',
      'outlet',
      'leakage',
      'aircon_circuit',
      'construction_management_schedule',
      'construction_management_safety_patrol',
      'construction_management_plan_review',
    ];

    final missions = MissionRepository.missions;

    expect(missions, hasLength(35));
    expect(missions.map((mission) => mission.id).toSet(), hasLength(35));
    expect(
      missions.every((mission) => supportedStageIds.contains(mission.stageId)),
      isTrue,
    );

    for (final stageId in supportedStageIds) {
      final stageMissions = missions
          .where((mission) => mission.stageId == stageId)
          .toList();

      expect(stageMissions, hasLength(5), reason: '案件ID: $stageId');
      for (final mission in stageMissions) {
        expect(
          mission.choices,
          contains(mission.answer),
          reason: '問題ID: ${mission.id}',
        );
      }
    }
  });
}
