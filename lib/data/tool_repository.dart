import '../models/tool_model.dart';

class ToolRepository {
  static const tools = [

    ToolModel(
      name: '絶縁抵抗計',
      price: 6000,
      description: '漏電調査案件を解放',
    ),

    ToolModel(
      name: 'クランプメーター',
      price: 15000,
      description: 'エアコン専用回路施工を解放',
    ),

    ToolModel(
      name: '真空ポンプ',
      price: 30000,
      description: 'エアコン設置を解放',
    ),

    ToolModel(
      name: 'トルクレンチ',
      price: 50000,
      description: '分電盤交換を解放',
    ),

    ToolModel(
      name: '接地抵抗計',
      price: 80000,
      description: '接地工事を解放',
    ),

    ToolModel(
      name: '検相器',
      price: 120000,
      description: '三相モータ取付を解放',
    ),

    ToolModel(
      name: '熱画像カメラ',
      price: 200000,
      description: '工場異常発熱調査を解放',
    ),

    ToolModel(
      name: '高圧検電器',
      price: 500000,
      description: '高圧受電設備点検を解放',
    ),
  ];
}