import 'package:flutter/material.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/services/ai_service.dart';

/// 常用 AI 服务商预设（OpenAI 兼容接口）
class _AiPreset {
  final String name;
  final String baseUrl;
  final String defaultModel;
  final String keyHint;
  const _AiPreset(this.name, this.baseUrl, this.defaultModel, this.keyHint);
}

const List<_AiPreset> _presets = [
  _AiPreset(
    'DeepSeek',
    'https://api.deepseek.com/v1',
    'deepseek-chat',
    'platform.deepseek.com',
  ),
  _AiPreset(
    'OpenAI',
    'https://api.openai.com/v1',
    'gpt-4o-mini',
    'platform.openai.com',
  ),
  _AiPreset(
    '通义千问',
    'https://dashscope.aliyuncs.com/compatible-mode/v1',
    'qwen-plus',
    'bailian.console.aliyun.com',
  ),
  _AiPreset(
    'Kimi (Moonshot)',
    'https://api.moonshot.cn/v1',
    'moonshot-v1-8k',
    'platform.moonshot.cn',
  ),
  _AiPreset(
    '智谱 GLM',
    'https://open.bigmodel.cn/api/paas/v4',
    'glm-4-flash',
    'open.bigmodel.cn',
  ),
];

/// 常用模型列表（供下拉选择，也可自定义输入）
const List<String> _commonModels = [
  'deepseek-chat',
  'deepseek-reasoner',
  'gpt-4o-mini',
  'gpt-3.5-turbo',
  'qwen-plus',
  'moonshot-v1-8k',
  'glm-4-flash',
];

/// AI 配置对话框（接口下拉 + API Key + 模型下拉 + 教程 + 连通性测试）
class ApiKeyDialog extends StatefulWidget {
  const ApiKeyDialog({super.key});

  @override
  State<ApiKeyDialog> createState() => _ApiKeyDialogState();
}

class _ApiKeyDialogState extends State<ApiKeyDialog> {
  late final TextEditingController _keyCtrl;
  late final TextEditingController _customBaseCtrl;
  late final TextEditingController _customModelCtrl;

