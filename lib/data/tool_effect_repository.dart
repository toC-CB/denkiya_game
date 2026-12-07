import '../models/job_category.dart';
import '../models/tool_effect_model.dart';

class ToolEffectRepository {
  static const effects = [
    ToolEffect(
      toolName: '絶縁抵抗計',
      category: JobCategory.residentialElectrical,
      expBonusPercent: 20,
    ),
    ToolEffect(
      toolName: '接地抵抗計',
      category: JobCategory.residentialElectrical,
      rewardBonusPercent: 20,
    ),
    ToolEffect(
      toolName: '真空ポンプ',
      category: JobCategory.residentialElectrical,
      rewardBonusPercent: 20,
    ),
    ToolEffect(
      toolName: 'トルクレンチ',
      category: JobCategory.residentialElectrical,
      expBonusPercent: 20,
    ),
    ToolEffect(
      toolName: '検相器',
      category: JobCategory.industrialElectrical,
      expBonusPercent: 20,
    ),
    ToolEffect(
      toolName: 'クランプメーター',
      category: JobCategory.industrialElectrical,
      rewardBonusPercent: 20,
    ),
    ToolEffect(
      toolName: '熱画像カメラ',
      category: JobCategory.industrialElectrical,
      expBonusPercent: 20,
    ),
    ToolEffect(
      toolName: '高圧検電器',
      category: JobCategory.highVoltageFacility,
      rewardBonusPercent: 30,
    ),
    ToolEffect(
      toolName: '熱画像カメラ',
      category: JobCategory.highVoltageFacility,
      expBonusPercent: 20,
    ),
  ];
}
