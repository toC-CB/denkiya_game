import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'game_theme.dart';
import 'models/guild_rank.dart';
import 'providers/player_provider.dart';
import 'qualification_page.dart';
import 'services/guild_rank_service.dart';
import 'stage_page.dart';
import 'title_page.dart';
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
      home: TitlePage(homePageBuilder: (_) => const HomePage()),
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
  late int _lastObservedExp;
  late GuildRank _lastObservedHighestGuildRank;
  final List<
    ({
      int oldLevel,
      int newLevel,
      GuildRank oldHighestGuildRank,
      GuildRank newHighestGuildRank,
    })
  >
  _pendingProgressions = [];
  Timer? _expGlowTimer;
  bool _isExpGlowing = false;
  bool _isShowingProgression = false;
  bool _progressionCallbackScheduled = false;

  @override
  void initState() {
    super.initState();
    _playerProvider = context.read<PlayerProvider>();
    _lastObservedLevel = _playerProvider.level;
    _lastObservedExp = _playerProvider.exp;
    _lastObservedHighestGuildRank = _playerProvider.highestGuildRank;
    _playerProvider.addListener(_handlePlayerUpdate);
  }

  @override
  void dispose() {
    _expGlowTimer?.cancel();
    _playerProvider.removeListener(_handlePlayerUpdate);
    super.dispose();
  }

  void _handlePlayerUpdate() {
    final newLevel = _playerProvider.level;
    final newExp = _playerProvider.exp;
    final newHighestGuildRank = _playerProvider.highestGuildRank;
    final oldLevel = _lastObservedLevel;
    final oldExp = _lastObservedExp;
    final oldHighestGuildRank = _lastObservedHighestGuildRank;
    _lastObservedLevel = newLevel;
    _lastObservedExp = newExp;
    _lastObservedHighestGuildRank = newHighestGuildRank;

    if (newExp > oldExp) {
      _expGlowTimer?.cancel();
      setState(() {
        _isExpGlowing = true;
      });
      _expGlowTimer = Timer(const Duration(milliseconds: 700), () {
        if (!mounted) return;
        setState(() {
          _isExpGlowing = false;
        });
      });
    }

    if (newLevel > oldLevel ||
        newHighestGuildRank.index > oldHighestGuildRank.index) {
      _pendingProgressions.add((
        oldLevel: oldLevel,
        newLevel: newLevel,
        oldHighestGuildRank: oldHighestGuildRank,
        newHighestGuildRank: newHighestGuildRank,
      ));
      _scheduleProgressionDialogs();
    }
  }

  void _scheduleProgressionDialogs() {
    if (_isShowingProgression ||
        _progressionCallbackScheduled ||
        _pendingProgressions.isEmpty) {
      return;
    }

    _progressionCallbackScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _progressionCallbackScheduled = false;
      if (!mounted) return;
      unawaited(_showPendingProgressionDialogs());
    });
  }

  Future<void> _showPendingProgressionDialogs() async {
    if (_isShowingProgression || _pendingProgressions.isEmpty) return;

    _isShowingProgression = true;
    try {
      while (mounted && _pendingProgressions.isNotEmpty) {
        final progression = _pendingProgressions.removeAt(0);
        await _showProgressionEvents(
          progression.oldLevel,
          progression.newLevel,
          progression.oldHighestGuildRank,
          progression.newHighestGuildRank,
        );
      }
    } finally {
      _isShowingProgression = false;
      if (mounted) {
        _scheduleProgressionDialogs();
      }
    }
  }

  Future<void> _showProgressionEvents(
    int oldLevel,
    int newLevel,
    GuildRank oldHighestGuildRank,
    GuildRank newHighestGuildRank,
  ) async {
    for (final unlockedRank in GuildRankService.promotionsBetween(
      oldHighestGuildRank,
      newHighestGuildRank,
    )) {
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
              '🛡⚡ ギルド昇格 ⚡🛡',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: GameTheme.guildBorder,
                fontSize: 21,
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
            Text(
              GuildRankService.promotionMessageFor(newRank),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: GameTheme.guildText,
                height: 1.4,
                fontWeight: FontWeight.w700,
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
    final highestGuildRank = player.highestGuildRank;
    final nextRank = GuildRankService.nextRank(highestGuildRank);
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
                    color: _isExpGlowing
                        ? GameTheme.guildBorder
                        : GameTheme.guildBorder.withValues(alpha: 0.65),
                    width: _isExpGlowing ? 2.5 : 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: GameTheme.guildBorder.withValues(
                        alpha: _isExpGlowing ? 0.35 : 0.1,
                      ),
                      blurRadius: _isExpGlowing ? 24 : 10,
                      spreadRadius: _isExpGlowing ? 1 : 0,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const _GuildCrest(size: 48),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'プレイヤープロフィール',
                                style: TextStyle(
                                  color: GameTheme.guildText,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                '成長状況と所持情報',
                                style: TextStyle(
                                  color: GameTheme.guildMuted,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _PlayerTimeStat(
                            title: 'レベル',
                            value: 'Lv ${player.level}',
                            icon: Icons.bolt_rounded,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _PlayerTimeStat(
                            title: '経験値',
                            value: '${player.exp} EXP',
                            icon: Icons.auto_awesome_rounded,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _PlayerTimeStat(
                            title: '所持金',
                            value: '${player.money}円',
                            icon: Icons.account_balance_wallet_rounded,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _PlayerTimeStat(
                            title: 'ギルドランク',
                            value: highestGuildRank.label,
                            icon: Icons.shield_rounded,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _PlayerTimeStat(
                            title: '取得資格数',
                            value: '${player.player.licenses.length}件',
                            icon: Icons.workspace_premium_rounded,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _PlayerTimeStat(
                            title: '所持工具数',
                            value: '${player.tools.length}個',
                            icon: Icons.handyman_rounded,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: _PlayerTimeStat(
                            title: '年齢',
                            value: player.ageDisplay,
                            icon: Icons.cake_rounded,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _PlayerTimeStat(
                            title: '経験',
                            value: player.experienceDisplay,
                            icon: Icons.work_history_rounded,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _PlayerTimeStat(
                      title: '資格',
                      value: player.currentQualification,
                      icon: Icons.workspace_premium_rounded,
                    ),
                    const SizedBox(height: 12),
                    _PlayerTimeStat(
                      title: '信頼度',
                      value: '${player.trust}',
                      icon: Icons.star_rounded,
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
                          style: TextStyle(
                            color: _expProgressColor(expProgress),
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    SizedBox(
                      key: const Key('exp-progress-track'),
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
                                      color: _isExpGlowing
                                          ? _expProgressColor(expProgress)
                                          : GameTheme.guildMuted.withValues(
                                              alpha: 0.25,
                                            ),
                                    ),
                                    boxShadow: _isExpGlowing
                                        ? [
                                            BoxShadow(
                                              color: _expProgressColor(
                                                expProgress,
                                              ).withValues(alpha: 0.55),
                                              blurRadius: 16,
                                              spreadRadius: 1,
                                            ),
                                          ]
                                        : null,
                                  ),
                                ),
                              ),
                              TweenAnimationBuilder<double>(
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
                                      key: const Key('exp-progress-fill'),
                                      width: constraints.maxWidth * value,
                                      height: 15,
                                      decoration: BoxDecoration(
                                        gradient: GameTheme.expGradientFor(
                                          expProgress,
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                        boxShadow: _isExpGlowing
                                            ? [
                                                BoxShadow(
                                                  color: _expProgressColor(
                                                    expProgress,
                                                  ).withValues(alpha: 0.9),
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
                          style: TextStyle(
                            color: _expProgressColor(expProgress),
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
                                : '${nextRank.label}  '
                                      '(Lv.${nextRank.minimumLevel} / '
                                      '信頼度${nextRank.minimumTrust})',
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
              const SizedBox(height: 11),
              _GuildMenuCard(
                title: '資格取得',
                subtitle: '勉強して受験に申し込もう',
                icon: Icons.workspace_premium_rounded,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const QualificationPage(),
                    ),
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

class _PlayerTimeStat extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _PlayerTimeStat({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: GameTheme.guildBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: GameTheme.guildBorder, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: GameTheme.guildMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: GameTheme.guildText,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Color _expProgressColor(double progress) {
  if (progress >= 0.95) {
    return const Color(0xFFF97316);
  }
  if (progress >= 0.8) {
    return GameTheme.guildBorder;
  }
  return GameTheme.expStart;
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
