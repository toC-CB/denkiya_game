import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/exam_repository.dart';
import 'game_theme.dart';
import 'models/exam_question_model.dart';
import 'models/qualification_model.dart';
import 'providers/player_provider.dart';

class QualificationExamPage extends StatefulWidget {
  final String qualificationId;

  const QualificationExamPage({super.key, required this.qualificationId});

  @override
  State<QualificationExamPage> createState() => _QualificationExamPageState();
}

class _QualificationExamPageState extends State<QualificationExamPage> {
  late final QualificationModel _qualification;
  late final List<ExamQuestionModel> _questions;
  late final Map<String, List<String>> _choices;
  late final int _choiceCount;
  final Map<String, String> _selectedAnswers = {};
  bool _submitted = false;
  bool _passed = false;
  int _lastScore = 0;

  @override
  void initState() {
    super.initState();
    final provider = context.read<PlayerProvider>();
    _qualification = provider.qualificationById(widget.qualificationId);
    _questions = provider.examQuestionsFor(widget.qualificationId);
    if (_questions.isEmpty) {
      throw StateError('この資格の試験問題が登録されていません。');
    }
    final progress = provider.player.progressFor(widget.qualificationId);
    _choiceCount = ExamRepository.choiceCountForStudyDays(
      studyDays: progress.studyDays,
      qualification: _qualification,
    );
    _choices = {
      for (final question in _questions)
        question.id: ExamRepository.choicesFor(
          question: question,
          choiceCount: _choiceCount,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<PlayerProvider>().player.progressFor(
      widget.qualificationId,
    );
    final canTakeExam =
        progress.status == QualificationStatus.registered || _submitted;

    return Scaffold(
      appBar: AppBar(title: Text('${_qualification.name} 試験')),
      body: canTakeExam
          ? _buildExamBody()
          : const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('受験申込済みの資格のみ受験できます。', textAlign: TextAlign.center),
              ),
            ),
    );
  }

  Widget _buildExamBody() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: GameTheme.guildCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: GameTheme.guildBorder.withValues(alpha: 0.55),
                ),
              ),
              child: Text(
                '全${_questions.length}問・$_choiceCount択 '
                '（${ExamRepository.passingScore}問以上正解で合格）',
                style: const TextStyle(
                  color: GameTheme.guildText,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 12),
            for (var index = 0; index < _questions.length; index++)
              _buildQuestionCard(_questions[index], index),
            if (_submitted) ...[
              const SizedBox(height: 12),
              Card(
                key: const Key('exam-result'),
                color: GameTheme.guildCard,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    _passed
                        ? '合格です（$_lastScore/${_questions.length}問）。'
                              '${_qualification.name}を取得しました。'
                        : '不合格です（$_lastScore/${_questions.length}問）。'
                              '受験申込済みのため、再度受験できます。',
                    style: const TextStyle(
                      color: GameTheme.guildText,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            ElevatedButton(
              key: const Key('submit-exam-button'),
              onPressed:
                  _selectedAnswers.length == _questions.length && !_passed
                  ? _submitExam
                  : null,
              child: const Text('採点する'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionCard(ExamQuestionModel question, int index) {
    final choices = _choices[question.id]!;
    return Card(
      key: Key('exam-question-${question.id}'),
      margin: const EdgeInsets.only(bottom: 12),
      color: GameTheme.guildCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: GameTheme.guildBorder.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '第${index + 1}問　${question.question}',
              style: const TextStyle(
                color: GameTheme.guildText,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            for (
              var choiceIndex = 0;
              choiceIndex < choices.length;
              choiceIndex++
            )
              _buildChoice(question, choices[choiceIndex], choiceIndex),
          ],
        ),
      ),
    );
  }

  Widget _buildChoice(
    ExamQuestionModel question,
    String choice,
    int choiceIndex,
  ) {
    final isSelected = _selectedAnswers[question.id] == choice;
    return InkWell(
      key: Key('exam-choice-${question.id}-$choiceIndex'),
      borderRadius: BorderRadius.circular(12),
      onTap: _passed
          ? null
          : () => setState(() {
              _selectedAnswers[question.id] = choice;
            }),
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? GameTheme.guildBorder : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: GameTheme.guildBorder.withValues(alpha: 0.55),
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 20,
              color: GameTheme.guildText,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(choice)),
          ],
        ),
      ),
    );
  }

  Future<void> _submitExam() async {
    final correctAnswers = _questions
        .where((question) => _selectedAnswers[question.id] == question.answer)
        .length;
    final provider = context.read<PlayerProvider>();
    final passed = await provider.submitQualificationExam(
      qualificationId: widget.qualificationId,
      correctAnswers: correctAnswers,
    );
    if (!mounted) return;

    setState(() {
      _lastScore = correctAnswers;
      _passed = passed;
      _submitted = true;
    });
    if (passed) {
      final unlockedCategories = provider
          .categoriesUnlockedByQualification(_qualification.name)
          .map((category) => category.label)
          .join('・');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$unlockedCategoriesの案件が解放されました')));
    }
  }
}
