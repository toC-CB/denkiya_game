class ExamQuestionModel {
  final String id;
  final String question;
  final List<String> choices;
  final String answer;

  const ExamQuestionModel({
    required this.id,
    required this.question,
    required this.choices,
    required this.answer,
  });
}
