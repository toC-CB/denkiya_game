import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'game_theme.dart';
import 'models/qualification_model.dart';
import 'qualification_exam_page.dart';
import 'providers/player_provider.dart';

class QualificationPage extends StatelessWidget {
  const QualificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PlayerProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('資格一覧')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '体力  ${provider.stamina}/${provider.maxStamina}',
                  style: const TextStyle(
                    color: GameTheme.guildText,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '行動力  ${provider.actionPoints}/${provider.maxActionPoints}',
                  style: const TextStyle(
                    color: GameTheme.guildText,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  key: const Key('sleep-button'),
                  onPressed: () async {
                    await context.read<PlayerProvider>().sleep();
                  },
                  icon: const Icon(Icons.bedtime_rounded),
                  label: const Text('睡眠して翌日へ'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ...provider.qualifications.map((qualification) {
            final progress = provider.player.progressFor(qualification.id);
            return _QualificationCard(
              qualification: qualification,
              progress: progress,
              onStudy: () async {
                final studied = await context
                    .read<PlayerProvider>()
                    .studyQualification(qualificationId: qualification.id);
                if (!context.mounted || studied) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('体力または行動力が不足しています')),
                );
              },
              onRegister: () async {
                final currentProvider = context.read<PlayerProvider>();
                if (currentProvider.money < qualification.examFee) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('所持金が不足しています')));
                  return;
                }

                await currentProvider.registerQualificationExam(
                  qualificationId: qualification.id,
                );
              },
              onTakeExam: provider.supportsQualificationExam(qualification.id)
                  ? () {
                      Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (_) => QualificationExamPage(
                            qualificationId: qualification.id,
                          ),
                        ),
                      );
                    }
                  : null,
            );
          }),
        ],
      ),
    );
  }
}

class _QualificationCard extends StatelessWidget {
  final QualificationModel qualification;
  final QualificationProgress progress;
  final VoidCallback onStudy;
  final VoidCallback onRegister;
  final VoidCallback? onTakeExam;

  const _QualificationCard({
    required this.qualification,
    required this.progress,
    required this.onStudy,
    required this.onRegister,
    required this.onTakeExam,
  });

  @override
  Widget build(BuildContext context) {
    final canRegister = progress.status == QualificationStatus.examReady;
    final isRegistered = progress.status == QualificationStatus.registered;
    final isAcquired = progress.status == QualificationStatus.acquired;

    return Card(
      key: Key('qualification-${qualification.id}'),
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
              qualification.name,
              style: const TextStyle(
                color: GameTheme.guildText,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text('状態：${progress.status.label}'),
            const SizedBox(height: 4),
            Text(
              '勉強日数：${progress.studyDays}日 '
              '（最低${qualification.minimumStudyDays}日・'
              '推奨${qualification.recommendedStudyDays}日）',
            ),
            const SizedBox(height: 4),
            Text('受験料：${qualification.examFee}円'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  key: Key('study-${qualification.id}'),
                  onPressed: isAcquired ? null : onStudy,
                  icon: const Icon(Icons.menu_book_rounded),
                  label: const Text('1日勉強する'),
                ),
                if (canRegister)
                  ElevatedButton(
                    key: Key('exam-${qualification.id}'),
                    onPressed: onRegister,
                    child: const Text('受験を申し込む'),
                  ),
                if (isRegistered) const Chip(label: Text('受験申込済')),
                if (isRegistered && onTakeExam != null)
                  ElevatedButton(
                    key: Key('take-exam-button-${qualification.id}'),
                    onPressed: onTakeExam,
                    child: const Text('試験を受ける'),
                  ),
                if (isAcquired) const Chip(label: Text('取得済')),
              ],
            ),
            if (qualification.name == '第一種電気工事士') ...[
              const SizedBox(height: 8),
              const Text(
                '第一種電気工事士の試験は後続対応予定',
                style: TextStyle(
                  color: GameTheme.guildMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
