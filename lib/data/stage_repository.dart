import '../models/stage_model.dart';

class StageRepository {
  static const stages = [
    StageModel(
      id: 'lighting',
      name: '照明交換',
      reward: 1000,
      exp: 50,
      requiredLevel: 1,
    ),

    StageModel(
      id: 'outlet',
      name: 'コンセント交換',
      reward: 1500,
      exp: 75,
      requiredLevel: 2,
    ),

    StageModel(
      id: 'leakage',
      name: '漏電調査',
      reward: 5000,
      exp: 200,
      requiredLevel: 5,
      requiredTool: '絶縁抵抗計',
    ),

    StageModel(
      id: 'aircon_circuit',
      name: 'エアコン専用回路施工',
      reward: 10000,
      exp: 400,
      requiredLevel: 8,
      requiredTool: 'クランプメーター',
    ),

    StageModel(
      id: 'aircon_install',
      name: 'エアコン設置',
      reward: 25000,
      exp: 800,
      requiredLevel: 12,
      requiredTool: '真空ポンプ',
    ),

    StageModel(
      id: 'panel',
      name: '分電盤交換',
      reward: 50000,
      exp: 1200,
      requiredLevel: 15,
      requiredTool: 'トルクレンチ',
    ),

    StageModel(
      id: 'ground',
      name: '接地工事',
      reward: 80000,
      exp: 1800,
      requiredLevel: 20,
      requiredTool: '接地抵抗計',
    ),

    StageModel(
      id: 'motor',
      name: '三相モータ取付',
      reward: 120000,
      exp: 2500,
      requiredLevel: 25,
      requiredTool: '検相器',
    ),

    StageModel(
      id: 'thermal',
      name: '工場異常発熱調査',
      reward: 200000,
      exp: 4000,
      requiredLevel: 30,
      requiredTool: '熱画像カメラ',
    ),

    StageModel(
      id: 'high_voltage',
      name: '高圧受電設備点検',
      reward: 500000,
      exp: 8000,
      requiredLevel: 40,
      requiredTool: '高圧検電器',
    ),
  ];
}