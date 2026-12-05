import 'package:denkiya_game/models/guild_rank.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('rankForLevel', () {
    test('returns the correct rank at each boundary', () {
      expect(rankForLevel(1), GuildRank.apprentice);
      expect(rankForLevel(4), GuildRank.apprentice);
      expect(rankForLevel(5), GuildRank.electrician);
      expect(rankForLevel(9), GuildRank.electrician);
      expect(rankForLevel(10), GuildRank.skilledElectrician);
      expect(rankForLevel(19), GuildRank.skilledElectrician);
      expect(rankForLevel(20), GuildRank.chiefElectrician);
      expect(rankForLevel(29), GuildRank.chiefElectrician);
      expect(rankForLevel(30), GuildRank.siteManager);
      expect(rankForLevel(39), GuildRank.siteManager);
      expect(rankForLevel(40), GuildRank.legendaryElectrician);
      expect(rankForLevel(50), GuildRank.legendaryElectrician);
    });

    test('returns no next rank at the highest rank', () {
      expect(nextRankForLevel(40), isNull);
      expect(nextRankForLevel(39), GuildRank.legendaryElectrician);
    });
  });

  test('finds every promotion crossed when multiple levels are gained', () {
    expect(ranksUnlockedBetween(4, 20), [
      GuildRank.electrician,
      GuildRank.skilledElectrician,
      GuildRank.chiefElectrician,
    ]);
    expect(ranksUnlockedBetween(20, 20), isEmpty);
  });

  test('returns the promotion message for each rank', () {
    expect(promotionMessageFor(GuildRank.electrician), '基礎訓練を修了した');
    expect(
      promotionMessageFor(GuildRank.skilledElectrician),
      '単独作業を任されるようになった',
    );
    expect(promotionMessageFor(GuildRank.chiefElectrician), '後輩の指導を任される立場になった');
    expect(promotionMessageFor(GuildRank.siteManager), '現場全体を統括する資格を得た');
    expect(
      promotionMessageFor(GuildRank.legendaryElectrician),
      '電工ギルド史に名を残す存在となった',
    );
  });
}
