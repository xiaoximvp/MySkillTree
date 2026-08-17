# MySkillTree · 技能熔炉 🌳

> 离线优先的个人技能成长管理 App —— 把你的努力，长成一棵看得见的技能树。
>
> **规划 · 执行 · 记录 · 反馈**

![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)

---

## ✨ 功能

| 模块                 | 说明                                                                                      |
| ------------------ | --------------------------------------------------------------------------------------- |
| 🌳 **双树技能系统**      | 人类知识库（七域分类法：思维/科技/人文/身体/财富/人际/精神，77 个核心技能，每个含说明与学习建议）+ 个人技能树（借用 / 自定义增删改 / 点选排序 / 展示骨架） |
| 💡 **点亮即成长**       | 技能点亮 / 取消（二态），树图节点随点亮填充颜色，成长一目了然                                                        |
| 🍅 **番茄专注**        | 环形倒计时，可绑定具体技能；中止自动记录已学时长；支持手动补录                                                         |
| ✅ **待办清单**         | 轻量待办，支持目标日期与剩余天数倒计时                                                                     |
| 📊 **成长仪表盘**       | GitHub 风格全年热力图（默认定位最近），点击日期查看当日变更；月度汇总 + 连续学习天数                                         |
| 🏆 **成就系统**        | 点亮狂人 / 专注大师 / 链路大师 / 持续耕耘 + 自定义成就，全屏解锁动画                                                |
| 🧭 **人物面板**        | 五维雷达图（逻辑/创造/执行/沟通/专注），本地公式计算（离线）+ AI 深度分析（联网增强）                                         |
| 🤖 **AI 增强**       | AI 生成技能树、AI 深度分析——支持 OpenAI 兼容接口（DeepSeek / 通义千问 / Kimi 等），可自定义 baseUrl / 模型            |
| 🌐 **中英双语**        | 全局即时切换，用户数据不翻译                                                                          |
| 🔒 **离线优先 · 数据自主** | 核心功能 95% 离线可用，数据存本地不上传；JSON 一键导入导出备份迁移                                                  |

## 🛠 技术栈

- **框架**：Flutter 3.47 / Dart 3.13
- **状态管理**：Riverpod 2.x
- **数据库**：ObjectBox 5.3.2（本地高性能 NoSQL，6 个实体全离线存储）
- **网络**：Dio（OpenAI Chat Completions 兼容接口，30s 超时 + 重试）
- **i18n**：flutter gen-l10n（zh / en）
- **其他**：flutter_local_notifications、file_picker、share_plus、flutter_animate 等

## 📁 项目结构

```
lib/
├── core/          # 常量、主题、l10n、工具、Riverpod providers
├── data/
│   ├── models/    # 6 个 ObjectBox 实体（技能/番茄/成就/日志/档案/待办）
│   ├── objectbox/ # Store 单例
│   ├── repositories/  # 数据仓库（技能/番茄/成就/日志/档案/待办/设置）
│   └── services/  # AI / 通知 / 分享 / 导入导出 / 成就判定
├── features/      # 页面（skill_tree/pomodoro/todo/dashboard/achievements/profile/settings）
└── widgets/       # 共享组件
```

人类知识库种子数据在 `assets/data/human_skill_tree.json`，可用 `gen_seed.py` 重新生成。

## 🚀 运行

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs  # ObjectBox 代码生成
flutter run           # Android 真机 / 模拟器
flutter test          # 单元测试
```

> 国内加速：pub 镜像与阿里云 Maven 镜像已在 `android/` 与 `pubspec` 中配置。

## 🔑 AI 功能配置

设置 → AI 配置：

- **接口地址**：默认 OpenAI 兼容接口，可填 DeepSeek / 通义千问 / Kimi / 智谱等
- **API Key**：仅本地存储（shared_preferences），不会上传
- **模型**：如 `deepseek-chat` / `gpt-4o-mini` / `qwen-plus`

无 Key / 离线时：App 全部核心功能可用，AI 入口自动降级。

## 📄 数据与隐私

- 全部数据存储在本地 ObjectBox（应用支持目录 `skillforge-db`）
- 支持个人技能树 / 全部数据 JSON 导入导出，方便备份迁移
- 首次启动自动导入人类技能树种子数据（< 1s）

## 🎯 Roadmap

- [x] 六大模块、中英双语、离线优先、AI 增强
- [x] 人类知识库七域分类重构
- [ ] 技能测试题库与自动定级
- [ ] 数据可视化增强（趋势曲线、时段分布）
- [ ] 跨端扩展（Web / 桌面）

## 📜 开源许可

本项目采用 [GNU General Public License v3.0](LICENSE) 开源。

Copyright © 2026 xiaoximvp

- 你可以自由使用、修改、分发，但**衍生作品也必须以 GPL v3 开源**。
- 详见 [LICENSE](LICENSE) 文件。

## 🤝 贡献

欢迎提交 Issue 和 Pull Request。贡献前请先阅读功能设计与代码结构说明。

---

**你的每一分努力，都该长成树。** 🌳
