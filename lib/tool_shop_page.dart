import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/tool_repository.dart';
import 'game_theme.dart';
import 'providers/player_provider.dart';

class ToolShopPage extends StatelessWidget {
  const ToolShopPage({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('工具ショップ')),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: ToolRepository.tools.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: GameTheme.gold.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet_rounded,
                        color: Color(0xFFCE8D00),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'お財布',
                            style: TextStyle(
                              color: GameTheme.muted,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${player.money}円',
                            style: const TextStyle(
                              color: GameTheme.ink,
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Text('🛠️', style: TextStyle(fontSize: 30)),
                  ],
                ),
              ),
            );
          }

          final tool = ToolRepository.tools[index - 1];
          final owned = player.tools.contains(tool.name);

          return Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: GameTheme.lavender,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.handyman_rounded,
                      color: GameTheme.violet,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tool.name,
                          style: const TextStyle(
                            color: GameTheme.ink,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tool.description,
                          style: const TextStyle(
                            color: GameTheme.muted,
                            fontSize: 12,
                          ),
                        ),
                        if (owned) ...[
                          const SizedBox(height: 8),
                          Text(
                            '熟練度 ${player.toolProficiencyFor(tool.name)}/${player.maxToolProficiency}',
                            style: const TextStyle(
                              color: GameTheme.muted,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          LinearProgressIndicator(
                            value:
                                player.toolProficiencyFor(tool.name) /
                                player.maxToolProficiency,
                            minHeight: 5,
                            borderRadius: BorderRadius.circular(8),
                            color: GameTheme.violet,
                            backgroundColor: GameTheme.lavender,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (owned)
                    const Chip(
                      avatar: Icon(
                        Icons.check_circle_rounded,
                        color: Color(0xFF32A878),
                        size: 18,
                      ),
                      label: Text('所持中'),
                      side: BorderSide.none,
                      backgroundColor: Color(0xFFE7F8F0),
                      labelStyle: TextStyle(
                        color: Color(0xFF287C59),
                        fontWeight: FontWeight.w800,
                      ),
                    )
                  else
                    ElevatedButton(
                      onPressed: () async {
                        final success = await context
                            .read<PlayerProvider>()
                            .buyTool(toolName: tool.name, price: tool.price);

                        if (!context.mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              success ? '${tool.name}を購入しました！' : '所持金が足りません',
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(82, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        backgroundColor: GameTheme.pink,
                      ),
                      child: Text('${tool.price}円'),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
