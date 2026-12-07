import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'game_theme.dart';
import 'models/job_evaluation_model.dart';
import 'providers/player_provider.dart';
import 'qualification_page.dart';
import 'stage_page.dart';
import 'tool_shop_page.dart';

class TitlePage extends StatelessWidget {
  final WidgetBuilder homePageBuilder;

  const TitlePage({super.key, required this.homePageBuilder});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final recentEvaluations = player.player.evaluationHistory.reversed
        .take(3)
        .toList(growable: false);
    final shortcuts = [
      _ShortcutActionData(
        label: '資格一覧',
        icon: Icons.menu_book_rounded,
        accentColor: const Color(0xFF3BCBFF),
        onTap: () => _pushPage(context, const QualificationPage()),
      ),
      _ShortcutActionData(
        label: '工具ショップ',
        icon: Icons.handyman_rounded,
        accentColor: const Color(0xFFFFCF5A),
        onTap: () => _pushPage(context, const ToolShopPage()),
      ),
      _ShortcutActionData(
        label: '施工管理',
        icon: Icons.assignment_rounded,
        accentColor: const Color(0xFF50E2C2),
        onTap: () => _pushPage(context, const StagePage()),
      ),
      _ShortcutActionData(
        label: '通信案件',
        icon: Icons.cell_tower_rounded,
        accentColor: const Color(0xFFD787FF),
        onTap: () => _pushPage(context, const StagePage()),
      ),
    ];

