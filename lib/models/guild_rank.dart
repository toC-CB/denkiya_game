import 'dart:ui';

enum GuildRank {
  apprentice(label: '見習い電工士', minimumLevel: 1, color: Color(0xFF94A3B8)),
  electrician(label: '電工士', minimumLevel: 5, color: Color(0xFF22C55E)),
  skilledElectrician(
    label: '一人前電工士',
    minimumLevel: 10,
    color: Color(0xFF3B82F6),
  ),
  chiefElectrician(label: '主任電工士', minimumLevel: 20, color: Color(0xFFA855F7)),
  siteManager(label: '現場責任者', minimumLevel: 30, color: Color(0xFFF97316)),
  legendaryElectrician(
    label: '伝説の電工士',
    minimumLevel: 40,
    color: Color(0xFFFBBF24),
  );

  const GuildRank({
    required this.label,
    required this.minimumLevel,
    required this.color,
  });

  final String label;
  final int minimumLevel;
  final Color color;
}

GuildRank rankForLevel(int level) {
  for (final rank in GuildRank.values.reversed) {
    if (level >= rank.minimumLevel) {
      return rank;
    }
  }
  return GuildRank.apprentice;
}

GuildRank? nextRankForLevel(int level) {
  final currentRank = rankForLevel(level);
  final nextIndex = currentRank.index + 1;
  if (nextIndex >= GuildRank.values.length) {
    return null;
  }
  return GuildRank.values[nextIndex];
}

List<GuildRank> ranksUnlockedBetween(int oldLevel, int newLevel) {
  if (newLevel <= oldLevel) {
    return const [];
  }

  return GuildRank.values
      .where(
        (rank) => rank.minimumLevel > oldLevel && rank.minimumLevel <= newLevel,
      )
      .toList(growable: false);
}

String promotionMessageFor(GuildRank rank) {
  return switch (rank) {
    GuildRank.apprentice => '電工ギルドへようこそ！',
    GuildRank.electrician => '基礎訓練を修了した',
    GuildRank.skilledElectrician => '単独作業を任されるようになった',
    GuildRank.chiefElectrician => '後輩の指導を任される立場になった',
    GuildRank.siteManager => '現場全体を統括する資格を得た',
    GuildRank.legendaryElectrician => '電工ギルド史に名を残す存在となった',
  };
}
