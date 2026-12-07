import 'package:denkiya_game/data/qualification_repository.dart';
import 'package:denkiya_game/models/player_model.dart';
import 'package:denkiya_game/models/qualification_model.dart';
import 'package:denkiya_game/qualification_page.dart';
import 'package:denkiya_game/providers/player_provider.dart';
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

  testWidgets('shows qualification requirements, status, and exam fee', (
    tester,
  ) async {
    final provider = PlayerProvider();
    await provider.load();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(home: QualificationPage()),
      ),
    );

    final listView = find.byType(ListView);
    for (final qualification in provider.qualifications) {
      await tester.dragUntilVisible(
        find.text(qualification.name),
        listView,
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      expect(find.text('状態：未着手'), findsWidgets);
      expect(
        find.text(
          '勉強日数：0日 '
          '（最低${qualification.minimumStudyDays}日・'
          '推奨${qualification.recommendedStudyDays}日）',
        ),
        findsWidgets,
      );
      expect(find.text('受験料：${qualification.examFee}円'), findsWidgets);
    }

    await tester.dragUntilVisible(
      find.text('第一種電気工事士の試験は後続対応予定'),
      listView,
      const Offset(0, -300),
    );
    expect(find.text('第一種電気工事士の試験は後続対応予定'), findsOneWidget);

    provider.dispose();
  });

  testWidgets('registered second-class qualification opens its exam', (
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
        child: const MaterialApp(home: QualificationPage()),
      ),
    );

    final examButton = find.byKey(
      const Key(
        'take-exam-button-${QualificationRepository.secondClassElectricianId}',
      ),
    );
    await tester.dragUntilVisible(
      examButton,
      find.byType(ListView),
      const Offset(0, -300),
    );
    await tester.tap(examButton);
    await tester.pumpAndSettle();

    expect(find.text('第二種電気工事士 試験'), findsOneWidget);
    expect(find.text('全10問・4択 （7問以上正解で合格）'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
  });

  testWidgets('studying and sleeping update the qualification page', (
    tester,
  ) async {
    final provider = PlayerProvider();
    await provider.load();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(home: QualificationPage()),
      ),
    );

    await tester.tap(
      find.byKey(
        const Key('study-${QualificationRepository.secondClassElectricianId}'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('状態：勉強中'), findsOneWidget);
    expect(find.text('勉強日数：1日 （最低10日・推奨30日）'), findsOneWidget);
    expect(find.text('体力  95/100'), findsOneWidget);
    expect(find.text('行動力  80/100'), findsOneWidget);

    await tester.tap(find.byKey(const Key('sleep-button')));
    await tester.pumpAndSettle();

    expect(find.text('体力  100/100'), findsOneWidget);
    expect(find.text('行動力  100/100'), findsOneWidget);
    expect(provider.player.ageDays, 2);

    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
  });

  testWidgets('shows a warning when study resources are insufficient', (
    tester,
  ) async {
    final provider = PlayerProvider();
    await provider.load();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(home: QualificationPage()),
      ),
    );

    for (var day = 0; day < 5; day++) {
      await provider.studyQualification(
        qualificationId: QualificationRepository.secondClassElectricianId,
      );
    }
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(
        const Key('study-${QualificationRepository.secondClassElectricianId}'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('体力または行動力が不足しています'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
  });
}