  /// 当前选中接口预设索引（-1 = 自定义）
  int _presetIndex = -1;
  /// 当前模型（null = 跟随预设/自定义输入中）
  String _model = '';
  /// 是否自定义 baseUrl
  bool _customBase = false;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    final s = SettingsRepository.instance;
    _keyCtrl = TextEditingController(text: s.apiKey);
    _customBaseCtrl = TextEditingController();
    _customModelCtrl = TextEditingController();
    _model = s.aiModel;
    // 匹配当前 baseUrl 到预设
    final base = s.aiBaseUrl;
    _presetIndex = _presets.indexWhere((p) => p.baseUrl == base);
    if (_presetIndex >= 0) {
      _customBase = false;
    } else {
      _presetIndex = -1;
      _customBase = true;
      _customBaseCtrl.text = base;
    }
    _customModelCtrl.text = _commonModels.contains(_model) ? '' : _model;
  }

  @override
  void dispose() {
    _keyCtrl.dispose();
    _customBaseCtrl.dispose();
    _customModelCtrl.dispose();
    super.dispose();
  }

  String get _effectiveBaseUrl {
    if (_customBase) {
      final v = _customBaseCtrl.text.trim();
      return v.isEmpty ? _presets.first.baseUrl : v;
    }
    return _presets[_presetIndex].baseUrl;
  }

  String get _effectiveModel {
    final m = _model.trim();
    if (m.isNotEmpty) return m;
    final c = _customModelCtrl.text.trim();
    if (c.isNotEmpty) return c;
    // 跟随预设默认模型
    return _presetIndex >= 0 ? _presets[_presetIndex].defaultModel : 'deepseek-chat';
  }

  void _save() {
    final s = SettingsRepository.instance;
    s.aiBaseUrl = _effectiveBaseUrl.replaceAll(RegExp(r'/$'), '');
    s.apiKey = _keyCtrl.text.trim();
    s.aiModel = _effectiveModel;
    Navigator.pop(context);
  }

  void _onPresetChanged(int? index) {
    setState(() {
      _presetIndex = index ?? -1;
      _customBase = index == null;
      // 切换预设时模型跟随预设默认值
      if (index != null) {
        _model = _presets[index].defaultModel;
        _customModelCtrl.clear();
      }
    });
  }

  void _onModelChanged(String? model) {
    setState(() {
      if (model == 'custom') {
        _model = '';
        _customModelCtrl.clear();
      } else {
        _model = model ?? '';
        _customModelCtrl.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text('🔑 ${l10n.setAiConfig}'),
      content: SizedBox(
        width: 430,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 接口下拉
              DropdownButtonFormField<int>(
                initialValue: _customBase ? null : _presetIndex,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'AI 服务商',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (var i = 0; i < _presets.length; i++)
                    DropdownMenuItem(
                      value: i,
                      child: Text(
                        _presets[i].name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  const DropdownMenuItem(
                    value: null,
                    child: Text('✏️ 自定义接口'),
                  ),
                ],
                onChanged: _onPresetChanged,
              ),
              const SizedBox(height: 12),
              // 接口地址
              if (_customBase)
                TextField(
                  controller: _customBaseCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.setBaseUrl,
                    hintText: 'https://api.deepseek.com/v1',
                    border: const OutlineInputBorder(),
                  ),
                )
              else
                TextField(
                  enabled: false,
                  controller: TextEditingController(text: _effectiveBaseUrl),
                  decoration: const InputDecoration(
                    labelText: '接口地址',
                    border: OutlineInputBorder(),
                  ),
                ),
              const SizedBox(height: 12),
              // API Key
              TextField(
                controller: _keyCtrl,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: l10n.setApiKey,
                  hintText: l10n.setApiKeyHint,
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // 模型下拉
              DropdownButtonFormField<String>(
                initialValue: _commonModels.contains(_model) || _model.isEmpty
                    ? _model
                    : null,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.setModel,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  for (final m in _commonModels)
                    DropdownMenuItem(value: m, child: Text(m)),
                  const DropdownMenuItem(
                    value: 'custom',
                    child: Text('✏️ 自定义模型'),
                  ),
                ],
                onChanged: _onModelChanged,
              ),
              const SizedBox(height: 8),
              // 自定义模型输入
              if (!_commonModels.contains(_model) || _model.isEmpty)
                TextField(
                  controller: _customModelCtrl,
                  decoration: InputDecoration(
                    labelText: '模型名称',
                    hintText: _presetIndex >= 0
                        ? _presets[_presetIndex].defaultModel
                        : 'deepseek-chat',
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.setAiHint,
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // 教程 + 测试按钮
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _showTutorial,
                    icon: const Icon(Icons.school_outlined, size: 18),
                    label: const Text('查看教程'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: _testing ? null : _testConnection,
                    icon: Icon(
                      _testing ? Icons.hourglass_top : Icons.wifi_tethering,
                      size: 18,
                    ),
                    label: Text(_testing ? '测试中...' : '测试连通性'),
                  ),
                ],
              ),
              if (_testResult != null) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _testOk
                        ? Colors.green.withValues(alpha: 0.1)
                        : Theme.of(context).colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _testResult!,
                    style: TextStyle(
                      fontSize: 12,
                      color: _testOk ? Colors.green.shade800 : null,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }

  // ---- 教程 ----
  void _showTutorial() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('📖 AI 接口配置教程'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _TutorialStep(step: '①', title: '选择服务商', body: '下拉框选择 DeepSeek / OpenAI / 通义千问 / Kimi / 智谱 GLM，或选择「自定义接口」填写任意 OpenAI 兼容地址'),
              _TutorialStep(step: '②', title: '获取 API Key', body: '前往服务商官网注册并创建 API Key：\n'
                  '• DeepSeek（默认，国内推荐）：platform.deepseek.com\n'
                  '• OpenAI：platform.openai.com\n'
                  '• 通义千问：bailian.console.aliyun.com'),
              _TutorialStep(step: '③', title: '粘贴 API Key', body: '将 Key 粘贴到 API Key 输入框（sk- 开头），仅保存在本机，不会上传'),
              _TutorialStep(step: '④', title: '选择模型', body: '默认跟随服务商推荐模型（如 deepseek-chat），也可下拉选择或自定义输入'),
              _TutorialStep(step: '⑤', title: '测试连通性', body: '点击「测试连通性」验证配置，显示绿色成功即配置完成'),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('我知道了'),
          ),
        ],
      ),
    );
  }

  // ---- 测试连通性 ----
  bool _testing = false;
  String? _testResult;
  bool _testOk = false;

  Future<void> _testConnection() async {
    final l10n = AppLocalizations.of(context);
    // 使用当前表单值测试
    final s = SettingsRepository.instance;
    s.aiBaseUrl = _effectiveBaseUrl.replaceAll(RegExp(r'/$'), '');
    s.apiKey = _keyCtrl.text.trim();
    s.aiModel = _effectiveModel;

    setState(() {
      _testing = true;
      _testResult = null;
    });

    final (ok, msg) = await AIService.instance.testConnection();
    if (!mounted) return;
    setState(() {
      _testing = false;
      _testOk = ok;
      _testResult = ok ? msg : '$msg\n${l10n.setNeedNetwork}';
    });
  }
}

/// 教程步骤组件
class _TutorialStep extends StatelessWidget {
  final String step;
  final String title;
  final String body;
  const _TutorialStep({
    required this.step,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            step,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: const TextStyle(fontSize: 12, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
