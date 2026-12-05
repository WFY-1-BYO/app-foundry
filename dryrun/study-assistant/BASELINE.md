# BASELINE — study-agent v2.2.0

> 分析日期：2026-12-05 · 仓库：https://github.com/WFY-1-BYO/study-agent
> 结论：**这不是空仓库，是已交付的 v2.2.0。不要重写。**

## 现状

| 项 | 内容 |
|---|---|
| 语言 | Dart（领域内核）+ HTML/CSS/JS（界面） |
| 形态 | Android WebView 容器 + 内置网页 App + `AiBridge` 原生 AI 桥 |
| 版本 | v2.2.0（2026-11-15） |
| 测试 | 18 个功能测试文件 / **494 用例全绿** |
| 交互验收 | CDP 真实点击 **42 断言全绿** |
| 发布 | GitHub Release v2.2.0，含可安装 APK |
| 文档 | PRD v2.0（26 页）、软件框架、双端样式、测试报告、交互验收报告 |
| 设备 | vivo S7（2400×1080 / Android 10）+ Y900 13"（约 3840×2560 / Android 16） |

## 已完成（不要重做）

- 19 个 Dart 内核模块：core / models / studypack / storage / preferences / tasks / slotpool / plans / session / weakpoint / variants / notes / resources / ai / ui / viewer / knowledge_base / providers。
- 任务、日程、规划、5 步规划向导（目标 / 75% / 时限 / 日历选时段 / 开始方式）。
- 学习会话、测验、费曼复述、个性化笔记、复习计划。
- 9 个 AI Provider（DeepSeek / GPT / Claude / Qwen / Kimi / 豆包 / GLM / Gemini / Ollama），Key 本机隔离、失败如实报错。
- `.studypack` 14 实体全量导入导出 + 校验和；预留 WebDAV。
- 双端自适应：Compact 底部 5 Tab / Expanded 顶部导航 + 双三栏。
- IndexedDB 即时持久化、杀进程不丢。
- GitHub Actions 云端出 APK。

## 缺口（对应用户新要求）

| 缺口 | 现状 | v2.3 要做 |
|---|---|---|
| 本地通知 / 精确闹钟 | README 标为“后续版本” | 原生通知 + AlarmManager |
| 开始前提醒（振动/声音/无） | 无 | 设置项 + 三种模式 |
| 早上推送最近任务 | 无 | 每日摘要通知 |
| 一键打开外部 App（不背单词） | 无 | Intent 深链 + 失败兜底 |
| 首页倒计时 | 部分 | 距下一任务倒计时 |
| Notein 分屏 / PDF 桥接 | README 标为后续 | 原生 Intent 分屏 |
| 简答题不判分 | 待确认 | 只记录，不判分 |
| 桌面 Widget | 后续 | 可选，v2.4 |

## 技术栈结论

**沿用现有 WebView + Dart 内核 + Android 原生桥，不迁 Flutter。**

理由：

- 494 用例和 42 断言是最大资产，重写等于清零。
- 现有 UI 已按 vivo S7 / Y900 双端适配。
- 缺的是原生能力（通知、闹钟、Intent），用 Android 桥补即可，不需要换框架。
- Flutter 只解决“原生体验”，但会丢掉现有测试与设计。

## 下一步

P1 门禁确认：续建 v2.2.0（推荐）还是重写？
确认后 P2 只针对增量做契约：通知、闹钟、深链、分屏、短答。
