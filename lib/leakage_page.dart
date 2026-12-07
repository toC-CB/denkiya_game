import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'game_theme.dart';
import 'providers/player_provider.dart';
import 'reward_page.dart';

class LeakagePage extends StatefulWidget {
  const LeakagePage({super.key});

  @override
  State<LeakagePage> createState() => _LeakagePageState();
}

class _LeakagePageState extends State<LeakagePage> {
  String result = '';
  bool _completionStarted = false;
  int _incorrectAttempts = 0;

  Future<void> selectAnswer(String answer) async {
    if (answer == 'B') {
      if (_completionStarted) return;
      setState(() {
        _completionStarted = true;
      });

      final evaluation = await context.read<PlayerProvider>().awardReward(
        money: 5000,
        exp: 200,
        jobId: 'leakage',
        incorrectAttempts: _incorrectAttempts,
      );

      if (!mounted) return;
      if (evaluation == null) {
        throw StateError('案件評価が記録されませんでした。');
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RewardPage(evaluation: evaluation),
        ),
      );
    } else {
      setState(() {
        _incorrectAttempts++;
        result = 'まだ異常回路じゃないみたい。別の回路を調べよう！';
      });
    }
  }

  Widget answerButton(String letter) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: _completionStarted ? null : () => selectAnswer(letter),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: GameTheme.lavender,
                child: Text(
                  letter,
                  style: const TextStyle(
                    color: GameTheme.violet,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  '$letter回路',
                  style: const TextStyle(
                    color: GameTheme.ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: GameTheme.aqua,
                size: 17,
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
      appBar: AppBar(title: const Text('漏電調査')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [GameTheme.ink, Color(0xFF514778)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(26),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.electric_bolt_rounded,
                      color: GameTheme.gold,
                      size: 36,
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '異常回路を見つけよう！',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            '絶縁抵抗の測定結果を確認してね',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.manage_search_rounded,
                        color: GameTheme.violet,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '漏電している回路を選んでください',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: GameTheme.ink,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              answerButton('A'),
              const SizedBox(height: 10),
              answerButton('B'),
              const SizedBox(height: 10),
              answerButton('C'),
              const SizedBox(height: 12),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: result.isEmpty
                    ? const SizedBox.shrink()
                    : Text(
                        result,
                        key: ValueKey(result),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: GameTheme.pink,
                          fontWeight: FontWeight.w800,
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
