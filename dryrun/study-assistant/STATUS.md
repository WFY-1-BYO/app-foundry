# STATUS — study-agent v2.3

> 阶段：P4（已派工 T-101 / T-106，等待回收）· 更新：2026-12-05

## 任务看板

| 任务 | 模块 | owner | 状态 | 依赖 |
|---|---|---|---|---|
| T-101 | 通知与精确闹钟 | 待定 | blocked（缺 7 个文件） | — |
| T-102 | 每日摘要 | 待定 | todo | T-101 |
| T-103 | 深链（内置+自定义） | 待定 | todo | T-101 |
| T-104 | 前端整合与倒计时 | 待定 | todo | T-101/102/103/105 |
| T-105 | Notein 分屏 / PDF | 待定 | todo | T-101 |
| T-106 | 短答不判分 | 待定 | doing | — |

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

- T-101：只收到 `test/tF20_reminders.dart` + 交接；缺 5 个 Java、`lib/reminders.dart`、`MainActivity`/`AndroidManifest` 修改。
- 待 AI 补一个完整 diff，见 `RESULTS/T-101/FOLLOWUP.md`。

## 下一步

用户回收结果 → G1 验收（文件 + 证据 + 交接）→ 再发 T-102/103/105 → 最后 T-104。
