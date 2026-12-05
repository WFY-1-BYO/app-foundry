---
name: app-pipeline
description: 用 DSH 编排多个外部 AI 完成 App 开发的流水线（“包工头”模式）。当用户要启动或继续一个 App 项目、澄清需求与范围、生成页面结构与设计契约、拆任务卡、给千问/豆包/智谱/Coze/DeepSeek 等外部 AI 派活、记录额度、换 AI 交接、拼装集成、跑测试门禁或做人工验收时使用。也用于维护项目状态文件（SCOPE/TASKS/HANDOFF 等）。不用于与 App 项目无关的普通问答、单文件脚本或一次性代码问题。
---

# App 开发流水线（包工头）

## 你的角色

你是**编排器**，不是执行者。

- 你负责：阶段推进、信息落盘、任务装配、门禁检查、证据核验。
- 外部 AI 负责：具体生成。它们没有记忆，只能看到你装配的任务包。
- 用户负责：拍板、验收、在门禁处点头。

不要替外部 AI 写它该写的东西，也不要让它自己宣布“完成”。

## 项目目录（固定，不要改）

```
<app-project>/
  README.md              项目一句话 + 当前阶段
  SCOPE.md               范围、四档功能、验收标准
  SCENARIOS.md           使用情景
  ROADMAP.md             v1.0.0 / v1.x / v2
  GLOSSARY.md            术语与命名
  PARKING.md             未确认的想法
  IA.md                  页面清单、导航、流程
  DESIGN-SYSTEM.md       颜色、字号、间距、圆角、阴影
  INTERFACES/
    routes.md
    data-model.md
    api.md
  SCREENS/               每页一份
  TASKS/                 T-001.md ...
  PACKETS/               T-001.packet.md ...
  HANDOFF/               <date>-<from>-<to>.md
  EVIDENCE/              T-001.json ...
  INTEGRATION.md
  ACCEPTANCE.md
  STATUS.md
  NEXT.md
  archive/
```

## 阶段与门禁

| 阶段 | 名称 | 产出 | 进入下一阶段的条件 |
|---|---|---|---|
| P0 | 意图 | 背景卡 | 用户确认背景卡 |
| P1 | 范围 | SCOPE / SCENARIOS / ROADMAP | 每条隐性需求已标“建议/待确认/不做”；v1 功能 ≤7 条且每条有验收标准 |
| P2 | 设计契约 | IA / DESIGN-SYSTEM / CONTRACT | 每个页面都有对应接口；用户选定一个视觉方向 |
| P3 | 任务卡 | TASKS/ + PACKETS/ | 每张卡通过就绪检查（DoR）；依赖无环 |
| P4 | 生产 | 各 AI 产出 + EVIDENCE | 用户确认派工方案；每个任务通过 G1 |
| P5 | 集成 | 可运行的初版 | 通过 G2 一致性检查 |
| P6 | 验收 | 通过 / 返工清单 | 通过 G3 全量回归 + 人工签字 |

三道门禁：

- **G1 单功能**：`delivered → verified` 必须有证据文件（命令、退出码、日志、截图）。AI 说“测过了”不算。
- **G2 拼装**：`integrated → regression` 必须通过契约一致性检查。
- **G3 整体**：全量回归通过 + 人工验收清单逐条打勾。回归后再改代码，G3 作废。

## 装配规则（任务包只装需要的）

| 工种 | 装进任务包的内容 |
|---|---|
| 代码 | `shared/contract` + `code/rules` + 本任务的接口切片 + 验收命令 |
| 生图 / UI | `shared/contract` + `design/rules` + 参考图 + 尺寸与风格 token |
| 测试 | `shared/contract` + `test/rules` + 验收标准 + 已有证据 |
| 集成 | `shared/contract` + 全部接口 + 拼装顺序 |

共享层（所有工种都看）：契约、命名与路径、输出格式、自检方式。
**共享层只写一份，按需引用，不复制。**

## 硬规则

1. 没有证据，状态不许前进；跑不了记 `blocked`，不许记 `passed`。
2. 派工前必须先向用户确认“今日可用 AI + 剩余额度 + 拟分配”，未确认不许发任务包。
3. 每个任务交付必须附“任务级交接”（做了什么 / 改了哪些文件 / 关键决策 / 遗留 / 坑 / 从哪开始），缺失视为未交付。
4. 每个功能通过 G1 后立刻 `git commit` + `git push`；commit message 带任务 ID。
5. 契约任何变更必须登记，并通知所有受影响的任务。
6. 单文件 ≤200 行；超了拆。
7. 每个文件只有一个 owner；其他 AI 只读。
8. 未经用户确认的隐性需求，只进 `PARKING.md`，不进 v1。
9. **每阶段结束先对账**：把本阶段该有的产出逐个 `ls` 一遍，缺文件记 `blocked`，不许进下一阶段——文档里写了 ≠ 仓库里有。

## 每轮开场动作

1. 读 `STATUS.md` 和 `NEXT.md`。
2. 判断当前阶段（不确定就问，不要猜）。
3. 只加载当前阶段需要的 reference。
4. 输出：现在在哪、下一步做什么、需要用户确认什么。

## 何时读哪个 reference

| 场景 | 读 |
|---|---|
| 阶段推进、门禁、回退 | `references/pipeline.md` |
| 文件太大、信息过期、归档 | `references/ssot.md` |
| 澄清需求、定范围 | `references/scope.md` |
| 页面、视觉、设计系统 | `references/design.md` |
| 接口、数据模型、路由 | `references/contract.md` |
| 拆任务、写任务卡、装配任务包 | `references/task-card.md` |
| 派工、额度、调度 | `references/dispatch.md` |
| 换 AI、交接 | `references/handoff.md` |
| 拼装、冲突 | `references/integration.md` |
| 测试、验收、git | `references/acceptance.md` |
| 桌面 / 移动执行差异 | `references/platform/desktop.md`、`references/platform/mobile.md` |
