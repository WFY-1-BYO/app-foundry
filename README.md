# app-foundry

> App 铸造厂 —— 用 DSH 当“包工头”、多个外部 AI 当工人的 App 开发流水线 Skill 集。

> 状态：`v0.3.1` — T-101/T-106 Dart 全过；CI 卡在 Gradle 8.0→8.9 修复推送。
> 仓库位置：本地仓库根目录（不写个人路径）；GitHub：https://github.com/WFY-1-BYO/app-foundry
> 规格见 `SPEC.md`，需求见 `PRD.md`；本目录是**开发源**，不是安装位置。

**先看**：[PRD.md](PRD.md)（需要你拍板的问题）· [SPEC.md](SPEC.md)（仓库规格）

## 设计前提

- 外部 AI（千问、豆包、智谱、Coze、WorkBuddy、元宝、DeepSeek 网页版）**没有记忆**，只能看到你粘贴的任务包。
- DSH 是唯一有持久文件系统、能跨会话恢复的角色。
- 所以整个系统只靠一件事运转：**信息落盘，不靠对话记忆**。

## 目录

```
app-foundry/
├── README.md                 本文件：总览与状态
├── SPEC.md                   仓库规格（目录、命名、版本、门禁）
├── PRD.md                    产品需求文档（v0.1）
├── MODULES.md                10 个核心模块的职责与设计理由
├── ROADMAP.md                碎片时间建设排期
├── CHANGELOG.md              版本记录
├── GIT-SETUP.md              git 安装与初始化（当前机器未装 git）
├── LICENSE                   MIT
├── app-pipeline/             唯一的 skill（入口）
│   ├── SKILL.md              阶段、门禁、装配规则
│   ├── references/           10 个核心模块 + 平台适配层
│   └── templates/            18 个项目模板
├── tests/                    触发测试与 dry-run
└── vendor/                   外部参考（含许可说明）
```

## 模块地图

| 层 | 模块 | 一句话 |
|---|---|---|
| 治理 | `pipeline` | 阶段机、门禁、人工检查点 |
| 治理 | `ssot` | 唯一事实源、索引、体积控制、归档 |
| 定义 | `scope` | 情景推演 → 范围四档 → 验收标准 |
| 定义 | `design` | 信息架构、页面结构、设计系统 |
| 定义 | `contract` | 路由、数据模型、API、组件接口 |
| 定义 | `task-card` | 任务卡 9 字段 + 任务包渲染 |
| 执行 | `dispatch` | 能力矩阵、额度台账、调度与熔断 |
| 执行 | `handoff` | 任务级交接 + 换人交接 + 影子期 |
| 执行 | `integration` | 收货检查、拼装、一致性 |
| 执行 | `acceptance` | 测试层级、证据、门禁、验收 |
| 适配 | `platform` | 桌面 / 移动两种执行剖面 |

## 当前状态

| 文件 | 状态 |
|---|---|
| `SPEC.md` | ✅ v1.0 |
| `PRD.md` | ✅ v0.1 草案 |
| `LICENSE` | ✅ MIT |
| `GIT-SETUP.md` | ✅ |
| `SKILL.md` | ✅ 骨架（可读、可推进） |
| `references/pipeline.md` | ✅ 骨架 |
| `references/ssot.md` | ✅ 骨架 |
| `references/scope.md` | ✅ 骨架 |
| `references/design.md` | ✅ 骨架 |
| `references/contract.md` | ✅ 骨架 |
| `references/task-card.md` | ✅ 骨架 |
| `references/dispatch.md` | ✅ 骨架 |
| `references/handoff.md` | ✅ 骨架 |
| `references/integration.md` | ✅ 骨架 |
| `references/acceptance.md` | ✅ 骨架 |
| `references/platform/*` | ✅ 骨架 |
| `templates/*` | ✅ 18 个空模板 |
| `tests/*` | ⬜ 待填 |

## 安装（等内容填完再做）

```powershell
Copy-Item -Recurse .\app-pipeline "$env:USERPROFILE\.dsh\skills\app-pipeline"
```

用户级目录：`%USERPROFILE%\.dsh\skills\`。
项目级目录：`<项目>\.dsh\skills\`（只在该项目内生效）。

> 不要现在装：半成品会进 skill 目录，影响所有会话。

## 使用

新会话里说：

> 用 app-pipeline 启动一个记账 App

DSH 会读 `SKILL.md`，按 `P0 → P6` 推进，并在每个门禁处停下等你确认。

## 约定

- 单文件 ≤200 行；超了拆。
- 路径固定，见 `SKILL.md` 的“项目目录”。
- 共享层只写一份，按需引用，不复制。
- 所有产物带版本戳（`contract@v3`）。
- 每个功能测试通过后 `git commit` + `git push`。

## 来源

- 结构参考 Anthropic 的 `skill-creator`（Apache-2.0），只借方法，不抄内容；见 `vendor/skill-creator-notes.md`。
- 移动端事实来自 DSH Go 项目（AGPL-3.0，第三方 Android 客户端）；见 `references/platform/mobile.md`。
