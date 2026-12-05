import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'game_theme.dart';
import 'models/guild_rank.dart';
import 'providers/player_provider.dart';
import 'stage_page.dart';
import 'tool_shop_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final playerProvider = PlayerProvider();
  await playerProvider.load();

  runApp(
    ChangeNotifierProvider(
      create: (_) => playerProvider,
      child: const DenkiyaApp(),
    ),
  );
}

class DenkiyaApp extends StatelessWidget {
  const DenkiyaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: GameTheme.light,
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final PlayerProvider _playerProvider;
  late int _lastObservedLevel;
  bool _isLevelingUp = false;

  @override
  void initState() {
    super.initState();
    _playerProvider = context.read<PlayerProvider>();
    _lastObservedLevel = _playerProvider.level;
    _playerProvider.addListener(_handlePlayerUpdate);
  }

  @override
  void dispose() {
    _playerProvider.removeListener(_handlePlayerUpdate);
    super.dispose();
  }

  void _handlePlayerUpdate() {
    final newLevel = _playerProvider.level;
    if (newLevel <= _lastObservedLevel) {
      return;
    }

    final oldLevel = _lastObservedLevel;
    _lastObservedLevel = newLevel;

    setState(() {
      _isLevelingUp = true;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      await _showProgressionEvents(oldLevel, newLevel);

      if (!mounted) return;
      setState(() {
        _isLevelingUp = false;
      });
    });
  }

  Future<void> _showProgressionEvents(int oldLevel, int newLevel) async {
    for (final unlockedRank in ranksUnlockedBetween(oldLevel, newLevel)) {
      if (!mounted) return;

      final previousRank = GuildRank.values[unlockedRank.index - 1];
      await _showPromotionDialog(previousRank, unlockedRank);
    }

    if (!mounted) return;
    await _showLevelUpDialog(oldLevel, newLevel);
  }

