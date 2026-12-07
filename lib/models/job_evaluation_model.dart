enum JobEvaluationRank {
  S,
  A,
  B,
  C,
  D;

  static JobEvaluationRank fromIncorrectAttempts(int incorrectAttempts) {
    if (incorrectAttempts < 0) {
      throw ArgumentError.value(
        incorrectAttempts,
        'incorrectAttempts',
        '誤答回数は0以上で指定してください。',
      );
    }

    return switch (incorrectAttempts) {
      0 => JobEvaluationRank.S,
      1 => JobEvaluationRank.A,
      2 => JobEvaluationRank.B,
      3 => JobEvaluationRank.C,
      _ => JobEvaluationRank.D,
    };
  }
}

class JobEvaluation {
  final String jobId;
  final JobEvaluationRank rank;
  final int incorrectAttempts;

  const JobEvaluation({
    required this.jobId,
    required this.rank,
    required this.incorrectAttempts,
  });

  Map<String, Object> toJson() {
    return {
      'jobId': jobId,
      'rank': rank.name,
      'incorrectAttempts': incorrectAttempts,
    };
  }

  factory JobEvaluation.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('案件評価の保存形式が不正です。');
    }

    final jobId = value['jobId'];
    final rankName = value['rank'];
    final incorrectAttempts = value['incorrectAttempts'];
    if (jobId is! String ||
        jobId.isEmpty ||
        rankName is! String ||
        incorrectAttempts is! int ||
        incorrectAttempts < 0) {
      throw const FormatException('案件評価の項目が不正です。');
    }

    final rank = JobEvaluationRank.values.firstWhere(
      (candidate) => candidate.name == rankName,
      orElse: () => throw FormatException('未知の案件評価ランクです: $rankName'),
    );

    return JobEvaluation(
      jobId: jobId,
      rank: rank,
      incorrectAttempts: incorrectAttempts,
    );
  }
}
