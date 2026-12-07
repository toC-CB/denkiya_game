import 'package:denkiya_game/data/qualification_repository.dart';
import 'package:denkiya_game/models/job_category.dart';
import 'package:denkiya_game/models/player_model.dart';
import 'package:denkiya_game/models/qualification_model.dart';
import 'package:denkiya_game/providers/player_provider.dart';
import 'package:denkiya_game/services/save_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'passing electrical construction management exam adds license and category',
    () async {
      final provider = await _providerWithRegisteredExam(
        QualificationRepository.secondClassElectricalConstructionManagementId,
      );

      expect(
        await provider.submitQualificationExam(
          qualificationId: QualificationRepository
              .secondClassElectricalConstructionManagementId,
          correctAnswers: 7,
        ),
        isTrue,
      );
      expect(provider.player.licenses, ['2級電気工事施工管理技士']);
      expect(provider.player.unlockedJobCategories, [
        JobCategory.constructionManagement,
      ]);
    },
  );

  test('passing telecommunication construction management exam adds license and category', () async {
    final provider = await _providerWithRegisteredExam(
      QualificationRepository
          .secondClassTelecommunicationConstructionManagementId,
    );

    expect(
      await provider.submitQualificationExam(
        qualificationId: QualificationRepository
            .secondClassTelecommunicationConstructionManagementId,
        correctAnswers: 7,
      ),
      isTrue,
    );
    expect(provider.player.licenses, ['2級電気通信施工管理技士']);
    expect(provider.player.unlockedJobCategories, [
      JobCategory.telecommunication,
    ]);
  });
}

Future<PlayerProvider> _providerWithRegisteredExam(
  String qualificationId,
) async {
  await SaveService.save(
    PlayerModel.initial().copyWith(
      qualificationProgress: {
        qualificationId: const QualificationProgress(
          studyDays: 10,
          status: QualificationStatus.registered,
        ),
      },
    ),
  );
  final provider = PlayerProvider();
  await provider.load();
  return provider;
}
