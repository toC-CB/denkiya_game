import 'package:denkiya_game/models/guild_rank.dart';
import 'package:denkiya_game/services/guild_rank_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GuildRankService.highestEligibleRank', () {
    test('apprentice rank does not require trust', () {
      expect(
        GuildRankService.highestEligibleRank(level: 1, trust: 0),
        GuildRank.apprentice,
      );
    });

    test('requires both level and trust at each promotion threshold', () {
      expect(
        GuildRankService.highestEligibleRank(level: 4, trust: 100),
        GuildRank.apprentice,
      );
      expect(
        GuildRankService.highestEligibleRank(level: 5, trust: 54),
        GuildRank.apprentice,
      );
      expect(
        GuildRankService.highestEligibleRank(level: 5, trust: 55),
        GuildRank.electrician,
      );
      expect(
        GuildRankService.highestEligibleRank(level: 10, trust: 64),
        GuildRank.electrician,
      );
      expect(
        GuildRankService.highestEligibleRank(level: 10, trust: 65),
        GuildRank.skilledElectrician,
      );
      expect(
        GuildRankService.highestEligibleRank(level: 20, trust: 74),
        GuildRank.skilledElectrician,
      );
      expect(
        GuildRankService.highestEligibleRank(level: 20, trust: 75),
        GuildRank.chiefElectrician,
      );
      expect(
        GuildRankService.highestEligibleRank(level: 30, trust: 84),
        GuildRank.chiefElectrician,
      );
      expect(
        GuildRankService.highestEligibleRank(level: 30, trust: 85),
        GuildRank.siteManager,
      );
      expect(
        GuildRankService.highestEligibleRank(level: 40, trust: 94),
        GuildRank.siteManager,
      );
      expect(
        GuildRankService.highestEligibleRank(level: 40, trust: 95),
        GuildRank.legendaryElectrician,
      );
    });
  });

  test('keeps highest rank when current trust or level is lower', () {
    expect(
      GuildRankService.highestGuildRankAfterUpdate(
        highestGuildRank: GuildRank.electrician,
        level: 4,
        trust: 0,
      ),
      GuildRank.electrician,
    );
  });

  test('returns the next rank and promotions crossed', () {
    expect(
      GuildRankService.nextRank(GuildRank.apprentice),
      GuildRank.electrician,
    );
    expect(GuildRankService.nextRank(GuildRank.legendaryElectrician), isNull);
    expect(
      GuildRankService.promotionsBetween(
        GuildRank.apprentice,
        GuildRank.chiefElectrician,
      ),
      [
        GuildRank.electrician,
        GuildRank.skilledElectrician,
        GuildRank.chiefElectrician,
      ],
    );
    expect(
      GuildRankService.promotionsBetween(
        GuildRank.chiefElectrician,
        GuildRank.electrician,
      ),
      isEmpty,
    );
  });

  test('returns the promotion message for each rank', () {
    expect(
      GuildRankService.promotionMessageFor(GuildRank.electrician),
      '基礎訓練を修了した',
    );
    expect(
      GuildRankService.promotionMessageFor(GuildRank.skilledElectrician),
      '単独作業を任されるようになった',
    );
    expect(
      GuildRankService.promotionMessageFor(GuildRank.chiefElectrician),
      '後輩の指導を任される立場になった',
    );
    expect(
      GuildRankService.promotionMessageFor(GuildRank.siteManager),
      '現場全体を統括する資格を得た',
    );
    expect(
      GuildRankService.promotionMessageFor(GuildRank.legendaryElectrician),
      '電工ギルド史に名を残す存在となった',
    );
  });
}
