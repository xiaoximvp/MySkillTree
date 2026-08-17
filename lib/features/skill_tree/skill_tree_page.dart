import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/constants/node_icons.dart';
import '../../core/providers.dart';
import '../../data/models/skill_node.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/skill_repository.dart';
import '../../widgets/common/common_widgets.dart';
import '../settings/settings_page.dart';
import 'ai_template_dialog.dart';
import 'import_export_dialog.dart';
import 'node_detail_sheet.dart';
import 'node_edit_dialog.dart';
import 'tree_view_widget.dart';

/// 技能树页面：双树切换 + 树形图 + 操作
class SkillTreePage extends ConsumerStatefulWidget {
  const SkillTreePage({super.key});

  @override
  ConsumerState<SkillTreePage> createState() => _SkillTreePageState();
}

class _SkillTreePageState extends ConsumerState<SkillTreePage> {
  /// 0=人类知识库, 1=我的技能
  int _tab = 1;

  /// 人类树：当前查看的大类节点（null=大类网格）
  SkillNode? _viewingCategory;

  /// 排序模式
  bool _sortMode = false;
  final List<String> _sortSelection = []; // 最多 2 个选中节点

  /// 展示模式（只显示根 + 点亮节点 + 路径）
  bool _showSkeleton = false;

  /// 个人树搜索与筛选
  String _searchQuery = '';
  int _filterStatus = 0; // 0=全部 1=进行中 2=已点亮

  SkillRepository get _repo => SkillRepository.instance;

