import 'job_category.dart';
import 'guild_rank.dart';

class StageModel {
  final String id;

  final String name;

  final JobCategory category;

  final int reward;

  final int exp;

  final int requiredLevel;

  final GuildRank requiredGuildRank;

  final String? requiredTool;

  final String? requiredQualification;

  const StageModel({
    required this.id,
    required this.name,
    required this.category,
    required this.reward,
    required this.exp,
    required this.requiredLevel,
    this.requiredGuildRank = GuildRank.apprentice,
    this.requiredTool,
    this.requiredQualification,
  });
}