    return Scaffold(
      extendBody: true,
      backgroundColor: GameTheme.guildBackground,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/home_background.png',
              key: const ValueKey('home-background'),
              fit: BoxFit.cover,
            ),
          ),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xA60D1A2C),
                    Color(0xA6101B2B),
                    Color(0xD90B1523),
                  ],
                  stops: [0, 0.48, 1],
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final characterHeight = math.min(
                  900.0,
                  constraints.maxHeight * 0.36,
                );
                final stageButtonSize = math.min(
                  180.0,
                  (constraints.maxWidth - 24) * 0.34,
                );
                final characterOffset = math.min(80.0, stageButtonSize);

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 72),
                  child: Column(
                    children: [
                      _TopStatusBar(player: player),
                      const SizedBox(height: 12),
                      const _TitleBrand(),
                      const SizedBox(height: 4),
                      SizedBox(
                        key: const ValueKey('home-character-stage-stack'),
                        height: characterHeight + stageButtonSize,
                        width: double.infinity,
                        child: Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            Positioned(
                              top: characterOffset,
                              left: 0,
                              right: 0,
                              height: characterHeight,
                              child: _HomeCharacter(height: characterHeight),
                            ),
                            Positioned(
                              bottom: 0,
                              left: 0,
                              right: 0,
                              child: Center(
                                child: _StageButton(
                                  size: stageButtonSize,
                                  onTap: () =>
                                      _pushPage(context, const StagePage()),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 24),
                      _ShortcutGrid(actions: shortcuts),
                      const SizedBox(height: 12),
                      _RecentActivity(evaluations: recentEvaluations),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            color: GameTheme.guildBackground.withValues(alpha: 0.9),
            border: Border(
              top: BorderSide(
                color: GameTheme.guildBorder.withValues(alpha: 0.4),
              ),
            ),
          ),
          child: Row(
            children: [
              _BottomNavigationItem(
                label: 'ホーム',
                icon: Icons.home_rounded,
                onTap: () =>
                    Navigator.of(context).popUntil((route) => route.isFirst),
              ),
              _BottomNavigationItem(
                label: '案件',
                icon: Icons.assignment_rounded,
                onTap: () => _pushPage(context, const StagePage()),
              ),
              _BottomNavigationItem(
                label: '資格',
                icon: Icons.menu_book_rounded,
                onTap: () => _pushPage(context, const QualificationPage()),
              ),
              _BottomNavigationItem(
                label: '工具',
                icon: Icons.handyman_rounded,
                onTap: () => _pushPage(context, const ToolShopPage()),
              ),
              _BottomNavigationItem(
                label: 'プロフィール',
                icon: Icons.person_rounded,
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: homePageBuilder)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _pushPage(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }
}

class _TitleBrand extends StatelessWidget {
  const _TitleBrand();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xD9101D30),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: GameTheme.guildBorder.withValues(alpha: 0.62),
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black45,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              ExcludeSemantics(
                child: Text(
                  '町の電気屋さん物語',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    foreground: Paint()
                      ..style = PaintingStyle.stroke
                      ..strokeWidth = 2.2
                      ..color = const Color(0xFF30200A),
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    shadows: const [
                      Shadow(color: Color(0xCFFFF0A0), blurRadius: 10),
                      Shadow(
                        color: Colors.black87,
                        offset: Offset(0, 3),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
              ShaderMask(
                key: const ValueKey('title-brand-gradient'),
                blendMode: BlendMode.srcIn,
                shaderCallback: (bounds) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFFFF4B8),
                    Color(0xFFFFD65E),
                    Color(0xFFD88A18),
                  ],
                  stops: [0, 0.52, 1],
                ).createShader(bounds),
                child: const Text(
                  '町の電気屋さん物語',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          const Text(
            '電気工事士から伝説の電工へ',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFFE0EAF5),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _TopStatusBar extends StatelessWidget {
  final PlayerProvider player;

  const _TopStatusBar({required this.player});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 5),
      decoration: BoxDecoration(
        color: const Color(0xE20C1A2C),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: GameTheme.guildBorder.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _StatusCell(label: 'Lv', value: 'Lv ${player.level}'),
          ),
          _statusDivider(),
          Expanded(
            child: _StatusCell(label: '所持金', value: '${player.money}円'),
          ),
          _statusDivider(),
          Expanded(
            child: _StatusCell(
              label: '体力',
              value: '${player.stamina}/${player.maxStamina}',
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusDivider() {
    return Container(
      width: 1,
      height: 22,
      color: GameTheme.guildText.withValues(alpha: 0.22),
    );
  }
}

class _StatusCell extends StatelessWidget {
  final String label;
  final String value;

  const _StatusCell({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: GameTheme.guildMuted,
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: GameTheme.guildText,
              fontSize: 11,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShortcutActionData {
  final String label;
  final IconData icon;
  final Color accentColor;
  final VoidCallback onTap;

  const _ShortcutActionData({
    required this.label,
    required this.icon,
    required this.accentColor,
    required this.onTap,
  });
}

class _ShortcutGrid extends StatelessWidget {
  final List<_ShortcutActionData> actions;

  const _ShortcutGrid({required this.actions});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var index = 0; index < actions.length; index += 2) ...[
          if (index > 0) const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _ShortcutAction(action: actions[index])),
              const SizedBox(width: 8),
              Expanded(child: _ShortcutAction(action: actions[index + 1])),
            ],
          ),
        ],
      ],
    );
  }
}

class _ShortcutAction extends StatelessWidget {
  final _ShortcutActionData action;

  const _ShortcutAction({required this.action});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: action.onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        height: 72,
        padding: const EdgeInsets.symmetric(horizontal: 11),
        decoration: BoxDecoration(
          color: const Color(0xE2101B2B),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: action.accentColor, width: 1.4),
          boxShadow: [
            BoxShadow(
              color: action.accentColor.withValues(alpha: 0.18),
              blurRadius: 12,
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(action.icon, color: action.accentColor, size: 27),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                action.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: GameTheme.guildText,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  shadows: [Shadow(color: Colors.black87, blurRadius: 4)],
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: action.accentColor,
              size: 19,
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeCharacter extends StatelessWidget {
  final double height;

  const _HomeCharacter({required this.height});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const ValueKey('home-character-frame'),
      height: height,
      width: double.infinity,
      child: FittedBox(
        fit: BoxFit.cover,
        child: Image.asset(
          'assets/images/home_character.png',
          key: const ValueKey('home-character-image'),
          semanticLabel: '若手電気工事士',
        ),
      ),
    );
  }
}

class _StageButton extends StatelessWidget {
  final double size;
  final VoidCallback onTap;

  const _StageButton({required this.size, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '現場へ',
      child: SizedBox(
        key: const ValueKey('title-main-stage-button'),
        width: size,
        height: size,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Image.asset(
              'assets/images/stage_button.png',
              key: const ValueKey('stage-button-image'),
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}

class _RecentActivity extends StatelessWidget {
  final List<JobEvaluation> evaluations;

  const _RecentActivity({required this.evaluations});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xE20C192A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: GameTheme.guildBorder.withValues(alpha: 0.54),
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black45,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.history_rounded,
                color: GameTheme.guildBorder,
                size: 19,
              ),
              const SizedBox(width: 7),
              const Text(
                '最近の出来事',
                style: TextStyle(
                  color: GameTheme.guildText,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              Text(
                '${math.min(evaluations.length, 3)}件',
                style: const TextStyle(
                  color: GameTheme.guildMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const Divider(color: Color(0x446F879F), height: 15),
          if (evaluations.isEmpty)
            const Text(
              'まだ出来事はありません',
              style: TextStyle(color: GameTheme.guildMuted, fontSize: 11),
            )
          else
            for (final evaluation in evaluations.take(3))
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    const Icon(
                      Icons.emoji_events_rounded,
                      color: GameTheme.guildBorder,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '案件をクリアしました（評価：${evaluation.rank.name}）',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFE0EAF5),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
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

class _BottomNavigationItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _BottomNavigationItem({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 1),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: GameTheme.guildBorder, size: 19),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: const TextStyle(
                    color: GameTheme.guildText,
                    fontSize: 10,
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
