import 'package:objectbox/objectbox.dart';

/// 技能节点（人类树 + 个人树同表存储）
///
/// 设计决策：首次启动将人类技能树（466 节点）整体种子导入本表（isHumanTree=true），
/// 借用/点亮 = 仅更新标记，不复制数据；自定义节点 = isHumanTree=false。
@Entity()
class SkillNode {
  @Id()
  int id = 0;

  /// 业务 UUID（借用保留原 nodeId，自定义新生成）
  @Unique()
  String nodeId;

  String name;

  /// emoji 图标或 null
  String? icon;

  /// 父节点 nodeId，根节点为 null
  String? parentId;

  /// 0=大类 / 1=中类 / 2=叶子技能
  @Index()
  int level = 0;

  /// 所属大类名称（如"信息技术"）
  String? category;

  /// 是否源自人类树参考库
  bool isHumanTree = false;

  /// 是否出现在个人技能树
  bool inPersonalTree = false;

  /// 用户自定义节点
  bool isCustom = false;

  /// 已点亮（有定级）
  bool isLit = false;

  /// 手动定级：0=未定 / 1=了解 / 2=熟悉 / 3=熟练 / 4=精通
  @Index()
  int masteryLevel = 0;

  /// 定级方式是否为测试定级
  bool isTestBased = false;

  /// 测试定级值（1-4），仅当 isTestBased=true 时有效
  @Index()
  int? testLevel;

  /// 同级拖拽排序序号
  @Index()
  int sortOrder = 0;

  /// 技能说明（纯文本，支持行内链接 [文字](url) 与裸 URL）
  String? description;

  /// 学习建议（纯文本，支持行内链接与裸 URL）
  String? studyAdvice;

  /// 节点颜色（0=未选用默认色；否则为 AppPalette.nodeColors 索引+1）
  int colorValue = 0;

  int createdAt = 0;
  int updatedAt = 0;

  SkillNode({
    required this.nodeId,
    required this.name,
    this.icon,
    this.parentId,
    this.level = 0,
    this.category,
    this.isHumanTree = false,
    this.inPersonalTree = false,
    this.isCustom = false,
    this.isLit = false,
    this.masteryLevel = 0,
    this.isTestBased = false,
    this.testLevel,
    this.sortOrder = 0,
    this.description,
    this.studyAdvice,
    this.colorValue = 0,
    this.createdAt = 0,
    this.updatedAt = 0,
  });

  /// 计算属性：当前生效的定级值（测试定级优先）
  int get effectiveLevel => isTestBased ? (testLevel ?? 0) : masteryLevel;

  /// 计算属性：节点显示状态
  bool get isInProgress => inPersonalTree && !isLit; // 进行中
  bool get isMastered => inPersonalTree && isLit; // 已掌握

  /// 是否可被个人树引用（人类树节点被借用后置 true）
  bool get isBorrowed => inPersonalTree;

  SkillNode copyWith({
    String? name,
    String? icon,
    String? parentId,
    int? level,
    String? category,
    bool? isHumanTree,
    bool? inPersonalTree,
    bool? isCustom,
    bool? isLit,
    int? masteryLevel,
    bool? isTestBased,
    int? testLevel,
    int? sortOrder,
    String? description,
    String? studyAdvice,
    int? colorValue,
    int? updatedAt,
  }) {
    return SkillNode(
      nodeId: nodeId,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      parentId: parentId ?? this.parentId,
      level: level ?? this.level,
      category: category ?? this.category,
      isHumanTree: isHumanTree ?? this.isHumanTree,
      inPersonalTree: inPersonalTree ?? this.inPersonalTree,
      isCustom: isCustom ?? this.isCustom,
      isLit: isLit ?? this.isLit,
      masteryLevel: masteryLevel ?? this.masteryLevel,
      isTestBased: isTestBased ?? this.isTestBased,
      testLevel: testLevel ?? this.testLevel,
      sortOrder: sortOrder ?? this.sortOrder,
      description: description ?? this.description,
      studyAdvice: studyAdvice ?? this.studyAdvice,
      colorValue: colorValue ?? this.colorValue,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    )..id = id; // 关键：保留 ObjectBox 主键，否则 put 会因 id=0 + nodeId 唯一冲突而失败
  }

  /// 从 JSON 构造（人类技能树种子数据 / 导入数据）
  factory SkillNode.fromJson(Map<String, dynamic> json) {
    return SkillNode(
      nodeId: json['nodeId'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String?,
      parentId: json['parentId'] as String?,
      level: (json['level'] as num?)?.toInt() ?? 0,
      category: json['category'] as String?,
      isHumanTree: json['isHumanTree'] as bool? ?? false,
      inPersonalTree: json['inPersonalTree'] as bool? ?? false,
      isCustom: json['isCustom'] as bool? ?? false,
      isLit: json['isLit'] as bool? ?? false,
      masteryLevel: (json['masteryLevel'] as num?)?.toInt() ?? 0,
      isTestBased: json['isTestBased'] as bool? ?? false,
      testLevel: (json['testLevel'] as num?)?.toInt(),
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      description: json['description'] as String?,
      studyAdvice: json['studyAdvice'] as String?,
      colorValue: (json['colorValue'] as num?)?.toInt() ?? 0,
      createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
      updatedAt: (json['updatedAt'] as num?)?.toInt() ?? 0,
    );
  }

  /// 导出为 JSON（个人树导入导出）
  Map<String, dynamic> toExportJson() {
    return {
      'nodeId': nodeId,
      'name': name,
      'icon': icon,
      'parentId': parentId,
      'level': level,
      'category': category,
      'isHumanTree': isHumanTree,
      'inPersonalTree': inPersonalTree,
      'isCustom': isCustom,
      'isLit': isLit,
      'masteryLevel': masteryLevel,
      'isTestBased': isTestBased,
      'testLevel': testLevel,
      'sortOrder': sortOrder,
      'description': description,
      'studyAdvice': studyAdvice,
      'colorValue': colorValue,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
