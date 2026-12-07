import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'game_theme.dart';
import 'providers/player_provider.dart';
import 'reward_page.dart';

class PuzzlePage extends StatefulWidget {
  const PuzzlePage({super.key});

  @override
  State<PuzzlePage> createState() => _PuzzlePageState();
}

class _PuzzlePageState extends State<PuzzlePage> {
  String result = '';
  bool _completionStarted = false;
  int _incorrectAttempts = 0;

  Future<void> success() async {
    if (_completionStarted) return;
    _completionStarted = true;

    final evaluation = await context.read<PlayerProvider>().awardReward(
      money: 1000,
      exp: 50,
      jobId: 'lighting',
      incorrectAttempts: _incorrectAttempts,
    );

    if (!mounted) return;
    if (evaluation == null) {
      throw StateError('案件評価が記録されませんでした。');
    }

    setState(() {
      result = '正解！照明が点灯しました';
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RewardPage(evaluation: evaluation),
        ),
      );
    });
  }

  Widget cableBox(String name, Color accent) {
    return Container(
      width: 220,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent, width: 2),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.14),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.cable_rounded, color: accent),
          const SizedBox(width: 12),
          Text(
            name,
            style: const TextStyle(
              color: GameTheme.ink,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const Spacer(),
          const Icon(Icons.open_with_rounded, color: GameTheme.muted, size: 19),
        ],
      ),
    );
  }

  Widget draggableCable({
    required String data,
    required String label,
    required Color color,
  }) {
    return Draggable<String>(
      data: data,
      feedback: Material(
        color: Colors.transparent,
        child: cableBox(label, color),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: cableBox(label, color)),
      child: cableBox(label, color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ケーブル接続ミッション')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [GameTheme.violet, GameTheme.aqua],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(26),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.lightbulb_circle_rounded,
                      color: GameTheme.gold,
                      size: 54,
                    ),
                    SizedBox(height: 8),
                    Text(
                      '照明回路に使うケーブルは？',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      '正しいケーブルをドラッグして接続しよう',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: Column(
                  children: [
                    draggableCable(
                      data: 'vvf16',
                      label: 'VVF 1.6',
                      color: GameTheme.aqua,
                    ),
                    const SizedBox(height: 12),
                    draggableCable(
                      data: 'vvf20',
                      label: 'VVF 2.0',
                      color: GameTheme.pink,
                    ),
                    const SizedBox(height: 12),
                    draggableCable(
                      data: 'lan',
                      label: 'LANケーブル',
                      color: GameTheme.gold,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              DragTarget<String>(
                onAcceptWithDetails: (details) async {
                  if (details.data == 'vvf16') {
                    await success();
                  } else {
                    setState(() {
                      _incorrectAttempts++;
                      result = 'まだ違うみたい。別のケーブルを試そう！';
                    });
                  }
                },
                builder: (context, candidateData, rejectedData) {
                  final hovering = candidateData.isNotEmpty;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: hovering ? GameTheme.lavender : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: hovering ? GameTheme.violet : GameTheme.aqua,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.power_rounded,
                          color: hovering ? GameTheme.violet : GameTheme.aqua,
                          size: 34,
                        ),
                        const SizedBox(height: 7),
                        const Text(
                          'ここにケーブルを接続',
                          style: TextStyle(
                            color: GameTheme.ink,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: result.isEmpty
                    ? const SizedBox.shrink()
                    : Text(
                        result,
                        key: ValueKey(result),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: result.startsWith('正解')
                              ? GameTheme.violet
                              : GameTheme.pink,
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
