import 'package:denkiya_game/data/mission_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    '20 missions are grouped into five missions for each supported stage',
    () {
      const supportedStageIds = [
        'lighting',
        'outlet',
        'leakage',
        'aircon_circuit',
      ];

      final missions = MissionRepository.missions;

      expect(missions, hasLength(20));
      expect(missions.map((mission) => mission.id).toSet(), hasLength(20));
      expect(
        missions.every(
          (mission) => supportedStageIds.contains(mission.stageId),
        ),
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
    },
  );
}
