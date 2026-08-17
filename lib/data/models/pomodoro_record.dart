import 'package:objectbox/objectbox.dart';

/// 番茄钟记录
@Entity()
class PomodoroRecord {
  @Id()
  int id = 0;

  /// 关联技能 nodeId
  @Index()
  String skillNodeId;

  /// 技能名称快照（防节点删除后无法展示）
  String skillName;

  /// 专注时长（分钟）
  int focusMinutes = 25;

  /// 休息时长（分钟）
  int breakMinutes = 5;

  /// 开始时间（epoch ms）
  int startTime = 0;

  /// 结束时间（epoch ms）
  int endTime = 0;

  /// true=完整完成 / false=放弃（放弃也记录，用于统计打断）
  bool isCompleted = false;

  /// 日期键 yyyymmdd（按完成时间计算，热力图/月度聚合索引）
  @Index()
  int dateKey = 0;

  /// 用户备注
  String? note;

  PomodoroRecord({
    required this.skillNodeId,
    required this.skillName,
    this.focusMinutes = 25,
    this.breakMinutes = 5,
    this.startTime = 0,
    this.endTime = 0,
    this.isCompleted = false,
    this.dateKey = 0,
    this.note,
  });

  factory PomodoroRecord.fromJson(Map<String, dynamic> json) {
    return PomodoroRecord(
      skillNodeId: json['skillNodeId'] as String,
      skillName: json['skillName'] as String,
      focusMinutes: (json['focusMinutes'] as num?)?.toInt() ?? 25,
      breakMinutes: (json['breakMinutes'] as num?)?.toInt() ?? 5,
      startTime: (json['startTime'] as num?)?.toInt() ?? 0,
      endTime: (json['endTime'] as num?)?.toInt() ?? 0,
      isCompleted: json['isCompleted'] as bool? ?? false,
      dateKey: (json['dateKey'] as num?)?.toInt() ?? 0,
      note: json['note'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'skillNodeId': skillNodeId,
      'skillName': skillName,
      'focusMinutes': focusMinutes,
      'breakMinutes': breakMinutes,
      'startTime': startTime,
      'endTime': endTime,
      'isCompleted': isCompleted,
      'dateKey': dateKey,
      'note': note,
    };
  }
}
