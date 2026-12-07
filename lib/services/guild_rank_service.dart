import '../models/guild_rank.dart';

class GuildRankService {
  static GuildRank highestEligibleRank({
    required int level,
    required int trust,
  }) {
    for (final rank in GuildRank.values.reversed) {
      if (level >= rank.minimumLevel && trust >= rank.minimumTrust) {
        return rank;
      }
    }

    return GuildRank.apprentice;
  }

  static GuildRank highestGuildRankAfterUpdate({
    required GuildRank highestGuildRank,
    required int level,
    required int trust,
  }) {
    final eligible = highestEligibleRank(level: level, trust: trust);
    return eligible.index > highestGuildRank.index
        ? eligible
        : highestGuildRank;
  }

  static GuildRank? nextRank(GuildRank currentRank) {
    final nextIndex = currentRank.index + 1;
    if (nextIndex >= GuildRank.values.length) return null;
    return GuildRank.values[nextIndex];
  }

  static List<GuildRank> promotionsBetween(
    GuildRank oldRank,
    GuildRank newRank,
  ) {
    if (newRank.index <= oldRank.index) return const [];

    return GuildRank.values
        .where(
          (rank) => rank.index > oldRank.index && rank.index <= newRank.index,
        )
        .toList(growable: false);
  }

  static String promotionMessageFor(GuildRank rank) {
    return switch (rank) {
      GuildRank.apprentice => '電工ギルドへようこそ！',
      GuildRank.electrician => '基礎訓練を修了した',
      GuildRank.skilledElectrician => '単独作業を任されるようになった',
      GuildRank.chiefElectrician => '後輩の指導を任される立場になった',
      GuildRank.siteManager => '現場全体を統括する資格を得た',
      GuildRank.legendaryElectrician => '電工ギルド史に名を残す存在となった',
    };
  }
}
