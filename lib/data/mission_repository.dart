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
  ];
}