  Future<void> _showPromotionDialog(GuildRank previousRank, GuildRank newRank) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: GameTheme.guildCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: const BorderSide(color: GameTheme.guildBorder, width: 2),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _GuildCrest(size: 54),
            const SizedBox(height: 8),
            const Text(
              'ギルド昇格',
              style: TextStyle(
                color: GameTheme.guildBorder,
                fontSize: 23,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              previousRank.label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: previousRank.color,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 7),
              child: Icon(
                Icons.arrow_downward_rounded,
                color: GameTheme.guildBorder,
              ),
            ),
            Text(
              newRank.label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: newRank.color,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'おめでとうございます！',
              style: TextStyle(
                color: GameTheme.guildText,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              promotionMessageFor(newRank),
              textAlign: TextAlign.center,
              style: const TextStyle(color: GameTheme.guildMuted, height: 1.4),
            ),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: GameTheme.guildBorder,
                foregroundColor: GameTheme.guildBackground,
              ),
              child: const Text('昇格を受ける'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showLevelUpDialog(int oldLevel, int newLevel) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: GameTheme.guildCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: const BorderSide(color: GameTheme.guildBorder, width: 2),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.bolt_rounded,
              color: GameTheme.guildBorder,
              size: 58,
            ),
            const SizedBox(height: 8),
            const Text(
              '⚡ LEVEL UP ⚡',
              style: TextStyle(
                color: GameTheme.guildText,
                fontSize: 23,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Lv $oldLevel  →  Lv $newLevel',
              style: const TextStyle(
                color: GameTheme.guildBorder,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: GameTheme.guildBorder,
                foregroundColor: GameTheme.guildBackground,
              ),
              child: const Text('OK'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final rank = rankForLevel(player.level);
    final nextRank = nextRankForLevel(player.level);
    final expInLevel = player.exp % 100;
    final remainingExp = 100 - expInLevel;
    final expProgress = expInLevel / 100;
    final progressPercent = (expProgress * 100).round();

    return Scaffold(
      backgroundColor: GameTheme.guildBackground,
      appBar: AppBar(
        backgroundColor: GameTheme.guildBackground,
        foregroundColor: GameTheme.guildText,
        title: const Row(
          children: [
            _GuildCrest(size: 34),
            SizedBox(width: 10),
            Text(
              '電工ギルド',
              style: TextStyle(
                color: GameTheme.guildText,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'GUILD MEMBER',
                style: TextStyle(
                  color: GameTheme.guildMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 10),
              AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: GameTheme.guildCard,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: GameTheme.guildBorder,
                    width: _isLevelingUp ? 2.5 : 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: GameTheme.guildBorder.withValues(
                        alpha: _isLevelingUp ? 0.6 : 0.12,
                      ),
                      blurRadius: _isLevelingUp ? 28 : 10,
                      spreadRadius: _isLevelingUp ? 2 : 0,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const _GuildCrest(size: 58),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '電工ギルド所属',
                                style: TextStyle(
                                  color: GameTheme.guildMuted,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                rank.label,
                                style: TextStyle(
                                  color: rank.color,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: GameTheme.guildBackground,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: rank.color),
                          ),
                          child: Text(
                            'Lv ${player.level}',
                            style: TextStyle(
                              color: rank.color,
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: GameTheme.guildBackground,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.account_balance_wallet_rounded,
                            color: GameTheme.guildBorder,
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              '所持金',
                              style: TextStyle(
                                color: GameTheme.guildMuted,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            '${player.money}円',
                            style: const TextStyle(
                              color: GameTheme.guildText,
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Expanded(
                          child: Text(
                            '次のレベルまで',
                            style: TextStyle(
                              color: GameTheme.guildText,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          '$remainingExp EXP',
                          style: const TextStyle(
                            color: GameTheme.expStart,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    SizedBox(
                      height: 15,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return Stack(
                            children: [
                              Positioned.fill(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: GameTheme.guildBackground,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: _isLevelingUp
                                          ? GameTheme.expStart.withValues(
                                              alpha: 0.9,
                                            )
                                          : GameTheme.guildMuted.withValues(
                                              alpha: 0.25,
                                            ),
                                    ),
                                    boxShadow: _isLevelingUp
                                        ? [
                                            BoxShadow(
                                              color: GameTheme.expStart
                                                  .withValues(alpha: 0.55),
                                              blurRadius: 16,
                                              spreadRadius: 1,
                                            ),
                                          ]
                                        : null,
                                  ),
                                ),
                              ),
                              TweenAnimationBuilder<double>(
                                key: ValueKey(player.exp),
                                tween: Tween<double>(
                                  begin: 0,
                                  end: expProgress,
                                ),
                                duration: const Duration(milliseconds: 900),
                                curve: Curves.easeOutCubic,
                                builder: (context, value, child) {
                                  return Align(
                                    alignment: Alignment.centerLeft,
                                    child: Container(
                                      width: constraints.maxWidth * value,
                                      height: 15,
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            GameTheme.expStart,
                                            GameTheme.expEnd,
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                        boxShadow: _isLevelingUp
                                            ? [
                                                BoxShadow(
                                                  color: GameTheme.expStart
                                                      .withValues(alpha: 0.9),
                                                  blurRadius: 18,
                                                  spreadRadius: 2,
                                                ),
                                              ]
                                            : null,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '$expInLevel / 100 EXP',
                            style: const TextStyle(
                              color: GameTheme.guildMuted,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          '$progressPercent%',
                          style: const TextStyle(
                            color: GameTheme.expStart,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: GameTheme.guildBackground,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: GameTheme.guildBorder.withValues(alpha: 0.55),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.flag_rounded,
                            color: GameTheme.guildBorder,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              '次のランク',
                              style: TextStyle(
                                color: GameTheme.guildMuted,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            nextRank == null
                                ? '最高ランク'
                                : '${nextRank.label}  (Lv.${nextRank.minimumLevel})',
                            style: TextStyle(
                              color: nextRank?.color ?? GameTheme.guildBorder,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'ギルドメニュー',
                style: TextStyle(
                  color: GameTheme.guildText,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 11),
              _GuildMenuCard(
                title: '現場クエスト',
                subtitle: '案件に挑戦して経験を積もう',
                icon: Icons.electrical_services_rounded,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const StagePage()),
                  );
                },
              ),
              const SizedBox(height: 11),
              _GuildMenuCard(
                title: '工具ショップ',
                subtitle: '新しい工具で上位現場を解放',
                icon: Icons.handyman_rounded,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ToolShopPage()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuildCrest extends StatelessWidget {
  final double size;

  const _GuildCrest({required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.shield, color: GameTheme.guildBorder, size: size),
          Icon(Icons.bolt, color: GameTheme.guildBackground, size: size * 0.48),
        ],
      ),
    );
  }
}

class _GuildMenuCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _GuildMenuCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: GameTheme.guildCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: GameTheme.guildBorder.withValues(alpha: 0.45)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: GameTheme.guildBackground,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: GameTheme.guildBorder),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: GameTheme.guildText,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: GameTheme.guildMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: GameTheme.guildBorder,
                size: 17,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
