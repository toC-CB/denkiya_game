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

    return Scaffold(
      extendBody: true,
      backgroundColor: GameTheme.guildBackground,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/title_background.jpg',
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
                    Color(0xB8142032),
                    Color(0x99121D2D),
                    Color(0xD9101927),
                  ],
                  stops: [0, 0.52, 1],
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 82),
              child: Column(
                children: [
                  const _TitleBrand(),
                  const SizedBox(height: 8),
                  _TopStatusBar(player: player),
                  const SizedBox(height: 4),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final circleSize = math.min(
                          236.0,
                          math.min(
                            constraints.maxWidth * 0.56,
                            constraints.maxHeight * 0.86,
                          ),
                        );
                        final railWidth =
                            (constraints.maxWidth - circleSize) / 2;

                        return Stack(
                          children: [
                            Positioned(
                              left: 0,
                              top: 0,
                              bottom: 0,
                              width: railWidth,
                              child: _ShortcutRail(
                                actions: [
                                  _ShortcutActionData(
                                    label: '資格一覧',
                                    icon: Icons.menu_book_rounded,
                                    onTap: () => _pushPage(
                                      context,
                                      const QualificationPage(),
                                    ),
                                  ),
                                  _ShortcutActionData(
                                    label: '施工管理',
                                    icon: Icons.assignment_rounded,
                                    onTap: () =>
                                        _pushPage(context, const StagePage()),
                                  ),
                                ],
                              ),
                            ),
                            Positioned(
                              right: 0,
                              top: 0,
                              bottom: 0,
                              width: railWidth,
                              child: _ShortcutRail(
                                actions: [
                                  _ShortcutActionData(
                                    label: '工具ショップ',
                                    icon: Icons.handyman_rounded,
                                    onTap: () => _pushPage(
                                      context,
                                      const ToolShopPage(),
                                    ),
                                  ),
                                  _ShortcutActionData(
                                    label: '通信の仕事',
                                    icon: Icons.cell_tower_rounded,
                                    onTap: () =>
                                        _pushPage(context, const StagePage()),
                                  ),
                                ],
                              ),
                            ),
                            Center(
                              child: SizedBox(
                                width: circleSize,
                                height: circleSize,
                                child: _MainStageButton(
                                  onTap: () =>
                                      _pushPage(context, const StagePage()),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  _RecentActivity(evaluations: recentEvaluations),
                ],
              ),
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
    return Row(
      children: [
        const Icon(
          Icons.electrical_services_rounded,
          color: GameTheme.guildBorder,
          size: 25,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '町の電気屋さん物語',
                style: TextStyle(
                  color: GameTheme.guildText,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Text(
                '電気工事士から伝説の電工士へ',
                style: TextStyle(
                  color: GameTheme.guildMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TopStatusBar extends StatelessWidget {
  final PlayerProvider player;

  const _TopStatusBar({required this.player});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 5),
      decoration: BoxDecoration(
        color: GameTheme.guildBackground.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: GameTheme.guildText.withValues(alpha: 0.16)),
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
              label: 'ギルドランク',
              value: player.highestGuildRank.label,
            ),
          ),
          _statusDivider(),
          Expanded(
            child: _StatusCell(
              label: '取得資格数',
              value: '${player.player.licenses.length}件',
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusDivider() {
    return Container(
      width: 1,
      height: 28,
      color: GameTheme.guildText.withValues(alpha: 0.2),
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
      padding: const EdgeInsets.symmetric(horizontal: 3),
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
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: const TextStyle(
                color: GameTheme.guildText,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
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
  final VoidCallback onTap;

  const _ShortcutActionData({
    required this.label,
    required this.icon,
    required this.onTap,
  });
}

class _ShortcutRail extends StatelessWidget {
  final List<_ShortcutActionData> actions;

  const _ShortcutRail({required this.actions});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (final action in actions)
          _ShortcutAction(
            label: action.label,
            icon: action.icon,
            onTap: action.onTap,
          ),
      ],
    );
  }
}

class _ShortcutAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _ShortcutAction({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: GameTheme.guildBackground.withValues(alpha: 0.78),
                shape: BoxShape.circle,
                border: Border.all(
                  color: GameTheme.guildBorder.withValues(alpha: 0.85),
                ),
                boxShadow: [
                  BoxShadow(
                    color: GameTheme.guildBorder.withValues(alpha: 0.2),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Icon(icon, color: GameTheme.guildText, size: 21),
            ),
            const SizedBox(height: 5),
            SizedBox(
              width: double.infinity,
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: GameTheme.guildText,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  shadows: [Shadow(color: Colors.black87, blurRadius: 4)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MainStageButton extends StatelessWidget {
  final VoidCallback onTap;

  const _MainStageButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFD66B), Color(0xFFEDA52D)],
            ),
            border: Border.all(color: const Color(0xFFFFF1C5), width: 4),
            boxShadow: [
              BoxShadow(
                color: GameTheme.guildBorder.withValues(alpha: 0.55),
                blurRadius: 28,
                spreadRadius: 4,
              ),
              const BoxShadow(
                color: Colors.black54,
                blurRadius: 14,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.electrical_services_rounded,
                color: GameTheme.guildBackground,
                size: 42,
              ),
              const SizedBox(height: 5),
              const FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '⚡ 現場へ ⚡',
                  maxLines: 1,
                  style: TextStyle(
                    color: GameTheme.guildBackground,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                '案件に挑戦',
                style: TextStyle(
                  color: GameTheme.guildBackground,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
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
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: GameTheme.guildBackground.withValues(alpha: 0.76),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: GameTheme.guildText.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.history_rounded,
            color: GameTheme.guildBorder,
            size: 17,
          ),
          const SizedBox(width: 6),
          const Text(
            '最近の出来事',
            style: TextStyle(
              color: GameTheme.guildText,
              fontSize: 10,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 1,
            height: 24,
            color: GameTheme.guildText.withValues(alpha: 0.25),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: evaluations.isEmpty
                ? const Text(
                    'まだ出来事はありません',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: GameTheme.guildMuted, fontSize: 10),
                  )
                : Row(
                    children: [
                      for (
                        var index = 0;
                        index < evaluations.length;
                        index++
                      ) ...[
                        if (index > 0)
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 3),
                            child: Text(
                              '·',
                              style: TextStyle(color: GameTheme.guildMuted),
                            ),
                          ),
                        Expanded(
                          child: Text(
                            '案件完了 ${evaluations[index].rank.name}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: GameTheme.guildMuted,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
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
