import 'package:denkiya_game/data/exam_repository.dart';
import 'package:denkiya_game/data/qualification_repository.dart';
import 'package:denkiya_game/models/player_model.dart';
import 'package:denkiya_game/models/qualification_model.dart';
import 'package:denkiya_game/providers/player_provider.dart';
import 'package:denkiya_game/qualification_exam_page.dart';
import 'package:denkiya_game/services/save_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('choice count follows second-class study-day thresholds', () {
    final qualification = QualificationRepository.byId(
      QualificationRepository.secondClassElectricianId,
    );

    expect(
      ExamRepository.choiceCountForStudyDays(
        studyDays: 0,
        qualification: qualification,
      ),
      10,
    );
    expect(
      ExamRepository.choiceCountForStudyDays(
        studyDays: 3,
        qualification: qualification,
      ),
      10,
    );
    expect(
      ExamRepository.choiceCountForStudyDays(
        studyDays: 4,
        qualification: qualification,
      ),
      5,
    );
    expect(
      ExamRepository.choiceCountForStudyDays(
        studyDays: 9,
        qualification: qualification,
      ),
      5,
    );
    expect(
      ExamRepository.choiceCountForStudyDays(
        studyDays: 10,
        qualification: qualification,
      ),
      4,
    );
    expect(
      ExamRepository.choiceCountForStudyDays(
        studyDays: 30,
        qualification: qualification,
      ),
      3,
    );
    expect(
      ExamRepository.choiceCountForStudyDays(
        studyDays: 40,
        qualification: qualification,
      ),
      2,
    );
  });

  test('repository provides ten valid sample questions', () {
    expect(ExamRepository.secondClassElectricianQuestions, hasLength(10));

    for (final question in ExamRepository.secondClassElectricianQuestions) {
      expect(question.choices, hasLength(10));
      expect(question.choices.toSet(), hasLength(10));
      expect(question.choices, contains(question.answer));
    }

    for (final questions in [
      ExamRepository.secondClassElectricalConstructionManagementQuestions,
      ExamRepository
          .secondClassTelecommunicationConstructionManagementQuestions,
    ]) {
      expect(questions, hasLength(10));
      for (final question in questions) {
        expect(question.choices, hasLength(10));
        expect(question.choices.toSet(), hasLength(10));
        expect(question.choices, contains(question.answer));
      }
    }
  });

  testWidgets('unregistered players cannot take the exam', (tester) async {
    final provider = PlayerProvider();
    await provider.load();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          home: QualificationExamPage(
            qualificationId: QualificationRepository.secondClassElectricianId,
          ),
        ),
      ),
    );

    expect(find.text('受験申込済みの資格のみ受験できます。'), findsOneWidget);
    expect(find.byKey(const Key('submit-exam-button')), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
  });

  testWidgets('telecommunication qualification loads its configured exam', (
    tester,
  ) async {
    const qualificationId = QualificationRepository
        .secondClassTelecommunicationConstructionManagementId;
    await SaveService.save(
      PlayerModel.initial().copyWith(
        qualificationProgress: const {
          qualificationId: QualificationProgress(
            studyDays: 10,
            status: QualificationStatus.registered,
          ),
        },
      ),
    );
    final provider = PlayerProvider();
    await provider.load();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(
          home: QualificationExamPage(qualificationId: qualificationId),
        ),
      ),
    );

    expect(find.text('2級電気通信施工管理技士 試験'), findsOneWidget);
    expect(find.text('全10問・4択 （7問以上正解で合格）'), findsOneWidget);
    expect(
      find.byKey(
        const Key(
          'exam-question-second_class_telecommunication_construction_management_001',
        ),
      ),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
  });

  testWidgets('registered player passes with seven correct answers', (
    tester,
  ) async {
    await SaveService.save(
      PlayerModel.initial().copyWith(
        qualificationProgress: const {
          'second_class_electrician': QualificationProgress(
            studyDays: 10,
            status: QualificationStatus.registered,
          ),
        },
      ),
    );
    final provider = PlayerProvider();
    await provider.load();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          home: QualificationExamPage(
            qualificationId: QualificationRepository.secondClassElectricianId,
          ),
        ),
      ),
    );
    expect(find.text('全10問・4択 （7問以上正解で合格）'), findsOneWidget);
    expect(find.byKey(const Key('submit-exam-button')), findsOneWidget);

    final questions = ExamRepository.secondClassElectricianQuestions;
    for (var index = 0; index < questions.length; index++) {
      final question = questions[index];
      final questionFinder = find.byKey(Key('exam-question-${question.id}'));
      await tester.ensureVisible(questionFinder);
      await tester.pumpAndSettle();
      if (index < 7) {
        await tester.tap(find.text(question.answer).first);
      } else {
        var wrongChoiceIndex = 0;
        final firstChoiceText = find.descendant(
          of: find.byKey(Key('exam-choice-${question.id}-0')),
          matching: find.byType(Text),
        );
        if (tester.widget<Text>(firstChoiceText).data == question.answer) {
          wrongChoiceIndex = 1;
        }
        await tester.tap(
          find.byKey(Key('exam-choice-${question.id}-$wrongChoiceIndex')),
        );
      }
      await tester.pump();
    }
    await tester.ensureVisible(find.byKey(const Key('submit-exam-button')));
    await tester.tap(find.byKey(const Key('submit-exam-button')));
    await tester.pumpAndSettle();

    expect(find.textContaining('合格です（7/10問）'), findsOneWidget);
    expect(find.text('住宅電気工事の案件が解放されました'), findsOneWidget);
    expect(
      provider.player
          .progressFor(QualificationRepository.secondClassElectricianId)
          .status,
      QualificationStatus.acquired,
    );
    expect(provider.player.licenses, ['第二種電気工事士']);

    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
  });
}
