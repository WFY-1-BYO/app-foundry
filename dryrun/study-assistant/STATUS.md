# STATUS — study-agent v2.3

> 阶段：P4（已派工 T-101 / T-106，等待回收）· 更新：2026-12-05

## 任务看板

| 任务 | 模块 | owner | 状态 | 依赖 |
|---|---|---|---|---|
| T-101 | 通知与精确闹钟 | 待定 | delivered（Dart 过，编译待 CI） | — |
| T-102 | 每日摘要 | 待定 | todo | T-101 |
| T-103 | 深链（内置+自定义） | 待定 | todo | T-101 |
| T-104 | 前端整合与倒计时 | 待定 | todo | T-101/102/103/105 |
| T-105 | Notein 分屏 / PDF | 待定 | todo | T-101 |
| T-106 | 短答不判分 | 待定 | delivered（13/13，编译待 CI） | — |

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

- T-101：Dart 15/15；分支 `t-101` 提交 `580243d`。
- T-106：元宝 patch 已 apply、13/13；提交 `f25386f`；缺交接文件。
- 全量：`dart test/run_all.dart` **532/534**，2 个失败只是 `node` 未安装。
- Android 编译：CI 发现 **Gradle 8.0 < AGP 8.7.2 要求的 8.9**；已在本地修 `b4881b1`，GitHub 连接失败未推送。
- 真机通知/闹钟验收未做。

## 下一步

用户回收结果 → G1 验收（文件 + 证据 + 交接）→ 再发 T-102/103/105 → 最后 T-104。