  @override
  Widget build(BuildContext context) {
    ref.watch(skillVersionProvider);
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('🌳 MySkillTree'),
        leading: (_tab == 0 || _tab == 1) && _viewingCategory != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => setState(() {
                  _viewingCategory = null;
                  _searchQuery = '';
                  _filterStatus = 0;
                }),
              )
            : null,
        actions: [
          // 展示骨架：仅在「我的技能」页，展示所有大类的点亮节点骨架
          if (_tab == 1)
            IconButton(
              tooltip: l10n.skillShowSkeleton,
              icon: Icon(
                _showSkeleton ? Icons.visibility : Icons.visibility_outlined,
              ),
              onPressed: () => setState(() {
                _showSkeleton = !_showSkeleton;
                if (_showSkeleton) {
                  _viewingCategory = null;
                  _exitSortMode();
                }
              }),
            ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsPage()),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SegmentedButton<int>(
              segments: [
                ButtonSegment(
                  value: 0,
                  label: Text('📖 ${l10n.skillHumanTree}'),
                ),
                ButtonSegment(
                  value: 1,
                  label: Text('🧑‍💻 ${l10n.skillMyTree}'),
                ),
              ],
              selected: {_tab},
              onSelectionChanged: (set) {
                setState(() {
                  _tab = set.first;
                  _viewingCategory = null;
                  _exitSortMode();
                });
              },
            ),
          ),
        ),
      ),
      floatingActionButton: _tab == 1 && !_sortMode
          ? FloatingActionButton(
              heroTag: 'add_root',
              onPressed: _addRoot,
              tooltip: _viewingCategory == null
                  ? null
                  : '添加技能到「${_viewingCategory!.name}」',
              child: Icon(
                _viewingCategory == null
                    ? Icons.create_new_folder_outlined
                    : Icons.add,
              ),
            )
          : null,
      body: _buildBody(l10n, isDark),
    );
  }

  Widget _buildBody(AppLocalizations l10n, bool isDark) {
    if (_tab == 0) {
      return _buildHumanTree(l10n, isDark);
    }
    return _buildPersonalTree(l10n, isDark);
  }

  // ==================== 人类知识库 ====================

  Widget _buildHumanTree(AppLocalizations l10n, bool isDark) {
    if (_viewingCategory == null) {
      return _buildCategoryGrid(l10n);
    }
    // 大类树形图（只读）
    final category = _viewingCategory!;
    final all = _repo.getHumanTreeNodes();
    final nodes = _collectSubtree(all, category.nodeId);
    final roots = [category];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Text(
                '${category.icon ?? '📚'} ${category.name}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(width: 8),
              Text(
                '${nodes.length} 技能',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: Theme.of(context).colorScheme.outline),
              ),
            ],
          ),
        ),
        Expanded(
          child: TreeViewWidget(
            nodes: nodes,
            roots: roots,
            isHumanTree: true,
            isDark: isDark,
            onNodeTap: (node) => _onHumanNodeTap(node),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryGrid(AppLocalizations l10n) {
    final categories = _repo.getRootNodes(personal: false);
    if (categories.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.95,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final cat = categories[index];
        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => setState(() => _viewingCategory = cat),
            onLongPress: () => _borrowCategory(cat),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _categoryIcon(cat, 36),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    cat.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _onHumanNodeTap(SkillNode node) async {
    // 打开详情页：展示说明建议 + 借用（人类树只读）
    final changed = await showNodeDetailSheet(
      context,
      node: node,
      isHumanTree: true,
    );
    if (changed == true) {
      ref.read(skillVersionProvider.notifier).state++;
    }
  }

  /// 长按大类卡片直接借用（级联借用整棵子树）
  Future<void> _borrowCategory(SkillNode cat) async {
    final l10n = AppLocalizations.of(context);
    if (cat.inPersonalTree) {
      showSnack(context, '「${cat.name}」${l10n.skillBorrowed}');
      return;
    }
    final ok = await showConfirmDialog(
      context,
      title: '${cat.icon ?? '📁'} ${cat.name}',
      message: l10n.skillBorrow,
      confirmText: l10n.skillBorrow,
    );
    if (!ok) return;
    _repo.borrowNode(cat.nodeId);
    ref.read(skillVersionProvider.notifier).state++;
    showSnack(context, '「${cat.name}」${l10n.skillBorrowed} ✅');
  }

  // ==================== 个人技能树（两级：大类网格 → 大类内树） ====================

  Widget _buildPersonalTree(AppLocalizations l10n, bool isDark) {
    // 确保初始存在「默认」大类（首次使用自动创建）
    _repo.ensureDefaultCategory();
    // 全局骨架视图：展示所有大类的点亮节点 + 路径
    if (_showSkeleton) {
      return _buildGlobalSkeleton(l10n, isDark);
    }
    // 第一级：大类网格
    if (_viewingCategory == null) {
      return _buildPersonalCategoryGrid(l10n);
    }
    // 第二级：大类内技能树
    final category = _viewingCategory!;
    final all = _collectSubtree(_repo.getPersonalTreeNodes(), category.nodeId);
    final roots = [category];
    final hideUnlit = ref.watch(hideUnlitProvider);

    // 搜索/筛选：保留命中节点 + 其祖先链（保证树结构完整）
    final nodeMap = {for (final n in all) n.nodeId: n};
    final hasFilter = _searchQuery.isNotEmpty || _filterStatus != 0;
    bool matches(SkillNode n) {
      if (_filterStatus == 1 && n.isLit) return false;
      if (_filterStatus == 2 && !n.isLit) return false;
      if (_searchQuery.isNotEmpty) {
        if (!n.name.toLowerCase().contains(_searchQuery.toLowerCase()) &&
            !(n.category ?? '').contains(_searchQuery)) {
          return false;
        }
      }
      return true;
    }

    List<SkillNode> visibleNodes = all;
    final hideLitFilter = hideUnlit || _showSkeleton;
    if (hideLitFilter || hasFilter) {
      final litIds = all.where((n) => n.isLit).map((n) => n.nodeId).toSet();
      // 命中节点集合（用于祖先链判断）；展示模式额外保留根大类
      final Set<String> hitIds;
      if (hasFilter) {
        hitIds = all.where(matches).map((n) => n.nodeId).toSet();
      } else if (_showSkeleton) {
        hitIds = litIds.union(roots.map((r) => r.nodeId).toSet());
      } else {
        hitIds = litIds;
      }
      bool isAncestorOfHits(String nodeId) {
        for (final id in hitIds) {
          SkillNode? cur = nodeMap[id];
          while (cur != null) {
            if (cur.nodeId == nodeId) return true;
            cur = cur.parentId == null ? null : nodeMap[cur.parentId];
          }
        }
        return false;
      }

      visibleNodes = all.where((n) {
        // 隐藏未点亮（或展示模式：只保留点亮节点 + 祖先路径）
        if (hideLitFilter && !n.isLit && !hitIds.contains(n.nodeId)) {
          if (!isAncestorOfHits(n.nodeId)) return false;
        }
        // 搜索/筛选：命中节点或其祖先链
        if (hasFilter) {
          return hitIds.contains(n.nodeId) || isAncestorOfHits(n.nodeId);
        }
        return true;
      }).toList();
    }
    final visibleRoots = roots
        .where((r) => visibleNodes.any((n) => n.nodeId == r.nodeId))
        .toList();

    if (all.isEmpty) {
      return EmptyState(
        message: l10n.skillTreeEmpty,
        icon: Icons.account_tree_outlined,
      );
    }

    return Column(
      children: [
        // 大类标题行（点击返回大类网格）
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Row(
            children: [
              InkWell(
                onTap: () => setState(() {
                  _viewingCategory = null;
                  _searchQuery = '';
                  _filterStatus = 0;
                }),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    Icons.arrow_back_ios_new,
                    size: 16,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${category.icon ?? '📁'} ${category.name}',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // 大类操作
              PopupMenuButton<String>(
                icon: Icon(
                  Icons.more_vert,
                  size: 20,
                  color: Theme.of(context).colorScheme.outline,
                ),
                onSelected: (v) {
                  if (v == 'rename') {
                    _renameCategory(category);
                  } else if (v == 'delete') {
                    _deleteCategory(category, l10n);
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'rename',
                    child: Text(l10n.skillRenameCategory),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      l10n.delete,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        // 搜索 + 筛选（排序模式隐藏）
        if (!_sortMode)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (v) => setState(() => _searchQuery = v.trim()),
                    decoration: InputDecoration(
                      hintText: l10n.search,
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () =>
                                  setState(() => _searchQuery = ''),
                            )
                          : null,
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // 状态筛选
                DropdownButton<int>(
                  value: _filterStatus,
                  underline: const SizedBox.shrink(),
                  borderRadius: BorderRadius.circular(12),
                  items: [
                    DropdownMenuItem(
                      value: 0,
                      child: Text('${l10n.filterAll} · ${all.length}'),
                    ),
                    DropdownMenuItem(
                      value: 1,
                      child: Text(
                        '${l10n.filterInProgress} · '
                        '${all.where((n) => !n.isLit).length}',
                      ),
                    ),
                    DropdownMenuItem(
                      value: 2,
                      child: Text(
                        '${l10n.filterLit} · '
                        '${all.where((n) => n.isLit).length}',
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => _filterStatus = v ?? 0),
                ),
              ],
            ),
          ),
        // 工具栏
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
          child: Row(
            children: [
              if (_sortMode)
                Expanded(
                  child: Text(
                    '${l10n.skillSortMode} · ${_sortSelection.length}/2',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                )
              else ...[
                Expanded(
                  child: SwitchListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.skillHideUnlit,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    value: hideUnlit,
                    onChanged: (v) {
                      SettingsRepository.instance.hideUnlit = v;
                      ref.read(hideUnlitProvider.notifier).state = v;
                    },
                  ),
                ),
              ],
              if (_sortMode) ...[
                TextButton(onPressed: _exitSortMode, child: Text(l10n.cancel)),
                const SizedBox(width: 4),
                FilledButton.tonal(
                  onPressed: _finishSort,
                  child: Text(l10n.skillSortDone),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: TreeViewWidget(
            nodes: visibleNodes,
            roots: visibleRoots,
            isHumanTree: false,
            isDark: isDark,
            selectedIds: _sortSelection.toSet(),
            onNodeTap: (node) => _onPersonalNodeTap(node),
            onNodeLongPress: _sortMode ? null : (node) => _enterSortMode(),
          ),
        ),
        // 底部工具栏
        if (!_sortMode)
          SafeArea(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _toolButton(l10n.skillImport, Icons.file_download_outlined, () {
                  showDialog(
                    context: context,
                    builder: (_) => const ImportExportDialog(),
                  );
                }),
                const SizedBox(width: 8),
                _toolButton(l10n.skillExport, Icons.file_upload_outlined, () {
                  showDialog(
                    context: context,
                    builder: (_) => const ImportExportDialog(),
                  );
                }),
                const SizedBox(width: 8),
                _toolButton(l10n.skillAiGenerate, Icons.auto_awesome, () {
                  showDialog(
                    context: context,
                    builder: (_) => const AiTemplateDialog(),
                  );
                }),
              ],
            ),
          ),
      ],
    );
  }

  /// 大类图标渲染：Material 图标名 → Icon；emoji/空 → Text
  Widget _categoryIcon(SkillNode cat, double size) {
    final iconData = NodeIcons.resolve(cat.icon);
    if (iconData != null) {
      return Icon(
        iconData,
        size: size,
        color: Theme.of(context).colorScheme.primary,
      );
    }
    return Text(cat.icon ?? '📁', style: TextStyle(fontSize: size));
  }

  Widget _toolButton(String label, IconData icon, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(label),
      ),
    );
  }

  Future<void> _onPersonalNodeTap(SkillNode node) async {
    if (node.nodeId == '__skeleton_root__') return; // 虚拟根节点不响应点击
    if (_sortMode) {
      _handleSortTap(node);
      return;
    }
    final changed = await showNodeDetailSheet(
      context,
      node: node,
      isHumanTree: false,
    );
    if (changed == true) {
      ref.read(skillVersionProvider.notifier).state++;
    }
  }

  /// 全局骨架视图：展示所有大类 + 点亮节点 + 连接路径
  Widget _buildGlobalSkeleton(AppLocalizations l10n, bool isDark) {
    const rootId = '__skeleton_root__';
    final all = _repo.getPersonalTreeNodes();
    final realRoots = _repo.getRootNodes(personal: true);
    final rootIds = realRoots.map((r) => r.nodeId).toSet();
    final litIds = all.where((n) => n.isLit).map((n) => n.nodeId).toSet();

    // 虚拟根节点（默认点亮，连接各大类父节点）
    final virtualRoot = SkillNode(
      nodeId: rootId,
      name: '🌳 我的技能',
      icon: 'home',
      level: 0,
      isLit: true,
      inPersonalTree: true,
    );

    // 所有节点层级 +1；大类 parentId 指向虚拟根
    final adjusted = all.map((n) {
      final isRoot = rootIds.contains(n.nodeId);
      return n.copyWith(
        parentId: isRoot ? rootId : n.parentId,
        level: n.level + 1,
      );
    }).toList();

    final nodeMap = {for (final n in adjusted) n.nodeId: n};

    bool isAncestorOfLit(SkillNode n) {
      for (final id in litIds) {
        var cur = nodeMap[id];
        while (cur != null) {
          if (cur.nodeId == n.nodeId) return true;
          cur = cur.parentId == null ? null : nodeMap[cur.parentId];
        }
      }
      return false;
    }

    final keep = adjusted.where((n) {
      if (rootIds.contains(n.nodeId) || litIds.contains(n.nodeId)) return true;
      return isAncestorOfLit(n);
    }).toList();
    keep.insert(0, virtualRoot);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Row(
            children: [
              Icon(
                Icons.visibility,
                size: 18,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 6),
              Text(
                l10n.skillSkeletonHint,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        Expanded(
          child: TreeViewWidget(
            nodes: keep,
            roots: [virtualRoot],
            isHumanTree: false,
            isDark: isDark,
            onNodeTap: (node) => _onPersonalNodeTap(node),
          ),
        ),
      ],
    );
  }

  /// 个人技能页第一级：大类网格（可进入 / 编辑 / 删除）
  Widget _buildPersonalCategoryGrid(AppLocalizations l10n) {
    final categories = _repo.getRootNodes(personal: true);
    if (categories.isEmpty) {
      return EmptyState(
        message: l10n.skillTreeEmpty,
        icon: Icons.account_tree_outlined,
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.82,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final cat = categories[index];
        final childCount = _repo.getChildren(cat.nodeId, personal: true).length;
        return Card(
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => setState(() => _viewingCategory = cat),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _categoryIcon(cat, 36),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        cat.name,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$childCount ${l10n.skillCount}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),
                  ],
                ),
              ),
              // 大类操作菜单
              Positioned(
                top: 0,
                right: 0,
                child: PopupMenuButton<String>(
                  iconSize: 18,
                  icon: Icon(
                    Icons.more_vert,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  onSelected: (v) {
                    if (v == 'rename') {
                      _renameCategory(cat);
                    } else if (v == 'delete') {
                      _deleteCategory(cat, l10n);
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'rename',
                      child: Text(l10n.skillRenameCategory),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(
                        l10n.delete,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// 重命名大类
  Future<void> _renameCategory(SkillNode category) async {
    final result = await showNodeEditDialog(context, node: category);
    if (result == null) return;
    _repo.updateNode(
      category.nodeId,
      name: result['name'] as String,
      icon: result['icon'] as String?,
      category: result['name'] as String, // 大类名即分类名，同步更新
      colorValue: result['colorValue'] as int? ?? 0,
    );
    ref.read(skillVersionProvider.notifier).state++;
  }

  /// 删除大类（级联删除其下所有技能）
  Future<void> _deleteCategory(
    SkillNode category,
    AppLocalizations l10n,
  ) async {
    final ok = await showConfirmDialog(
      context,
      title: '${l10n.delete}「${category.name}」？',
      message: l10n.skillDeleteCategoryDesc,
      confirmText: l10n.delete,
    );
    if (!ok) return;
    _repo.deleteNodeWithChildren(category.nodeId);
    if (_viewingCategory?.nodeId == category.nodeId) {
      setState(() => _viewingCategory = null);
    }
    ref.read(skillVersionProvider.notifier).state++;
    showSnack(context, '已删除「${category.name}」');
  }

  /// 新建大类（大类网格页）或在当前大类下添加技能（大类详情页）
  Future<void> _addRoot() async {
    final isInsideCategory = _viewingCategory != null;
    final result = await showNodeEditDialog(context, isRoot: !isInsideCategory);
    if (result == null) return;
    final name = result['name'] as String;
    _repo.createNode(
      name: name,
      icon: result['icon'] as String?,
      parentId: isInsideCategory ? _viewingCategory!.nodeId : null,
      category: isInsideCategory ? _viewingCategory!.category : name, // 大类名即分类名
      level: isInsideCategory ? 1 : 0,
      colorValue: result['colorValue'] as int? ?? 0,
    );
    ref.read(skillVersionProvider.notifier).state++;
  }

  // ==================== 拖拽排序 ====================

  /// 长按节点进入排序模式
  void _enterSortMode() {
    setState(() {
      _sortMode = true;
      _sortSelection.clear();
    });
  }

  void _exitSortMode() {
    setState(() {
      _sortMode = false;
      _sortSelection.clear();
    });
  }

  /// 排序模式点击节点：加入选中（最多 2 个，高亮）
  void _handleSortTap(SkillNode node) {
    final id = node.nodeId;
    setState(() {
      if (_sortSelection.contains(id)) {
        // 再次点击已选中的 = 取消选中
        _sortSelection.remove(id);
      } else if (_sortSelection.length >= 2) {
        // 已选 2 个：替换最早选中的
        _sortSelection.removeAt(0);
        _sortSelection.add(id);
      } else {
        _sortSelection.add(id);
      }
    });
  }

  /// 完成排序：交换选中的 2 个同级节点
  void _finishSort() {
    if (_sortSelection.length != 2) {
      showSnack(context, '请选中 2 个同级节点');
      return;
    }
    final a = _repo.getByNodeId(_sortSelection[0]);
    final b = _repo.getByNodeId(_sortSelection[1]);
    if (a == null || b == null) {
      _exitSortMode();
      return;
    }
    if (a.parentId != b.parentId) {
      showSnack(context, '只能交换同级节点');
      setState(() => _sortSelection.clear());
      return;
    }
    _repo.swapOrder(a.nodeId, b.nodeId);
    _exitSortMode();
    ref.read(skillVersionProvider.notifier).state++;
    showSnack(context, '已交换顺序');
  }

  // ==================== 工具 ====================

  /// 收集某节点的所有子孙节点（含自身）
  List<SkillNode> _collectSubtree(List<SkillNode> all, String rootId) {
    final nodeMap = {for (final n in all) n.nodeId: n};
    final children = <String?, List<SkillNode>>{};
    for (final n in all) {
      children.putIfAbsent(n.parentId, () => []).add(n);
    }
    final result = <SkillNode>[];
    void dfs(String id) {
      final node = nodeMap[id];
      if (node != null) result.add(node);
      for (final c in children[id] ?? const <SkillNode>[]) {
        dfs(c.nodeId);
      }
    }

    dfs(rootId);
    return result;
  }
}
