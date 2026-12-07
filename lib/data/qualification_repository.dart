import '../models/job_category.dart';
import '../models/qualification_model.dart';

class QualificationRepository {
  static const secondClassElectricianId = 'second_class_electrician';
  static const firstClassElectricianId = 'first_class_electrician';
  static const secondClassElectricalConstructionManagementId =
      'second_class_electrical_construction_management';
  static const secondClassTelecommunicationConstructionManagementId =
      'second_class_telecommunication_construction_management';

  static const Map<String, List<JobCategory>> categoryUnlocksByQualification = {
    '第二種電気工事士': [JobCategory.residentialElectrical],
    '第一種電気工事士': [
      JobCategory.industrialElectrical,
      JobCategory.highVoltageFacility,
    ],
    '2級施工管理技士': [JobCategory.constructionManagement],
    '1級施工管理技士': [JobCategory.constructionManagement],
    '2級電気工事施工管理技士': [JobCategory.constructionManagement],
    '1級電気工事施工管理技士': [JobCategory.constructionManagement],
    '2級電気通信施工管理技士': [JobCategory.telecommunication],
    '1級電気通信施工管理技士': [
      JobCategory.telecommunication,
      JobCategory.telecommunicationManagement,
    ],
  };

  static const qualifications = [
    QualificationModel(
      id: secondClassElectricianId,
      name: '第二種電気工事士',
      minimumStudyDays: 10,
      recommendedStudyDays: 30,
      examFee: 13000,
    ),
    QualificationModel(
      id: firstClassElectricianId,
      name: '第一種電気工事士',
      minimumStudyDays: 20,
      recommendedStudyDays: 60,
      examFee: 20000,
    ),
    QualificationModel(
      id: secondClassElectricalConstructionManagementId,
      name: '2級電気工事施工管理技士',
      minimumStudyDays: 10,
      recommendedStudyDays: 30,
      examFee: 13000,
    ),
    QualificationModel(
      id: secondClassTelecommunicationConstructionManagementId,
      name: '2級電気通信施工管理技士',
      minimumStudyDays: 10,
      recommendedStudyDays: 30,
      examFee: 13000,
    ),
  ];

  static QualificationModel byId(String id) {
    for (final qualification in qualifications) {
      if (qualification.id == id) return qualification;
    }

    throw ArgumentError.value(id, 'id', '登録されていない資格IDです。');
  }

  static List<JobCategory> categoriesUnlockedBy(Iterable<String> licenses) {
    final categories = <JobCategory>{};
    for (final license in licenses) {
      categories.addAll(categoryUnlocksByQualification[license] ?? const []);
    }

    return List.unmodifiable(categories);
  }
}
