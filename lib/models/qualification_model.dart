enum QualificationStatus {
  notStarted,
  studying,
  examReady,
  registered,
  acquired;

  String get label => switch (this) {
    QualificationStatus.notStarted => '未着手',
    QualificationStatus.studying => '勉強中',
    QualificationStatus.examReady => '受験可能',
    QualificationStatus.registered => '受験申込済',
    QualificationStatus.acquired => '取得済',
  };
}

class QualificationModel {
  final String id;
  final String name;
  final int minimumStudyDays;
  final int recommendedStudyDays;
  final int examFee;

  const QualificationModel({
    required this.id,
    required this.name,
    required this.minimumStudyDays,
    required this.recommendedStudyDays,
    required this.examFee,
  });
}

class QualificationProgress {
  final int studyDays;
  final QualificationStatus status;

  const QualificationProgress({
    this.studyDays = 0,
    this.status = QualificationStatus.notStarted,
  });
}
