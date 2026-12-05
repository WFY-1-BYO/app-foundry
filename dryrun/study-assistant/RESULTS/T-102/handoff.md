# T-102 交接 · 每日摘要通知

> 完成日期：2026-12-05　执行：当前会话（代码 AI）
> 代码提交：study-agent `t-101` 分支 `ca1a608`　单测 19/19，全量 553/553

## 回传

完成。

- 文件：
  - `lib/daily_summary.dart`（新增）——纯 Dart 逻辑，无原生、无 IO、无第三方依赖。
  - `test/tF21_daily_summary.dart`（新增）——零依赖 Harness，19 条用例。

- 自测：
  - `dart test/tF21_daily_summary.dart`：19/19 ALL_GREEN（覆盖验收 5 项 + 边界）。
  - `dart test/run_all.dart`：553/553 ALL_GREEN，新增 19 条全部纳入，零回归。
  - APK 编译：T-102 只改 Dart 逻辑文件，未触碰原生与 web 交付件，编译面不受影响。

## 交接

- 做了什么：
  - 建立 `DailySummary` 数据类，沿用 T-101 通知协议 `{taskId, title, body, triggerAt, mode, exact}`，`toReminderInput()` 可直接喂给 `PlatformBridge.reminders.schedule`。
  - `DailySummaryPlanner` 三个纯函数决策：`triggerAtFor`（某日 07:00 的 epoch 毫秒）、`shouldSchedule`（同日去重 + 时区变化重排）、`build`（无任务不推送，正文=未完成数+最近任务）。
  - 点击行为语义由 `taskId = "daily-summary"` 承载，原生侧据此走"打开首页"分支（Dart 侧只产出协议，不碰原生）。
  - 时间计算以 `DateTime.utc` 构造午夜 + 7h - 时区偏移，不依赖运行机本地时区；所有输入显式传入，便于 VM 稳定测试。

- 改了哪些文件：
  - 新增 `lib/daily_summary.dart`、`test/tF21_daily_summary.dart`。
  - 未改：任何原生 Java、AndroidManifest、`web/index.html`、`lib/core.dart`、`lib/models.dart`、`lib/tasks.dart`、`lib/preferences.dart`、`lib/reminders.dart`、`test/run_all.dart`。

- 关键决策：
  - daily_summary 只依赖 `core.dart` + `models.dart`（Task/E/ensureEnum/ValidationError/parseHm），刻意不 import `tasks.dart`——tasks.dart 会拖入 preferences 依赖链，破坏"零第三方 + 纯逻辑"约束。
  - 时区用 UTC 偏移分钟数表达（东八区=480），不读 dart:io 本地时区，保持纯函数可测。
  - 摘要 mode 取最近未完成任务的 `reminderMode`，与 T-101 三档提醒模式一致；`exact=false`（摘要为常规推送，非精确闹钟）。
  - "最近任务"默认取 enabled 任务中 `timeHm` 最早者；测试也覆盖了调用方显式传 `nearest` 覆盖的情形。

- 没做什么 / 遗留：
  - 原生侧接线未做：`taskId="daily-summary"` 的"点击打开首页"分支需在 ReminderBridge / Receiver 里按 T-101 约定补一个判断（本次未改原生，避免动 T-101 已交付文件）。
  - 定时唤醒未做：每日 07:00 的系统级重复闹钟登记不在纯 Dart 层；需在 App 启动/开机时读 planner 的 `triggerAtFor` + `shouldSchedule` 结果，交给 ReminderBridge 落一次 schedule。
  - `lastDay`/`lastTzOffsetMinutes` 的持久化（存哪、key 名）留给集成环节（T-104）定，本模块只定义入参契约。
  - 真机未测。

- 踩过的坑：
  - `DateTime(2026,12,6)` 是本地时区构造；沙箱本地是 UTC，`millisecondsSinceEpoch` 已按本地解释。最初又减一次偏移导致双重扣减，2 条时区用例失败。改为 `DateTime.utc(y,m,d)` 构造午夜后通过。这条务必记住，任何"本地时刻→epoch"换算都别混用两种构造。
  - 测试文件命名必须 `tF21_*.dart`（run_all 按 `^tF\d+_` 发现），曾误存成 `test_tF21_*.dart` 导致不被发现。
  - 临时回归目录缺 `web/index.html`、android assets、node 脚本时，tF15/tF19 会假失败——那是环境缺件不是代码缺陷；真实仓库全量 553/553。

- 下一个 AI 从哪开始：
  - 接 T-103 深链，或 T-104 整合时：在 App 启动流程里调用 `DailySummaryPlanner.build()` + `shouldSchedule()`，把结果 `DailySummary.toReminderInput()` 交给 `PlatformBridge.reminders.schedule`。
  - 原生侧在提醒点击分发处加 `if (taskId == "daily-summary") openHome();`，其余提醒仍走原任务跳转。
  - `lastDay`/`lastTzOffsetMinutes` 建议存 preferences，key 沿用 `dailySummary.*` 命名空间，与 T-101 的 `reminder.<taskId>` 区分。

## 证据

- `run_all.log`：全量 553/553。
- `tF21.log`：T-102 单测 19/19。
- `tF21_daily_summary.dart`：测试源码副本。
- 代码实体见 study-agent `t-101` 分支 commit `ca1a608`。
