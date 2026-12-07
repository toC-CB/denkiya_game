import '../models/job_category.dart';
import '../models/guild_rank.dart';
import '../models/stage_model.dart';

class StageRepository {
  static const stages = [
    StageModel(
      id: 'lighting',
      name: '照明交換',
      category: JobCategory.residentialElectrical,
      reward: 1000,
      exp: 50,
      requiredLevel: 1,
      requiredGuildRank: GuildRank.apprentice,
    ),

    StageModel(
      id: 'outlet',
      name: 'コンセント交換',
      category: JobCategory.residentialElectrical,
      reward: 1500,
      exp: 75,
      requiredLevel: 2,
      requiredGuildRank: GuildRank.apprentice,
    ),

    StageModel(
      id: 'leakage',
      name: '漏電調査',
      category: JobCategory.residentialElectrical,
      reward: 5000,
      exp: 200,
      requiredLevel: 5,
      requiredGuildRank: GuildRank.electrician,
      requiredTool: '絶縁抵抗計',
    ),

    StageModel(
      id: 'aircon_circuit',
      name: 'エアコン専用回路施工',
      category: JobCategory.residentialElectrical,
      reward: 10000,
      exp: 400,
      requiredLevel: 8,
      requiredGuildRank: GuildRank.electrician,
      requiredTool: 'クランプメーター',
    ),

    StageModel(
      id: 'aircon_install',
      name: 'エアコン設置',
      category: JobCategory.residentialElectrical,
      reward: 25000,
      exp: 800,
      requiredLevel: 12,
      requiredGuildRank: GuildRank.skilledElectrician,
      requiredTool: '真空ポンプ',
    ),

    StageModel(
      id: 'panel',
      name: '分電盤交換',
      category: JobCategory.residentialElectrical,
      reward: 50000,
      exp: 1200,
      requiredLevel: 15,
      requiredGuildRank: GuildRank.skilledElectrician,
      requiredTool: 'トルクレンチ',
    ),

    StageModel(
      id: 'ground',
      name: '接地工事',
      category: JobCategory.residentialElectrical,
      reward: 80000,
      exp: 1800,
      requiredLevel: 20,
      requiredGuildRank: GuildRank.chiefElectrician,
      requiredTool: '接地抵抗計',
    ),

    StageModel(
      id: 'motor',
      name: '三相モータ取付',
      category: JobCategory.industrialElectrical,
      reward: 120000,
      exp: 2500,
      requiredLevel: 25,
      requiredGuildRank: GuildRank.chiefElectrician,
      requiredTool: '検相器',
    ),

    StageModel(
      id: 'thermal',
      name: '工場異常発熱調査',
      category: JobCategory.industrialElectrical,
      reward: 200000,
      exp: 4000,
      requiredLevel: 30,
      requiredGuildRank: GuildRank.siteManager,
      requiredTool: '熱画像カメラ',
    ),

    StageModel(
      id: 'high_voltage',
      name: '高圧受電設備点検',
      category: JobCategory.highVoltageFacility,
      reward: 500000,
      exp: 8000,
      requiredLevel: 40,
      requiredGuildRank: GuildRank.legendaryElectrician,
      requiredTool: '高圧検電器',
    ),

    StageModel(
      id: 'rank_apprentice_wiring_check',
      name: '配線器具の取付確認',
      category: JobCategory.residentialElectrical,
      reward: 2000,
      exp: 70,
      requiredLevel: 1,
      requiredGuildRank: GuildRank.apprentice,
      requiredTool: 'ドライバー',
    ),

    StageModel(
      id: 'rank_apprentice_fixture_inspection',
      name: '照明器具の安全点検',
      category: JobCategory.residentialElectrical,
      reward: 3000,
      exp: 90,
      requiredLevel: 1,
      requiredGuildRank: GuildRank.apprentice,
      requiredTool: 'ペンチ',
    ),

    StageModel(
      id: 'rank_apprentice_cable_route',
      name: '屋内配線ルート確認',
      category: JobCategory.residentialElectrical,
      reward: 4000,
      exp: 110,
      requiredLevel: 1,
      requiredGuildRank: GuildRank.apprentice,
      requiredTool: 'ドライバー',
    ),

    StageModel(
      id: 'rank_electrician_circuit_test',
      name: '分岐回路の導通試験',
      category: JobCategory.residentialElectrical,
      reward: 8000,
      exp: 300,
      requiredLevel: 5,
      requiredGuildRank: GuildRank.electrician,
      requiredTool: '絶縁抵抗計',
    ),

    StageModel(
      id: 'rank_electrician_load_measurement',
      name: '住宅回路の負荷測定',
      category: JobCategory.residentialElectrical,
      reward: 12000,
      exp: 400,
      requiredLevel: 5,
      requiredGuildRank: GuildRank.electrician,
      requiredTool: 'クランプメーター',
    ),

    StageModel(
      id: 'rank_electrician_switchboard_check',
      name: '住宅分電盤の動作確認',
      category: JobCategory.residentialElectrical,
      reward: 15000,
      exp: 500,
      requiredLevel: 5,
      requiredGuildRank: GuildRank.electrician,
      requiredTool: '絶縁抵抗計',
    ),

    StageModel(
      id: 'rank_skilled_emergency_lighting',
      name: '非常照明回路の更新',
      category: JobCategory.residentialElectrical,
      reward: 30000,
      exp: 900,
      requiredLevel: 10,
      requiredGuildRank: GuildRank.skilledElectrician,
      requiredTool: 'トルクレンチ',
    ),

    StageModel(
      id: 'rank_skilled_air_conditioning_upgrade',
      name: '空調電源回路の増設',
      category: JobCategory.residentialElectrical,
      reward: 38000,
      exp: 1100,
      requiredLevel: 10,
      requiredGuildRank: GuildRank.skilledElectrician,
      requiredTool: 'クランプメーター',
    ),

    StageModel(
      id: 'rank_skilled_pump_power',
      name: '給水ポンプ電源の改修',
      category: JobCategory.residentialElectrical,
      reward: 45000,
      exp: 1300,
      requiredLevel: 10,
      requiredGuildRank: GuildRank.skilledElectrician,
      requiredTool: '絶縁抵抗計',
    ),

    StageModel(
      id: 'rank_chief_grounding_audit',
      name: '建物接地設備の総合点検',
      category: JobCategory.residentialElectrical,
      reward: 90000,
      exp: 2000,
      requiredLevel: 20,
      requiredGuildRank: GuildRank.chiefElectrician,
      requiredTool: '接地抵抗計',
    ),

    StageModel(
      id: 'rank_chief_power_relay_test',
      name: '保護継電器の動作試験',
      category: JobCategory.residentialElectrical,
      reward: 115000,
      exp: 2500,
      requiredLevel: 20,
      requiredGuildRank: GuildRank.chiefElectrician,
      requiredTool: '検相器',
    ),

    StageModel(
      id: 'rank_chief_distribution_renewal',
      name: '大型分電設備の更新工事',
      category: JobCategory.residentialElectrical,
      reward: 140000,
      exp: 3000,
      requiredLevel: 20,
      requiredGuildRank: GuildRank.chiefElectrician,
      requiredTool: 'トルクレンチ',
    ),

    StageModel(
      id: 'rank_manager_factory_diagnostics',
      name: '工場受配電設備の総合診断',
      category: JobCategory.industrialElectrical,
      reward: 250000,
      exp: 5000,
      requiredLevel: 30,
      requiredGuildRank: GuildRank.siteManager,
      requiredTool: '熱画像カメラ',
    ),

    StageModel(
      id: 'rank_manager_production_line_power',
      name: '生産ライン電源の再構築',
      category: JobCategory.industrialElectrical,
      reward: 300000,
      exp: 6000,
      requiredLevel: 30,
      requiredGuildRank: GuildRank.siteManager,
      requiredTool: 'クランプメーター',
    ),

    StageModel(
      id: 'rank_manager_factory_motor_system',
      name: '工場動力設備の更新計画',
      category: JobCategory.industrialElectrical,
      reward: 350000,
      exp: 7000,
      requiredLevel: 30,
      requiredGuildRank: GuildRank.siteManager,
      requiredTool: '検相器',
    ),

    StageModel(
      id: 'rank_legendary_substation_overhaul',
      name: '特別高圧変電設備の大規模改修',
      category: JobCategory.highVoltageFacility,
      reward: 700000,
      exp: 12000,
      requiredLevel: 40,
      requiredGuildRank: GuildRank.legendaryElectrician,
      requiredTool: '高圧検電器',
    ),

    StageModel(
      id: 'rank_legendary_grid_resilience',
      name: '重要施設の受電継続計画',
      category: JobCategory.highVoltageFacility,
      reward: 800000,
      exp: 14000,
      requiredLevel: 40,
      requiredGuildRank: GuildRank.legendaryElectrician,
      requiredTool: '熱画像カメラ',
    ),

    StageModel(
      id: 'rank_legendary_emergency_restoration',
      name: '広域停電の受電設備復旧',
      category: JobCategory.highVoltageFacility,
      reward: 900000,
      exp: 16000,
      requiredLevel: 40,
      requiredGuildRank: GuildRank.legendaryElectrician,
      requiredTool: '絶縁抵抗計',
    ),

    StageModel(
      id: 'construction_management_schedule',
      name: '工程表作成',
      category: JobCategory.constructionManagement,
      reward: 6000,
      exp: 200,
      requiredLevel: 1,
      requiredQualification: '2級電気工事施工管理技士',
    ),

    StageModel(
      id: 'construction_management_safety_patrol',
      name: '安全パトロール',
      category: JobCategory.constructionManagement,
      reward: 5000,
      exp: 180,
      requiredLevel: 1,
      requiredQualification: '2級電気工事施工管理技士',
    ),

    StageModel(
      id: 'construction_management_plan_review',
      name: '施工計画書確認',
      category: JobCategory.constructionManagement,
      reward: 7000,
      exp: 250,
      requiredLevel: 1,
      requiredQualification: '2級電気工事施工管理技士',
    ),

    StageModel(
      id: 'telecommunication_lan_wiring',
      name: 'LAN配線工事',
      category: JobCategory.telecommunication,
      reward: 8000,
      exp: 250,
      requiredLevel: 1,
      requiredGuildRank: GuildRank.apprentice,
      requiredQualification: '2級電気通信施工管理技士',
    ),

    StageModel(
      id: 'telecommunication_camera_installation',
      name: '監視カメラ設置',
      category: JobCategory.telecommunication,
      reward: 12000,
      exp: 350,
      requiredLevel: 1,
      requiredGuildRank: GuildRank.apprentice,
      requiredQualification: '2級電気通信施工管理技士',
    ),

    StageModel(
      id: 'telecommunication_fiber_laying',
      name: '光ファイバー敷設',
      category: JobCategory.telecommunication,
      reward: 18000,
      exp: 500,
      requiredLevel: 1,
      requiredGuildRank: GuildRank.apprentice,
      requiredQualification: '2級電気通信施工管理技士',
    ),
  ];

  static StageModel? byId(String id) {
    for (final stage in stages) {
      if (stage.id == id) return stage;
    }

    return null;
  }
}
