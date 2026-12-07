import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'game_theme.dart';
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

    return Scaffold(
      backgroundColor: GameTheme.guildBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 32, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 18),
              const Icon(
                Icons.electrical_services_rounded,
                color: GameTheme.guildBorder,
                size: 68,
              ),
              const SizedBox(height: 18),
              const Text(
                '町の電気屋さん物語',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: GameTheme.guildText,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                '電気工事士から伝説の電工士へ',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: GameTheme.guildMuted,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 30),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: GameTheme.guildCard,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: GameTheme.guildBorder.withValues(alpha: 0.6),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _TitleStat(
                            label: 'レベル',
                            value: 'Lv ${player.level}',
                            icon: Icons.bolt_rounded,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _TitleStat(
                            label: '所持金',
                            value: '${player.money}円',
                            icon: Icons.account_balance_wallet_rounded,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _TitleStat(
                            label: 'ギルドランク',
                            value: player.highestGuildRank.label,
                            icon: Icons.shield_rounded,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _TitleStat(
                            label: '取得資格数',
                            value: '${player.player.licenses.length}件',
                            icon: Icons.workspace_premium_rounded,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              _TitleActionButton(
                label: 'ゲーム開始',
                icon: Icons.play_arrow_rounded,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: homePageBuilder),
                  );
                },
              ),
              const SizedBox(height: 12),
              _TitleActionButton(
                label: '資格一覧',
                icon: Icons.workspace_premium_rounded,
                onPressed: () => _pushPage(context, const QualificationPage()),
              ),
              const SizedBox(height: 12),
              _TitleActionButton(
                label: '案件一覧',
                icon: Icons.assignment_rounded,
                onPressed: () => _pushPage(context, const StagePage()),
              ),
              const SizedBox(height: 12),
              _TitleActionButton(
                label: '工具ショップ',
                icon: Icons.handyman_rounded,
                onPressed: () => _pushPage(context, const ToolShopPage()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _pushPage(BuildContext context, Widget page) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => page));
  }
}

class _TitleStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _TitleStat({
    required this.label,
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
                  label,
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

class _TitleActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  const _TitleActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        backgroundColor: GameTheme.guildCard,
        foregroundColor: GameTheme.guildText,
        side: BorderSide(color: GameTheme.guildBorder.withValues(alpha: 0.65)),
      ),
    );
  }
}
