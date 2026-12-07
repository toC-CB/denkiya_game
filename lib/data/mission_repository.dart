import '../models/mission_model.dart';

class MissionRepository {
  static const missions = [
    // ==================
    // 照明交換
    // ==================

    MissionModel(
      id: 'lighting_001',
      stageId: 'lighting',
      type: MissionType.select,
      title: '照明交換',
      question: '使用するケーブルを選べ',
      choices: ['VVF1.6', 'VVF2.0', 'LANケーブル'],
      answer: 'VVF1.6',
      rewardMoney: 1000,
      rewardExp: 50,
    ),

    MissionModel(
      id: 'lighting_002',
      stageId: 'lighting',
      type: MissionType.select,
      title: '照明交換',
      question: '一般住宅の照明回路電圧は？',
      choices: ['100V', '200V', '400V'],
      answer: '100V',
      rewardMoney: 1000,
      rewardExp: 50,
    ),

    MissionModel(
      id: 'lighting_003',
      stageId: 'lighting',
      type: MissionType.select,
      title: '照明交換',
      question: '照明器具交換後に行う確認は？',
      choices: ['点灯確認', '絶縁破壊', '停電確認'],
      answer: '点灯確認',
      rewardMoney: 1000,
      rewardExp: 50,
    ),

    MissionModel(
      id: 'lighting_004',
      stageId: 'lighting',
      type: MissionType.select,
      title: '照明交換',
      question: '片切スイッチの役割は？',
      choices: ['ON/OFF', '変圧', '漏電検知'],
      answer: 'ON/OFF',
      rewardMoney: 1000,
      rewardExp: 50,
    ),

    MissionModel(
      id: 'lighting_005',
      stageId: 'lighting',
      type: MissionType.select,
      title: '照明交換',
      question: '接続に使用する器具は？',
      choices: ['差込形コネクタ', '水準器', '温度計'],
      answer: '差込形コネクタ',
      rewardMoney: 1000,
      rewardExp: 50,
    ),

    // ==================
    // コンセント交換
    // ==================
    MissionModel(
      id: 'outlet_001',
      stageId: 'outlet',
      type: MissionType.select,
      title: 'コンセント交換',
      question: '一般家庭のコンセント電圧は？',
      choices: ['100V', '200V', '400V'],
      answer: '100V',
      rewardMoney: 1500,
      rewardExp: 75,
    ),

    MissionModel(
      id: 'outlet_002',
      stageId: 'outlet',
      type: MissionType.select,
      title: 'コンセント交換',
      question: '接地極付きコンセントの目的は？',
      choices: ['感電防止', '発電', '増圧'],
      answer: '感電防止',
      rewardMoney: 1500,
      rewardExp: 75,
    ),

    MissionModel(
      id: 'outlet_003',
      stageId: 'outlet',
      type: MissionType.select,
      title: 'コンセント交換',
      question: '極性付きコンセントの長穴側は？',
      choices: ['接地側', '非接地側', 'どちらでもよい'],
      answer: '接地側',
      rewardMoney: 1500,
      rewardExp: 75,
    ),

    MissionModel(
      id: 'outlet_004',
      stageId: 'outlet',
      type: MissionType.select,
      title: 'コンセント交換',
      question: '交換前に最初に行うことは？',
      choices: ['ブレーカー遮断', '配線接続', '通電'],
      answer: 'ブレーカー遮断',
      rewardMoney: 1500,
      rewardExp: 75,
    ),

    MissionModel(
      id: 'outlet_005',
      stageId: 'outlet',
      type: MissionType.select,
      title: 'コンセント交換',
      question: 'VVF2.0の導体径は？',
      choices: ['2.0mm', '1.6mm', '3.5mm'],
      answer: '2.0mm',
      rewardMoney: 1500,
      rewardExp: 75,
    ),

    // ==================
    // 漏電調査
    // ==================
    MissionModel(
      id: 'leakage_001',
      stageId: 'leakage',
      type: MissionType.select,
      title: '漏電調査',
      question: '最初に使う測定器は？',
      choices: ['絶縁抵抗計', '温度計', '水平器'],
      answer: '絶縁抵抗計',
      rewardMoney: 5000,
      rewardExp: 200,
    ),

    MissionModel(
      id: 'leakage_002',
      stageId: 'leakage',
      type: MissionType.select,
      title: '漏電調査',
      question: '絶縁抵抗計の別名は？',
      choices: ['メガー', 'テスター', 'クランプ'],
      answer: 'メガー',
      rewardMoney: 5000,
      rewardExp: 200,
    ),

    MissionModel(
      id: 'leakage_003',
      stageId: 'leakage',
      type: MissionType.select,
      title: '漏電調査',
      question: '調査時に確認する値は？',
      choices: ['絶縁抵抗値', '気温', '周波数'],
      answer: '絶縁抵抗値',
      rewardMoney: 5000,
      rewardExp: 200,
    ),

    MissionModel(
      id: 'leakage_004',
      stageId: 'leakage',
      type: MissionType.select,
      title: '漏電調査',
      question: '漏電ブレーカーが動作する原因は？',
      choices: ['漏電電流', '電圧低下', '停電'],
      answer: '漏電電流',
      rewardMoney: 5000,
      rewardExp: 200,
    ),

    MissionModel(
      id: 'leakage_005',
      stageId: 'leakage',
      type: MissionType.select,
      title: '漏電調査',
      question: '絶縁不良を探す方法は？',
      choices: ['回路切り分け', '増圧', '配線延長'],
      answer: '回路切り分け',
      rewardMoney: 5000,
      rewardExp: 200,
    ),

    // ==================
    // エアコン専用回路施工
    // ==================
    MissionModel(
      id: 'aircon_001',
      stageId: 'aircon_circuit',
      type: MissionType.select,
      title: 'エアコン専用回路施工',
      question: '専用回路で多く使われる電圧は？',
      choices: ['200V', '100V', '400V'],
      answer: '200V',
      rewardMoney: 10000,
      rewardExp: 400,
    ),

    MissionModel(
      id: 'aircon_002',
      stageId: 'aircon_circuit',
      type: MissionType.select,
      title: 'エアコン専用回路施工',
      question: '単相200Vで必要な極数は？',
      choices: ['2P', '1P', '3P'],
      answer: '2P',
      rewardMoney: 10000,
      rewardExp: 400,
    ),

    MissionModel(
      id: 'aircon_003',
      stageId: 'aircon_circuit',
      type: MissionType.select,
      title: 'エアコン専用回路施工',
      question: '電流測定で使用する測定器は？',
      choices: ['クランプメーター', 'メガー', '水平器'],
      answer: 'クランプメーター',
      rewardMoney: 10000,
      rewardExp: 400,
    ),

    MissionModel(
      id: 'aircon_004',
      stageId: 'aircon_circuit',
      type: MissionType.select,
      title: 'エアコン専用回路施工',
      question: '専用回路が必要な理由は？',
      choices: ['過負荷防止', '節電', '増圧'],
      answer: '過負荷防止',
      rewardMoney: 10000,
      rewardExp: 400,
    ),

    MissionModel(
      id: 'aircon_005',
      stageId: 'aircon_circuit',
      type: MissionType.select,
      title: 'エアコン専用回路施工',
      question: '専用回路でよく使うブレーカー容量は？',
      choices: ['20A', '5A', '60A'],
      answer: '20A',
      rewardMoney: 10000,
      rewardExp: 400,
    ),

    // ==================
    // 工程表作成
    // ==================
    MissionModel(
      id: 'construction_management_schedule_001',
      stageId: 'construction_management_schedule',
      type: MissionType.select,
      title: '工程表作成',
      question: '工程表に示す情報として最も適切なものは？',
      choices: ['作業の順序と期間', '作業員の趣味', '現場周辺の天気予報のみ'],
      answer: '作業の順序と期間',
      rewardMoney: 6000,
      rewardExp: 200,
    ),

    MissionModel(
      id: 'construction_management_schedule_002',
      stageId: 'construction_management_schedule',
      type: MissionType.select,
      title: '工程表作成',
      question: '先行作業が遅れた場合に行う対応は？',
      choices: ['後続作業への影響を確認し工程を調整する', '工程表を確認せず作業を続ける', '関係者への共有を避ける'],
      answer: '後続作業への影響を確認し工程を調整する',
      rewardMoney: 6000,
      rewardExp: 200,
    ),

    MissionModel(
      id: 'construction_management_schedule_003',
      stageId: 'construction_management_schedule',
      type: MissionType.select,
      title: '工程表作成',
      question: '作業の前後関係を工程表に反映する目的は？',
      choices: ['作業順序と着手条件を明確にする', '作業場所を毎日変更する', '必要な確認を省略する'],
      answer: '作業順序と着手条件を明確にする',
      rewardMoney: 6000,
      rewardExp: 200,
    ),

    MissionModel(
      id: 'construction_management_schedule_004',
      stageId: 'construction_management_schedule',
      type: MissionType.select,
      title: '工程表作成',
      question: '工程を調整するときに考慮するものは？',
      choices: ['人員・資材・作業条件', '担当者の好みだけ', '完了後の予定だけ'],
      answer: '人員・資材・作業条件',
      rewardMoney: 6000,
      rewardExp: 200,
    ),

    MissionModel(
      id: 'construction_management_schedule_005',
      stageId: 'construction_management_schedule',
      type: MissionType.select,
      title: '工程表作成',
      question: '工程変更が決まったときの適切な対応は？',
      choices: ['関係者へ変更内容を共有する', '記録せず口頭で済ませる', '古い工程表だけを現場に残す'],
      answer: '関係者へ変更内容を共有する',
      rewardMoney: 6000,
      rewardExp: 200,
    ),

    // ==================
    // 安全パトロール
    // ==================
    MissionModel(
      id: 'construction_management_safety_patrol_001',
      stageId: 'construction_management_safety_patrol',
      type: MissionType.select,
      title: '安全パトロール',
      question: 'パトロール中に危険な作業を見つけた場合は？',
      choices: ['作業を止めて安全を確保し、是正を確認する', 'そのまま作業を続けさせる', '危険箇所を記録しない'],
      answer: '作業を止めて安全を確保し、是正を確認する',
      rewardMoney: 5000,
      rewardExp: 180,
    ),

    MissionModel(
      id: 'construction_management_safety_patrol_002',
      stageId: 'construction_management_safety_patrol',
      type: MissionType.select,
      title: '安全パトロール',
      question: 'パトロールで優先して確認するものは？',
      choices: ['作業場所の危険と安全対策', '作業員の私物', '休憩室の掲示物だけ'],
      answer: '作業場所の危険と安全対策',
      rewardMoney: 5000,
      rewardExp: 180,
    ),

    MissionModel(
      id: 'construction_management_safety_patrol_003',
      stageId: 'construction_management_safety_patrol',
      type: MissionType.select,
      title: '安全パトロール',
      question: '高所作業の安全確認として適切なものは？',
      choices: ['作業床や墜落防止措置を確認する', '足場の状態を確認しない', '保護具を使用しない'],
      answer: '作業床や墜落防止措置を確認する',
      rewardMoney: 5000,
      rewardExp: 180,
    ),

    MissionModel(
      id: 'construction_management_safety_patrol_004',
      stageId: 'construction_management_safety_patrol',
      type: MissionType.select,
      title: '安全パトロール',
      question: '見つけた危険箇所の記録に含める内容は？',
      choices: ['場所・状況・是正内容', '担当者の感想だけ', '記録した日付だけ'],
      answer: '場所・状況・是正内容',
      rewardMoney: 5000,
      rewardExp: 180,
    ),

    MissionModel(
      id: 'construction_management_safety_patrol_005',
      stageId: 'construction_management_safety_patrol',
      type: MissionType.select,
      title: '安全パトロール',
      question: '是正を依頼した後に行うことは？',
      choices: ['改善されたことを確認する', '指摘した時点で確認を終える', '次回まで状況を放置する'],
      answer: '改善されたことを確認する',
      rewardMoney: 5000,
      rewardExp: 180,
    ),

    // ==================
    // 施工計画書確認
    // ==================
    MissionModel(
      id: 'construction_management_plan_review_001',
      stageId: 'construction_management_plan_review',
      type: MissionType.select,
      title: '施工計画書確認',
      question: '施工計画書と現場条件が異なる場合は？',
      choices: ['関係者と確認し、計画を修正してから着手する', '計画書を無視して作業する', '差異を記録せず作業を続ける'],
      answer: '関係者と確認し、計画を修正してから着手する',
      rewardMoney: 7000,
      rewardExp: 250,
    ),

    MissionModel(
      id: 'construction_management_plan_review_002',
      stageId: 'construction_management_plan_review',
      type: MissionType.select,
      title: '施工計画書確認',
      question: '施工計画書で確認する項目として適切なものは？',
      choices: ['施工手順・品質・安全対策', '担当者の趣味', '現場と無関係な広告'],
      answer: '施工手順・品質・安全対策',
      rewardMoney: 7000,
      rewardExp: 250,
    ),

    MissionModel(
      id: 'construction_management_plan_review_003',
      stageId: 'construction_management_plan_review',
      type: MissionType.select,
      title: '施工計画書確認',
      question: '図面や仕様書に変更があった場合は？',
      choices: ['最新版を確認し、施工計画との整合を取る', '旧版のまま作業する', '変更内容を関係者に知らせない'],
      answer: '最新版を確認し、施工計画との整合を取る',
      rewardMoney: 7000,
      rewardExp: 250,
    ),

    MissionModel(
      id: 'construction_management_plan_review_004',
      stageId: 'construction_management_plan_review',
      type: MissionType.select,
      title: '施工計画書確認',
      question: '施工手順を確認する主な目的は？',
      choices: ['安全かつ計画どおりに作業できるか確認する', '書類のページ数を増やす', '確認作業を省略する'],
      answer: '安全かつ計画どおりに作業できるか確認する',
      rewardMoney: 7000,
      rewardExp: 250,
    ),

    MissionModel(
      id: 'construction_management_plan_review_005',
      stageId: 'construction_management_plan_review',
      type: MissionType.select,
      title: '施工計画書確認',
      question: '計画書の不明点や不整合を見つけた場合は？',
      choices: ['着手前に担当者へ確認し、解決内容を反映する', '判断せず作業を進める', '不明点を残したまま承認する'],
      answer: '着手前に担当者へ確認し、解決内容を反映する',
      rewardMoney: 7000,
      rewardExp: 250,
    ),
  ];
}
