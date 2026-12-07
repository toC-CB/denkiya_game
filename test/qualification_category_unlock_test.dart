import 'package:denkiya_game/data/qualification_repository.dart';
import 'package:denkiya_game/models/job_category.dart';
import 'package:denkiya_game/models/player_model.dart';
import 'package:denkiya_game/models/stage_model.dart';
import 'package:denkiya_game/providers/player_provider.dart';
import 'package:denkiya_game/services/save_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('second-class electrician unlocks residential electrical', () async {
    final provider = await _providerWithLicenses([
      PlayerModel.secondClassElectrician,
    ]);

    expect(provider.player.unlockedJobCategories, [
      JobCategory.residentialElectrical,
    ]);
  });

  test(
    'first-class electrician unlocks industrial and high-voltage work',
    () async {
      final provider = await _providerWithLicenses([
        PlayerModel.firstClassElectrician,
      ]);

      expect(provider.player.unlockedJobCategories, [
        JobCategory.industrialElectrical,
        JobCategory.highVoltageFacility,
      ]);
    },
  );

  test(
    'construction management qualifications unlock their shared category',
    () async {
      final provider = await _providerWithLicenses([
        PlayerModel.secondClassElectricalConstructionManagementEngineer,
        PlayerModel.firstClassElectricalConstructionManagementEngineer,
      ]);

      expect(provider.player.unlockedJobCategories, [
        JobCategory.constructionManagement,
      ]);
    },
  );

  test(
    'telecommunication management qualifications unlock categories',
    () async {
      final provider = await _providerWithLicenses([
        PlayerModel.secondClassTelecommunicationConstructionManagementEngineer,
        PlayerModel.firstClassTelecommunicationConstructionManagementEngineer,
      ]);

      expect(provider.player.unlockedJobCategories, [
        JobCategory.telecommunication,
        JobCategory.telecommunicationManagement,
      ]);
    },
  );

  test('multiple licenses accumulate category unlocks', () async {
    final provider = await _providerWithLicenses([
      PlayerModel.secondClassElectrician,
      PlayerModel.firstClassElectrician,
      PlayerModel.secondClassTelecommunicationConstructionManagementEngineer,
    ]);

    expect(provider.player.unlockedJobCategories, [
      JobCategory.residentialElectrical,
      JobCategory.industrialElectrical,
      JobCategory.highVoltageFacility,
      JobCategory.telecommunication,
    ]);
  });

  test('stage qualification is required only when configured', () async {
    final provider = await _providerWithLicenses([
      PlayerModel.secondClassElectrician,
    ]);
    const qualificationRestrictedStage = StageModel(
      id: 'restricted',
      name: '資格必須案件',
      category: JobCategory.residentialElectrical,
      reward: 100,
      exp: 10,
      requiredLevel: 1,
      requiredQualification: PlayerModel.firstClassElectrician,
    );
    const unrestrictedStage = StageModel(
      id: 'unrestricted',
      name: '資格不要案件',
      category: JobCategory.residentialElectrical,
      reward: 100,
      exp: 10,
      requiredLevel: 1,
    );

    expect(provider.canAccessStage(qualificationRestrictedStage), isFalse);
    expect(provider.canAccessStage(unrestrictedStage), isTrue);
  });

  test('legacy save fills missing categories from licenses', () async {
    SharedPreferences.setMockInitialValues({
      'currentQualification':
          PlayerModel.firstClassConstructionManagementEngineer,
      'tools': <String>[],
    });
    final provider = PlayerProvider();
    await provider.load();

    expect(provider.player.licenses, [
      PlayerModel.firstClassConstructionManagementEngineer,
    ]);
    expect(provider.player.unlockedJobCategories, [
      JobCategory.constructionManagement,
    ]);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getStringList('unlockedJobCategories'), [
      JobCategory.constructionManagement.name,
    ]);
  });

  test(
    'category restoration preserves previously unlocked categories',
    () async {
      final provider = await _providerWithLicenses(
        [PlayerModel.firstClassElectrician],
        existingCategories: const [JobCategory.residentialElectrical],
      );

      expect(provider.player.unlockedJobCategories, [
        JobCategory.residentialElectrical,
        JobCategory.industrialElectrical,
        JobCategory.highVoltageFacility,
      ]);
    },
  );

  test('category mapping ignores licenses without a mapping', () {
    expect(
      QualificationRepository.categoriesUnlockedBy(const ['未対応資格']),
      isEmpty,
    );
  });
}

Future<PlayerProvider> _providerWithLicenses(
  List<String> licenses, {
  List<JobCategory> existingCategories = const [],
}) async {
  await SaveService.save(
    PlayerModel.initial().copyWith(
      licenses: licenses,
      unlockedJobCategories: existingCategories,
    ),
  );
  final provider = PlayerProvider();
  await provider.load();
  return provider;
}
