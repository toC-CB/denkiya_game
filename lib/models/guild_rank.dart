import 'dart:ui';

enum GuildRank {
  apprentice(
    label: '見習い電工士',
    minimumLevel: 1,
    minimumTrust: 0,
    color: Color(0xFF94A3B8),
  ),
  electrician(
    label: '電工士',
    minimumLevel: 5,
    minimumTrust: 55,
    color: Color(0xFF22C55E),
  ),
  skilledElectrician(
    label: '一人前電工士',
    minimumLevel: 10,
    minimumTrust: 65,
    color: Color(0xFF3B82F6),
  ),
  chiefElectrician(
    label: '主任電工士',
    minimumLevel: 20,
    minimumTrust: 75,
    color: Color(0xFFA855F7),
  ),
  siteManager(
    label: '現場責任者',
    minimumLevel: 30,
    minimumTrust: 85,
    color: Color(0xFFF97316),
  ),
  legendaryElectrician(
    label: '伝説の電工士',
    minimumLevel: 40,
    minimumTrust: 95,
    color: Color(0xFFFBBF24),
  );

  const GuildRank({
    required this.label,
    required this.minimumLevel,
    required this.minimumTrust,
    required this.color,
  });

  final String label;
  final int minimumLevel;
  final int minimumTrust;
  final Color color;
}
