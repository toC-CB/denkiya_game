import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'game_theme.dart';
import 'models/job_evaluation_model.dart';
import 'models/mission_model.dart';
import 'providers/player_provider.dart';

class MissionPage extends StatefulWidget {
  final MissionModel mission;

  const MissionPage({super.key, required this.mission});

  @override
  State<MissionPage> createState() => _MissionPageState();
}

class _MissionPageState extends State<MissionPage> {
  String? selectedAnswer;
  bool _isSubmitting = false;
  int _incorrectAttempts = 0;

  Future<void> _submitAnswer() async {
    if (_isSubmitting || selectedAnswer == null) return;

    final success = selectedAnswer == widget.mission.answer;
    if (!success) {
      setState(() {
        _incorrectAttempts++;
      });
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          icon: const Icon(
            Icons.refresh_rounded,
            color: GameTheme.pink,
            size: 38,
          ),
          title: const Text('おしい！'),
          content: const Text('もう一度考えてみよう。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('再挑戦'),
            ),
          ],
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final evaluation = await context.read<PlayerProvider>().awardReward(
      money: widget.mission.rewardMoney,
      exp: widget.mission.rewardExp,
      jobId: widget.mission.stageId,
      incorrectAttempts: _incorrectAttempts,
    );

    if (!context.mounted) return;

    if (evaluation == null) {
      throw StateError('案件評価が記録されませんでした。');
    }
    _showSuccessDialog(evaluation);
  }

  void _showSuccessDialog(JobEvaluation evaluation) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.stars_rounded, color: GameTheme.gold, size: 44),
        title: const Text('ミッションクリア！'),
        content: Text(
          '${widget.mission.rewardMoney}円と'
          '${widget.mission.rewardExp} EXPを獲得！\n'
          '案件評価：${evaluation.rank.name}',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () {
              final navigator = Navigator.of(dialogContext);
              navigator.pop();
              navigator.pop();
            },
            child: const Text('次へ'),
          ),
        ],
      ),
    );
  }

  Widget _choiceTile(String choice, int index) {
    final selected = selectedAnswer == choice;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: selected ? GameTheme.lavender : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: selected ? GameTheme.violet : const Color(0xFFE9E4FF),
          width: selected ? 2 : 1,
        ),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: GameTheme.violet.withValues(alpha: 0.1),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ]
            : null,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: _isSubmitting
            ? null
            : () => setState(() => selectedAnswer = choice),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? GameTheme.violet : GameTheme.background,
                  shape: BoxShape.circle,
                ),
                child: selected
                    ? const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 19,
                      )
                    : Text(
                        String.fromCharCode(65 + index),
                        style: const TextStyle(
                          color: GameTheme.muted,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  choice,
                  style: TextStyle(
                    color: GameTheme.ink,
                    fontSize: 16,
                    fontWeight: selected ? FontWeight.w900 : FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.mission.title)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: GameTheme.lavender,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'MISSION',
                      style: TextStyle(
                        color: GameTheme.violet,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.monetization_on_rounded,
                    color: GameTheme.gold,
                    size: 19,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${widget.mission.rewardMoney}円',
                    style: const TextStyle(
                      color: GameTheme.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Icon(
                    Icons.auto_awesome_rounded,
                    color: GameTheme.violet,
                    size: 18,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '${widget.mission.rewardExp} EXP',
                    style: const TextStyle(
                      color: GameTheme.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.chat_bubble_rounded,
                            color: GameTheme.aqua,
                            size: 19,
                          ),
                          SizedBox(width: 7),
                          Text(
                            '現場からの依頼',
                            style: TextStyle(
                              color: GameTheme.muted,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.mission.question,
                        style: const TextStyle(
                          color: GameTheme.ink,
                          fontSize: 21,
                          height: 1.35,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                '答えを選んでね',
                style: TextStyle(
                  color: GameTheme.ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.separated(
                  itemCount: widget.mission.choices.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) =>
                      _choiceTile(widget.mission.choices[index], index),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: selectedAnswer == null || _isSubmitting
                    ? null
                    : _submitAnswer,
                icon: const Icon(Icons.bolt_rounded),
                label: const Text('回答する！'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
