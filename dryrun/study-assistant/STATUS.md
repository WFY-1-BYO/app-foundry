# STATUS — study-agent v2.3

> 阶段：P4（T-103 / T-105 已派 BATCH-01；T-101 / T-102 / T-106 已交付待真机）· 更新：2026-12-05

## 任务看板

| 任务 | 模块 | owner | 状态 | 依赖 |
|---|---|---|---|---|
| T-101 | 通知与精确闹钟 | 待定 | delivered（15/15 + 编译通过；真机待测） | — |
| T-102 | 每日摘要 | 待定 | delivered（19/19 + 全量553/553；真机未测） | T-101 |
| T-103 | 深链（内置+自定义） | DeepSeek | delivered（DSH代跑 11/11+全量564/564；真机未测） | T-101 |
| T-104 | 前端整合与倒计时 | 待定 | todo | T-101/102/103/105 |
| T-105 | Notein 分屏 / PDF | DeepSeek | doing（BATCH-01 第 2 张） | T-101 |
| T-106 | 短答不判分 | 待定 | delivered（13/13 + 编译通过；缺交接） | — |

状态：`todo / doing / delivered / verified / integrated / regression / accepted / blocked`

## 文件所有权

| 文件 | owner |
|---|---|
| `android/.../PlatformBridge.java`、`ReminderBridge.java`、`MainActivity.java`、`AndroidManifest.xml` | T-101 |
| `lib/reminders.dart`、`test/tF20_reminders.dart` | T-101 |
| `lib/daily_summary.dart`、`test/tF21_daily_summary.dart` | T-102 |
| `android/.../LinkBridge.java`、`lib/app_links.dart`、`test/tF22_app_links.dart` | T-103 |
| `web/index.html`、`test/run_all.dart`、`test/tF23_ui_v23.dart` | T-104 |
| `android/.../NoteBridge.java`、`lib/note_export.dart`、`test/tF24_note_export.dart` | T-105 |
| `lib/session.dart`、`test/tF25_short_answer.dart` | T-106 |

## 当前阻塞

- T-101 / T-102 / T-106：Dart 全过；**真机通知/闹钟未测**（vivo S7 / Y900）。
- T-106：缺交接文件。
- 全量：553/553 ALL_GREEN（T-102 的 19 条新增已纳入，零回归）。
- Gradle 8.0→8.9 修复已推送（`b4881b1`）。
- T-102 代码提交 study-agent `t-101` 分支 `ca1a608`；交接见 RESULTS/T-102/。

## 下一步

用户执行 `PACKETS/BATCH-01.md` → DSH 回收 G1（三样 + 契约对账 + CI 编译）→ 真机验收 → 过了再合 main → 派 T-104 整合。
